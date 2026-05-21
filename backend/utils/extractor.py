import fitz  # PyMuPDF
import docx
import os

def extract_text_from_file(file_path, extension):
    """
    Extracts text from a file based on its extension.
    Supports .pdf, .docx, and plain text code files (.py, .java, .cpp).
    """
    try:
        # Normalize extension
        if not extension.startswith('.'):
            extension = '.' + extension
        extension = extension.lower()

        if extension == '.pdf':
            text = ""
            doc = fitz.open(file_path)
            for page in doc:
                text += page.get_text()
            return text

        elif extension == '.docx':
            doc = docx.Document(file_path)
            fullText = []
            for para in doc.paragraphs:
                fullText.append(para.text)
            return '\n'.join(fullText)

        elif extension in ['.py', '.java', '.cpp', '.txt', '.dart']:
            with open(file_path, 'r', encoding='utf-8') as f:
                return f.read()

        else:
            raise ValueError(f"Unsupported file extension: {extension}")

    except Exception as e:
        print(f"Error extracting text from {file_path}: {e}")
        raise e
