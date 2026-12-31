let () =
  let a, b, x, y = Scanf.scanf "%d %d %d %d" (fun a b x y -> (a, b, x, y)) in
  print_int ((a * x) + (b * y))
