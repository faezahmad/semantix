"""
app.py
------
Semantix Plagiarism Detection – Flask Backend
---------------------------------------------
Endpoints
---------
POST /upload
    Accepts a multipart file upload.
    Extracts raw text using Phase 2 extractor (PDF, DOCX, PY, JAVA, CPP…).
    Returns the extracted text to the Flutter frontend.

POST /detect/text
    Accepts a JSON body: { "text": "<raw extracted text>" }
    Runs the full NLP pipeline:
      1. Preprocesses the text (lowercase → strip punctuation → remove stopwords).
      2. Compares it against every file in local_dataset/ via TF-IDF + Cosine Similarity.
    Returns a Plagiarism Report JSON:
      {
        "plagiarism_percentage": <float 0-100>,
        "matched_file_name":     <str | null>
      }
"""

from flask import Flask, request, jsonify
from flask_cors import CORS
import os

from utils.extractor import extract_text_from_file
from utils.preprocess import preprocess_text
from utils.algorithms import check_plagiarism
from utils.code_algorithms import detect_code_plagiarism
from utils.copyleaks_engine import scan_with_copyleaks

# ---------------------------------------------------------------------------
# App initialisation
# ---------------------------------------------------------------------------
app = Flask(__name__)
CORS(app)  # Enable CORS so the Flutter app can reach this server

# Ensure the uploads temp folder exists
UPLOAD_FOLDER = 'uploads'
if not os.path.exists(UPLOAD_FOLDER):
    os.makedirs(UPLOAD_FOLDER)


# ---------------------------------------------------------------------------
# Health Check / Dynamic Discovery ping route
# ---------------------------------------------------------------------------
@app.route('/ping', methods=['GET'])
def ping():
    return jsonify({"status": "ok", "message": "Semantix server is live!"}), 200


# ---------------------------------------------------------------------------
# Route 1: File Upload + Text Extraction  (Phase 2 – already working)
# ---------------------------------------------------------------------------
@app.route('/upload', methods=['POST'])
def upload_file():
    """
    Accepts a multipart/form-data file upload, extracts its text, and
    returns the raw text string to the Flutter frontend.
    """
    try:
        if 'file' not in request.files:
            return jsonify({"error": "No file part in the request"}), 400

        file = request.files['file']

        if file.filename == '':
            return jsonify({"error": "No file selected"}), 400

        # Save the file temporarily so the extractor can read it from disk.
        filename = file.filename
        file_path = os.path.join(UPLOAD_FOLDER, filename)
        file.save(file_path)

        # Determine extension and extract text (Phase 2 logic).
        _, extension = os.path.splitext(filename)
        extracted_text = extract_text_from_file(file_path, extension)

        return jsonify({
            "message": "File uploaded and processed successfully",
            "filename": filename,
            "extracted_text": extracted_text
        }), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ---------------------------------------------------------------------------
# Route 2: TF-IDF Plagiarism Detection  (Phase 3 – NEW)
# ---------------------------------------------------------------------------
@app.route('/detect/text', methods=['POST'])
def detect_text():
    """
    Accepts a JSON body containing the extracted text string, runs it
    through the full NLP pipeline, and returns a Plagiarism Report.

    Expected request body:
        { "text": "<raw or extracted text string>" }

    Response body:
        {
            "plagiarism_percentage": <float>,   // e.g. 78.5
            "matched_file_name":     <str|null>  // e.g. "essay_sample_1.txt"
        }
    """
    try:
        # ── Validate incoming request ───────────────────────────────────────
        if not request.is_json:
            return jsonify({"error": "Request Content-Type must be application/json"}), 400

        data = request.get_json()

        if 'text' not in data or not data['text']:
            return jsonify({"error": "Missing or empty 'text' field in JSON body"}), 400

        raw_text = data['text']

        # ── Step 1: Preprocess ──────────────────────────────────────────────
        # Lowercase + strip punctuation + remove English stopwords.
        processed_text = preprocess_text(raw_text)

        # ── Step 2: Detect Plagiarism via TF-IDF + Cosine Similarity ────────
        # Compares against all .txt files in backend/local_dataset/.
        result = check_plagiarism(processed_text)

        # ── Step 3: Return the Plagiarism Report ────────────────────────────
        # Exact JSON keys expected by the Flutter frontend:
        #   plagiarism_percentage  → float (0.0 – 100.0)
        #   matched_file_name      → str | null
        return jsonify({
            "plagiarism_percentage": result["plagiarism_percentage"],
            "matched_file_name":     result["matched_file_name"]
        }), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ---------------------------------------------------------------------------
# Route 3: Jaccard Similarity Code Plagiarism Detection (Phase 4 – NEW)
# ---------------------------------------------------------------------------
@app.route('/detect/code', methods=['POST'])
def detect_code():
    """
    Accepts a JSON body containing raw or extracted code string, runs it
    through the structural code tokenizer and Jaccard similarity matcher,
    and returns a Code Plagiarism Report.

    Expected request body:
        { "text": "<raw or extracted code string>" }

    Response body:
        {
            "plagiarism_percentage": <float>,   // e.g. 84.3
            "matched_file_name":     <str|null>  // e.g. "student_original.py"
        }
    """
    try:
        if not request.is_json:
            return jsonify({"error": "Request Content-Type must be application/json"}), 400

        data = request.get_json()

        if 'text' not in data or not data['text']:
            return jsonify({"error": "Missing or empty 'text' field in JSON body"}), 400

        raw_code = data['text']

        # Run tokenization and Jaccard comparison
        result = detect_code_plagiarism(raw_code)

        return jsonify({
            "plagiarism_percentage": result["plagiarism_percentage"],
            "matched_file_name":     result["matched_file_name"]
        }), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ---------------------------------------------------------------------------
# Route 4: Copyleaks Cloud Plagiarism Detection  (Phase 5 – Method 1)
# ---------------------------------------------------------------------------
@app.route('/detect/cloud', methods=['POST'])
def detect_cloud():
    """
    Accepts a JSON body containing document text and scan format:
        {
          "text": "<document body>",
          "format": "text" | "code"
        }
    Runs the document through the secure Copyleaks Cloud Engine wrapper
    and returns a Cloud Plagiarism Report.
    """
    try:
        if not request.is_json:
            return jsonify({"error": "Request Content-Type must be application/json"}), 400

        data = request.get_json()

        if 'text' not in data or not data['text']:
            return jsonify({"error": "Missing or empty 'text' field in JSON body"}), 400

        text_content = data['text']
        format_type = data.get('format', 'text').lower()

        # Route request directly through the Copyleaks engine
        print(f"📥 [Flask Route] Received /detect/cloud request (Format: {format_type})")
        result = scan_with_copyleaks(text_content, format_type)
        print(f"📤 [Flask Route] Returning cloud result: {result['plagiarism_percentage']}% matched.")

        return jsonify({
            "plagiarism_percentage": result["plagiarism_percentage"],
            "status": result["status"],
            "matched_file_name": result["matched_file_name"],
            "engine": result["engine"]
        }), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ---------------------------------------------------------------------------
# Entry point with dynamic LAN discovery and UDP pairing announcer
# ---------------------------------------------------------------------------
import socket
import threading
import time

def start_udp_broadcast():
    def broadcast_loop():
        PORT = 50012
        message = b"semantix-backend-ping:5000"
        
        sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM, socket.IPPROTO_UDP)
        sock.setsockopt(socket.SOL_SOCKET, socket.SO_BROADCAST, 1)
        sock.settimeout(1.0)
        
        while True:
            try:
                sock.sendto(message, ('255.255.255.255', PORT))
            except Exception:
                pass
            time.sleep(2.0)
            
    threading.Thread(target=broadcast_loop, daemon=True).start()

def print_server_ips():
    print("\n" + "="*70)
    print("🚀 SEMANTIX BACKEND PLAGIARISM ENGINE IS RUNNING!")
    print("="*70)
    print("💻 LOCAL ACCESS (PC/Laptop):")
    print("   • http://127.0.0.1:5000")
    print("   • http://localhost:5000")
    print("\n📱 PHYSICAL PHONE ACCESS (Must be on the SAME Wi-Fi network):")
    print("   Enter one of these IPs into the settings (DNS icon) in the Flutter App:")
    try:
        hostname = socket.gethostname()
        ip_list = socket.gethostbyname_ex(hostname)[2]
        for ip in ip_list:
            if not ip.startswith("127."):
                print(f"   👉 http://{ip}:5000")
    except Exception:
        try:
            s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
            s.connect(("8.8.8.8", 80))
            main_ip = s.getsockname()[0]
            print(f"   👉 http://{main_ip}:5000")
            s.close()
        except Exception:
            pass
    print("="*70 + "\n")

if __name__ == '__main__':
    print_server_ips()
    start_udp_broadcast()
    app.run(host='0.0.0.0', debug=True, port=5000)
