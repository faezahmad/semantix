"""
code_algorithms.py
------------------
Matching engine for source code plagiarism detection.
Scans the local reference dataset folder and compares structured token sets
using Jaccard Similarity on structural 3-grams.
"""

import os
from utils.code_tokenizer import tokenize_code

# Resolve dataset directory path relative to this file
DATASET_DIR = os.path.abspath(os.path.join(os.path.dirname(os.path.dirname(__file__)), 'local_code_dataset'))

def ensure_dataset_exists():
    """
    Ensures that the local_code_dataset folder exists on the disk.
    Auto-creates a sample reference file if it is empty.
    """
    if not os.path.exists(DATASET_DIR):
        os.makedirs(DATASET_DIR)
        
        # Populate with a default reference file to run verification immediately
        sample_path = os.path.join(DATASET_DIR, 'sample_reference.py')
        with open(sample_path, 'w', encoding='utf-8') as f:
            f.write('''# Sample reference python file for Semantix Code Detector
def calculate_sum(limit):
    total = 0
    for i in range(limit):
        total += i
    return total
''')

def detect_code_plagiarism(uploaded_code_str: str) -> dict:
    """
    Computes Jaccard similarity over overlapping 3-gram token sets
    against all files in the local source code repository.
    """
    ensure_dataset_exists()
    
    uploaded_tokens = tokenize_code(uploaded_code_str)
    
    highest_score = 0.0
    matched_file = None
    
    if not uploaded_tokens:
        return {
            "plagiarism_percentage": 0.0,
            "matched_file_name": None
        }

    # Iterate through all reference source code files in the local code dataset
    for root, _, files in os.walk(DATASET_DIR):
        for file in files:
            # Process common programming files or text backups
            if not file.lower().endswith(('.py', '.java', '.cpp', '.h', '.hpp', '.js', '.dart', '.txt')):
                continue
                
            file_path = os.path.join(root, file)
            try:
                with open(file_path, 'r', encoding='utf-8', errors='ignore') as f:
                    dataset_code = f.read()
                
                dataset_tokens = tokenize_code(dataset_code)
                if not dataset_tokens:
                    continue
                
                # Calculate Jaccard Similarity: Intersection(A, B) / Union(A, B)
                intersection_size = len(uploaded_tokens.intersection(dataset_tokens))
                union_size = len(uploaded_tokens.union(dataset_tokens))
                
                similarity = (intersection_size / union_size) if union_size > 0 else 0.0
                
                if similarity > highest_score:
                    highest_score = similarity
                    matched_file = file
                    
            except Exception as e:
                # Log issues gracefully and continue scanning other entries
                print(f"Error reading dataset code file {file}: {e}")
                continue

    # Convert ratio into percentage format
    plagiarism_percentage = round(highest_score * 100.0, 1)
    
    return {
        "plagiarism_percentage": plagiarism_percentage,
        "matched_file_name": matched_file
    }
