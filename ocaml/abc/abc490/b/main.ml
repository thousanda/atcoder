(* 整数を1つ読み込む *)
let next_int () = Scanf.scanf " %d" Fun.id

(* 整数をn個読み込んで配列にする *)
let ints n = Array.init n (fun _ -> next_int ())

(* 配列の合計 *)
let sum = Array.fold_left ( + ) 0

let num_same a b n shift =
  Array.mapi
    (fun i x ->
      let j = (i + shift) mod n in
      Bool.to_int (x = b.(j)))
    a
  |> sum

let () =
  let n = next_int () in
  let a = ints n in
  let b = ints n in

  Array.init n (num_same a b n) |> Array.fold_left max 0 |> Printf.printf "%d\n"
