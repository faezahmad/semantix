# Function to calculate Fibonacci sequence up to n terms
def generate_fibonacci(n):
    sequence = [0, 1]
    while len(sequence) < n:
        next_term = sequence[-1] + sequence[-2]
        sequence.append(next_term)
    return sequence

print(generate_fibonacci(10))