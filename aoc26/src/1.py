from pathlib import Path

input = '''57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76'''.splitlines()

def input_lines():
  with open(Path(__file__).parent.resolve() / '../inputs/1.txt') as file:
    return [line for line in file]

counts = {}
for line in input:
  num = int(line)
  counts[num] = (counts[num] if num in counts else 0) + 1

def max_by_value(iterables):
  biggest_value = None
  biggest_key = None
  for value, key in iterables:
    if biggest_key is None or biggest_key < key:
      biggest_value = value
      biggest_key = key

  return biggest_value

product = 1
for _ in range(3):
  biggest = max_by_value(counts.items())
  counts.pop(biggest)
  product *= biggest

print(f'Product: {product}')
