N = int(input())
A = list(map(int, input().split(' ')))
B = list(map(int, input().split(' ')))

result = 0
for i in range(N):
    temp = sum([1 if A[j] == B[(j+i)%N] else 0 for j in range(N)])
    if temp > result:
        result = temp

print(result)
    
