N, K = map(int, input().split())
A = list(map(int, input().split()))

num_count = {i+1: 0 for i in range(K)}
for a in A:
    num_count[a] += 1

nums = num_count.values()
max_num = max(nums)

print(sum([1 if n >= max_num-1 else 0 for n in nums]))
