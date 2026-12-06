#!/usr/bin/env python3

import sys
from functools import reduce
from operator import mul

def nth(n):
    return (lambda a: a[n])

cnt_arr = [0] * 1000

for line in sys.stdin:
    num = int(line)
    cnt_arr[num] += 1

s = sorted(enumerate(cnt_arr), key=nth(1), reverse=True)
ans = reduce(mul, map(nth(0), s[:3]))

print(ans)
