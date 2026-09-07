N = int(input())
A = list(map(int, input().split()))

flags = {a: 0 for a in A}
for a in A:
    flags[a] = (flags[a] + 1) % 2
        
print(sum([k * v for k, v in flags.items()]))
