(* https://atcoder.jp/contests/tdpc/tasks/tdpc_contest
   部分和 DP。作れる合計点の集合を bool 配列で持つ。 *)
let () =
  let n = Scanf.scanf " %d" (fun x -> x) in
  let p = Array.init n (fun _ -> Scanf.scanf " %d" (fun x -> x)) in
  let total = Array.fold_left ( + ) 0 p in
  let dp = Array.make (total + 1) false in
  dp.(0) <- true;
  Array.iter
    (fun pi ->
      for s = total - pi downto 0 do
        if dp.(s) then dp.(s + pi) <- true
      done)
    p;
  let count = Array.fold_left (fun acc b -> if b then acc + 1 else acc) 0 dp in
  Printf.printf "%d\n" count
