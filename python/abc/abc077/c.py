import sys
sys.setrecursionlimit(999999999)

N = int(input())
A = list(map(int, input().split(' ')))
B = list(map(int, input().split(' ')))
C = list(map(int, input().split(' ')))

A.sort()
B.sort()
C.sort()

print(A)
print(B)
print(C)

# リストlの中にnより小さい数がいくつ含まれるか調べる再帰二分探索
# lはソート済み想定
# start, endは最初は0, len(l)を渡す
def binsearch(n, l, start, end):
    if end < start:
        return -1
    if start == end:
        return start
    i_center = (start + end) // 2
    if n <= l[i_center]:
        return binsearch(n, l, start, i_center)
    return binsearch(n, l, i_center+1, end)

def solve(N, A, B, C):
    # Cの各要素と組み合わせられるBの数
    c_to_b = [0] * N
    for i, c in enumerate(C):
        num = binsearch(c, B, 0, len(B))
        c_to_b[i] = num

    # Bの各要素と組み合わせられるAの数
    b_to_a = [0] * N
    for i, b in enumerate(B):
        num = binsearch(b, A, 0, len(A))
        b_to_a[i] = num

    print('C to B: ', c_to_b)
    print('B to A: ', b_to_a)

    # Bと組み合わせられるAの数の累積和
    b_to_a_cum = [0] * (N+1)
    cum = 0
    for i, n in enumerate(b_to_a):
        cum += n
        b_to_a_cum[i+1] = cum
    # 各Cに対する上記累積和の総和が答えになる
    ans = 0
    for i in range(N):
        num_b = c_to_b[i]
        ans += b_to_a_cum[num_b]

    return ans

print(solve(N, A, B, C))
