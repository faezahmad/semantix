"""
utils/algorithms.py
-------------------
Core plagiarism detection engine for Semantix.

Method: TF-IDF + Cosine Similarity
  - TF-IDF (Term Frequency–Inverse Document Frequency) converts text into
    numerical vectors where rare, meaningful words carry more weight.
  - Cosine Similarity measures the angular distance between two vectors,
    giving a score from 0.0 (no match) to 1.0 (identical content).

Dataset folder: backend/local_dataset/
  - Place reference .txt files here.
  - The engine auto-creates this folder if it does not exist.
  - Every uploaded document is compared against each reference file.
"""

import os
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

# ---------------------------------------------------------------------------
# Path to the local reference dataset folder.
# Resolved relative to this file so it works regardless of where the
# Flask server is launched from.
# ---------------------------------------------------------------------------
_BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATASET_FOLDER = os.path.join(_BASE_DIR, 'local_dataset')


def _ensure_dataset_folder() -> None:
    """Create the local_dataset directory if it does not already exist."""
    if not os.path.exists(DATASET_FOLDER):
        os.makedirs(DATASET_FOLDER)
        print(f"[Semantix] Created dataset folder at: {DATASET_FOLDER}")


def _load_dataset() -> dict:
    """
    Read all .txt files from local_dataset/ and return them as a dict.

    Returns
    -------
    dict
        { filename (str) : file_content (str) }
        Returns an empty dict if no files are found.
    """
    _ensure_dataset_folder()
    dataset = {}

    for filename in os.listdir(DATASET_FOLDER):
        if filename.lower().endswith('.txt'):
            file_path = os.path.join(DATASET_FOLDER, filename)
            try:
                with open(file_path, 'r', encoding='utf-8', errors='ignore') as f:
                    content = f.read().strip()
                    if content:  # Skip empty files
                        dataset[filename] = content
            except Exception as e:
                print(f"[Semantix] Warning – could not read '{filename}': {e}")

    return dataset


def check_plagiarism(processed_text: str) -> dict:
    """
    Compare the user's preprocessed text against every file in local_dataset/
    using TF-IDF vectorisation and Cosine Similarity.

    Parameters
    ----------
    processed_text : str
        The cleaned text output from utils/preprocess.preprocess_text().

    Returns
    -------
    dict
        {
            "plagiarism_percentage": float,   # 0.0 – 100.0
            "matched_file_name":     str      # name of closest match, or None
        }
    """
    # Guard: nothing to compare if the submitted text is empty.
    if not processed_text or not processed_text.strip():
        return {
            "plagiarism_percentage": 0.0,
            "matched_file_name": None
        }

    # Load all reference documents from the dataset folder.
    dataset = _load_dataset()

    # Guard: no reference files means we cannot perform a comparison.
    if not dataset:
        print("[Semantix] Warning – local_dataset/ is empty. "
              "Add .txt reference files to enable detection.")
        return {
            "plagiarism_percentage": 0.0,
            "matched_file_name": None
        }

    # -----------------------------------------------------------------------
    # TF-IDF + Cosine Similarity
    # -----------------------------------------------------------------------
    highest_score = 0.0
    best_match_name = None

    # We use TfidfVectorizer with sublinear_tf to dampen the effect of very
    # frequent terms and keep scores meaningful for short documents too.
    vectorizer = TfidfVectorizer(sublinear_tf=True)

    for ref_filename, ref_content in dataset.items():
        try:
            # Fit the vectorizer on both texts together so the vocabulary is
            # shared, then transform each into a TF-IDF vector.
            tfidf_matrix = vectorizer.fit_transform(
                [processed_text, ref_content]
            )

            # Cosine similarity returns a value between 0.0 and 1.0.
            score = cosine_similarity(
                tfidf_matrix[0:1],   # user document vector
                tfidf_matrix[1:2]    # reference document vector
            )[0][0]

            # Keep track of the highest match found so far.
            if score > highest_score:
                highest_score = score
                best_match_name = ref_filename

        except Exception as e:
            print(f"[Semantix] Error comparing against '{ref_filename}': {e}")
            continue

    # Convert the 0-1 cosine score to a rounded 0–100 percentage.
    plagiarism_percentage = round(float(highest_score) * 100, 2)

    return {
        "plagiarism_percentage": plagiarism_percentage,
        "matched_file_name": best_match_name
    }
