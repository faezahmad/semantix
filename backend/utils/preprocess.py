"""
utils/preprocess.py
-------------------
Text cleaning pipeline for Semantix Plagiarism Detector.

Steps performed on every input string:
  1. Lowercase  – normalises casing so "The" == "the".
  2. Punctuation strip – regex removes all non-alphanumeric characters
     so commas, full-stops, brackets etc. don't pollute the vectors.
  3. Stopword removal – removes common English words (e.g. "the", "is",
     "and") via NLTK so they don't artificially inflate the similarity
     score.
"""

import re
import nltk
from nltk.corpus import stopwords

# ---------------------------------------------------------------------------
# Download the stopwords corpus on first run (cached locally afterwards).
# ---------------------------------------------------------------------------
nltk.download('stopwords', quiet=True)

# Pre-load the English stopword set once at module level for efficiency.
_STOP_WORDS = set(stopwords.words('english'))


def preprocess_text(text: str) -> str:
    """
    Clean and normalise a raw text string for TF-IDF vectorisation.

    Parameters
    ----------
    text : str
        The raw text extracted from a user-uploaded file.

    Returns
    -------
    str
        A cleaned, lowercase string with punctuation and stopwords removed.
    """
    if not text or not isinstance(text, str):
        return ""

    # Step 1: Convert to lowercase.
    text = text.lower()

    # Step 2: Remove all characters that are not letters, digits, or spaces.
    #         This strips punctuation, special symbols, newlines, etc.
    text = re.sub(r'[^a-z0-9\s]', ' ', text)

    # Step 3: Tokenise by splitting on whitespace.
    tokens = text.split()

    # Step 4: Remove English stopwords from the token list.
    tokens = [word for word in tokens if word not in _STOP_WORDS]

    # Step 5: Re-join into a single cleaned string.
    return ' '.join(tokens)
