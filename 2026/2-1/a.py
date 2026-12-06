#!/usr/bin/env python3

cur = 0
ans = 0

for color in input():
    n = "roygbv".find(color)
    ans += ((n - cur - 1) % 6) + 1
    cur = n

print(ans)
