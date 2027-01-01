(* A strategy turns what is known into two prices: one to buy at, one to sell at. *)

type quote = { bid : float; ask : float }

type t =
  | Fixed of float   (* always the same distance either side of fair value *)
  | Scaled of float  (* distance = k * std dev, so it shrinks as dice are shown *)

let name = function
  | Fixed w -> Printf.sprintf "fixed %.2f" w
  | Scaled k -> Printf.sprintf "scaled %.2f" k

let quote strategy ~shown ~hidden =
  let fair = Dice.fair_value ~shown ~hidden in
  let half_width =
    match strategy with
    | Fixed w -> w
    | Scaled k -> k *. Dice.std_dev ~hidden
  in
  { bid = fair -. half_width; ask = fair +. half_width }
