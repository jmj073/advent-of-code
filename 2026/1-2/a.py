#!/usr/bin/env python3

import sys
from functools import reduce
from operator import mul
from collections import Counter

def nth(n):
    return (lambda a: a[n])

IDs = map(int, sys.stdin)
counts = Counter(IDs)
print(reduce(mul, map(nth(0), counts.most_common()[:-4:-1])))
