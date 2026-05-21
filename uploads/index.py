# ==========================================
# AUTHOR: STUDENT X
# DESCRIPTION: MY OWN TOTALLY UNIQUE CODE
# ==========================================
def my_custom_sequence_builder(total_counts):
    # Initializing an array with starting constants
    my_list = [0, 1]
    
    # Loop until the list reaches the size
    while len(my_list) < total_counts:
        last_element = my_list[-1]
        second_last = my_list[-2]
        new_val = last_element + second_last
        my_list.append(new_val)
        
    return my_list