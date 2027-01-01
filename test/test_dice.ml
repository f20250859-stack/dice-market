open Dice_market

let close ?(eps = 1e-9) a b = Float.abs (a -. b) < eps

(* Every possible roll of n dice. *)
let rec all_rolls n =
  if n = 0 then [ [] ]
  else List.concat_map (fun rest -> List.init 6 (fun i -> (i + 1) :: rest)) (all_rolls (n - 1))

let test_estimates_are_exact () =
  List.iter
    (fun hidden ->
      let shown = [ 6; 2 ] in
      let totals = List.map (fun r -> float_of_int (8 + Dice.sum r)) (all_rolls hidden) in
      let n = float_of_int (List.length totals) in
      let mean = List.fold_left ( +. ) 0. totals /. n in
      let var = List.fold_left (fun a x -> a +. ((x -. mean) ** 2.)) 0. totals /. n in
      assert (close ~eps:1e-6 mean (Dice.fair_value ~shown ~hidden));
      assert (close ~eps:1e-6 (sqrt var) (Dice.std_dev ~hidden)))
    [ 0; 1; 2; 3; 4 ]

let test_quotes () =
  let q = Strategy.quote (Fixed 2.) ~shown:[ 3 ] ~hidden:2 in
  assert (close q.bid 8. && close q.ask 12.);
  let width hidden =
    let q = Strategy.quote (Scaled 1.) ~shown:[] ~hidden in
    q.ask -. q.bid
  in
  assert (width 4 > width 1 && close (width 0) 0.)

let test_trades () =
  let quote : Strategy.quote = { bid = 8.; ask = 12. } in
  assert (Game.decide ~quote ~opinion:13. = Buys);
  assert (Game.decide ~quote ~opinion:7. = Sells);
  assert (Game.decide ~quote ~opinion:10. = Walks_away);
  assert (close (Game.profit ~quote ~total:10. Buys) 2.);
  assert (close (Game.profit ~quote ~total:10. Sells) 2.);
  assert (close (Game.profit ~quote ~total:15. Buys) (-3.));
  assert (close (Game.profit ~quote ~total:15. Walks_away) 0.)

let test_simulation () =
  let run informed w =
    Simulate.run { Game.default with informed } (Fixed w) ~rounds:5_000 ~seed:3
  in
  (* Trading only with people who know the answer can never make money. *)
  Array.iter
    (fun p -> assert (p <= 0.))
    (Simulate.profits { Game.default with informed = 1. } (Fixed 1.) ~rounds:2_000 ~seed:3);
  (* With no informed customers, expected profit has an exact formula:
     dice * P(trade) * width, and P(trade) = 1 - width / opinion_error. *)
  let r = run 0. 2. in
  assert (Float.abs (r.mean -. 5.) < 4. *. r.std_error);
  assert (run 0.2 2. = run 0.2 2.)

let () =
  test_estimates_are_exact ();
  test_quotes ();
  test_trades ();
  test_simulation ();
  print_endline "All tests passed"
