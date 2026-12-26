W = int(input())
S1 = list(input())
S2 = list(input())

def main():
    prev = [0, 0, 0]  # [上, 下, なし]
    if S1[0] == '.':
        prev[0] = 1
    if S2[0] == '.':
        prev[1] = 1
    if W == 1:
        print(max(prev))
        return

    for i in range(1, W):
        current = [0, 0, 0]
        if S1[i] == '.':
            current[0] = max(prev[1], prev[2]) + 1
        if S2[i] == '.':
            current[1] = max(prev[0], prev[2]) + 1
        current[2] = max(prev)

        prev = current.copy()

    print(max(current))

main()
