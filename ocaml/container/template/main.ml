(* 整数を1つ読み込む *)
let next_int () = Scanf.scanf " %d" Fun.id

(* 固定個数の整数をタプルで読み込む（ここでは2個） *)
let fixed_ints () = Scanf.scanf " %d %d" (fun a b -> (a, b))

(* 整数をn個読み込んで配列にする *)
let ints n = Array.init n (fun _ -> next_int ())

let () =
  ()
