(* What we believe about the total of some dice when only a few are showing. *)

let mean_of_one = 3.5
let variance_of_one = 35. /. 12.

let sum = List.fold_left ( + ) 0

(* Best estimate of the total: what we can see, plus 3.5 per hidden die. *)
let fair_value ~shown ~hidden =
  float_of_int (sum shown) +. (float_of_int hidden *. mean_of_one)

(* How uncertain the total still is. Variances of separate dice add up. *)
let std_dev ~hidden = sqrt (float_of_int hidden *. variance_of_one)

let roll rng n = List.init n (fun _ -> 1 + Random.State.int rng 6)
