(* One round: dice are rolled in secret and shown one at a time.
   Before each reveal the bot quotes, and one customer may trade one unit.

   Some customers are informed: they already know the total.
   The rest are not: their opinion is fair value plus a random error.
   The bot cannot tell which kind it is facing. *)

type config = {
  dice : int;
  informed : float;       (* chance that a customer is informed *)
  opinion_error : float;  (* an uninformed opinion is off by up to this much *)
}

let default = { dice = 5; informed = 0.2; opinion_error = 4. }

type customer = Buys | Sells | Walks_away

let decide ~(quote : Strategy.quote) ~opinion =
  if opinion > quote.ask then Buys
  else if opinion < quote.bid then Sells
  else Walks_away

(* The bot's profit once the total is known. *)
let profit ~(quote : Strategy.quote) ~total = function
  | Buys -> quote.ask -. total
  | Sells -> total -. quote.bid
  | Walks_away -> 0.

let play config strategy rng =
  let rolls = Dice.roll rng config.dice in
  let total = float_of_int (Dice.sum rolls) in
  let rec go shown to_come pnl =
    match to_come with
    | [] -> pnl
    | next :: rest ->
      let hidden = List.length to_come in
      let quote = Strategy.quote strategy ~shown ~hidden in
      (* Always draw both numbers, so that every strategy faces
         the same customers when given the same seed. *)
      let is_informed = Random.State.float rng 1. < config.informed in
      let error = Random.State.float rng (2. *. config.opinion_error) -. config.opinion_error in
      let opinion =
        if is_informed then total else Dice.fair_value ~shown ~hidden +. error
      in
      let pnl = pnl +. profit ~quote ~total (decide ~quote ~opinion) in
      go (next :: shown) rest pnl
  in
  go [] rolls 0.
