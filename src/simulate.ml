type result = { mean : float; std_error : float }

(* Play many rounds. Round i always uses the same seed, whatever the strategy. *)
let profits config strategy ~rounds ~seed =
  Array.init rounds (fun i ->
      Game.play config strategy (Random.State.make [| seed; i |]))

let summarise xs =
  let n = float_of_int (Array.length xs) in
  let mean = Array.fold_left ( +. ) 0. xs /. n in
  let squares = Array.fold_left (fun acc x -> acc +. ((x -. mean) ** 2.)) 0. xs in
  { mean; std_error = sqrt (squares /. (n -. 1.) /. n) }

let run config strategy ~rounds ~seed = summarise (profits config strategy ~rounds ~seed)

(* Compare two strategies round by round. Both face the same dice and customers,
   so most of the luck cancels out. *)
let compare_pair config a b ~rounds ~seed =
  let xs = profits config a ~rounds ~seed in
  let ys = profits config b ~rounds ~seed in
  summarise (Array.map2 ( -. ) xs ys)

let best config strategies ~rounds ~seed =
  let scored = List.map (fun s -> (s, run config s ~rounds ~seed)) strategies in
  match scored with
  | [] -> invalid_arg "best: no strategies"
  | first :: rest ->
    List.fold_left (fun (s, r) (s', r') -> if r'.mean > r.mean then (s', r') else (s, r)) first rest
