s = input("Enter string: ")

unique = ""
for char in s:
    if char not in unique:
        unique += char

print("Unique string:", unique)
