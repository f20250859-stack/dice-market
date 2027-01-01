open Dice_market

let fixed = List.map (fun w -> Strategy.Fixed w) [ 0.5; 1.; 1.5; 2.; 2.5; 3.; 3.5 ]
let scaled = List.map (fun k -> Strategy.Scaled k) [ 0.25; 0.5; 0.75; 1.; 1.25; 1.5 ]

let show strategy (r : Simulate.result) =
  Printf.printf "  %-12s %7.3f  (+/- %.3f)\n" (Strategy.name strategy) r.mean (2. *. r.std_error)

let () =
  let config = Game.default in
  let rounds = 50_000 in
  Printf.printf "Average profit per round, %d rounds, %.0f%% informed customers\n" rounds
    (100. *. config.informed);
  List.iter (fun s -> show s (Simulate.run config s ~rounds ~seed:1)) (fixed @ scaled);

  (* Choose on one set of rounds, then judge on rounds not used for choosing. *)
  let f, _ = Simulate.best config fixed ~rounds ~seed:1 in
  let s, _ = Simulate.best config scaled ~rounds ~seed:1 in
  print_endline "\nBest of each kind, on fresh rounds";
  List.iter (fun x -> show x (Simulate.run config x ~rounds ~seed:2)) [ f; s ];
  let d = Simulate.compare_pair config s f ~rounds ~seed:2 in
  Printf.printf "  %s minus %s: %.3f (+/- %.3f)\n" (Strategy.name s) (Strategy.name f) d.mean
    (2. *. d.std_error);

  print_endline "\nBest fixed width as more customers are informed";
  List.iter
    (fun informed ->
      let config = { config with informed } in
      let s, r = Simulate.best config fixed ~rounds ~seed:1 in
      Printf.printf "  %3.0f%% informed: %s, profit %.3f\n" (100. *. informed) (Strategy.name s) r.mean)
    [ 0.; 0.1; 0.2; 0.3; 0.4 ]
