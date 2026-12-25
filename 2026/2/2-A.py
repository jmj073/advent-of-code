#!/usr/bin/env python3

from collections import Counter

counts = Counter(input())

prev = 0
ans = 0

for i, c in enumerate("rvbgyo"):
    i *= -1
    if counts[c] == 0:
        continue

    ans += ((i - prev - 1) % 6) + 1
    ans += (counts[c] - 1) * 6
    prev = i

print(ans)
