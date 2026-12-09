import sys

a = [1, 2, 3]
print(id(a))
sys.getrefcount(a)
sys.getrefcount(a)