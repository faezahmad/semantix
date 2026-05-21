"""
code_tokenizer.py
-----------------
Lexical tokenizer for structural code analysis.
Normalizes variables, types, and comments to ignore surface-level modifications
and focus entirely on logical syntax structures.
"""

import re

def tokenize_code(code_str: str) -> set:
    """
    Accepts a raw source code string and normalizes it:
    1. Removes single-line and multi-line comments (Python, Java, C++).
    2. Strips whitespace, quotes, and numeric literals.
    3. Standardizes common types and declarations.
    4. Replaces custom identifiers (variables/functions) with unique sequential placeholders (VAR_1, VAR_2)
       to maintain logical reference flow while masking rename cheating.
    5. Converts the sequence into overlapping 3-gram sets to preserve structural ordering.
    """
    if not code_str or not code_str.strip():
        return set()

    # 1. Remove multi-line comments: /* ... */ (C++/Java)
    code_str = re.sub(r'/\*.*?\*/', '', code_str, flags=re.DOTALL)
    
    # 2. Remove single-line comments: // (C++/Java) and # (Python)
    code_str = re.sub(r'//.*?\n', '\n', code_str)
    code_str = re.sub(r'#.*?\n', '\n', code_str)

    # 3. Replace string literals with a standard placeholder
    code_str = re.sub(r'".*?"', 'STR_LIT', code_str)
    code_str = re.sub(r"'.*?'", 'STR_LIT', code_str)

    # 4. Replace numeric literals with a standard placeholder
    code_str = re.sub(r'\b\d+(\.\d+)?\b', 'NUM_LIT', code_str)

    # 5. Normalize common types
    types = ['int', 'float', 'double', 'char', 'bool', 'boolean', 'void', 'String', 'let', 'const', 'var']
    for t in types:
        code_str = re.sub(r'\b' + t + r'\b', 'DATA_TYPE', code_str)

    # 6. Define structural control flow keywords to preserve
    keywords = {
        'if', 'else', 'for', 'while', 'do', 'switch', 'case', 'break', 'continue',
        'return', 'class', 'struct', 'def', 'function', 'public', 'private', 'protected',
        'import', 'include', 'from', 'try', 'except', 'catch'
    }

    # Extract words, operators, brackets, and structural symbols
    token_pattern = re.compile(r'\b[a-zA-Z_][a-zA-Z0-9_]*\b|[+\-*/%=<>!&|^~]+|[{}()\[\];]')
    raw_tokens = token_pattern.findall(code_str)

    # 7. Map custom identifiers sequentially to VAR_N
    identifier_map = {}
    normalized_tokens = []
    var_counter = 1

    for token in raw_tokens:
        if token in keywords:
            normalized_tokens.append(token)
        elif token in {'DATA_TYPE', 'STR_LIT', 'NUM_LIT'}:
            normalized_tokens.append(token)
        elif re.match(r'^[a-zA-Z_][a-zA-Z0-9_]*$', token):
            # Custom user identifier (variable name, function name, class name, etc.)
            if token not in identifier_map:
                identifier_map[token] = f"VAR_{var_counter}"
                var_counter += 1
            normalized_tokens.append(identifier_map[token])
        else:
            # Arithmetic/Logical/Brace symbol
            normalized_tokens.append(token)

    # 8. Generate 3-gram overlapping windows to preserve structural flow and ordering
    n = 3
    ngrams = set()
    for i in range(len(normalized_tokens) - n + 1):
        ngram = " ".join(normalized_tokens[i:i+n])
        ngrams.add(ngram)

    return ngrams
