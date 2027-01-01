# Dice market

A small market-making game in OCaml. Five dice are rolled in secret and shown one
at a time. Before each reveal, a bot offers to buy or sell a contract that pays
the final total, and a customer may take one side.

Some customers already know the total. The bot cannot tell who they are, so it
has to choose how far apart to set its two prices:

- **Too close:** informed customers take its money.
- **Too wide:** nobody trades.

## Model

- **Fair value** = dice showing + 3.5 for each hidden die.
- **Uncertainty** = square root of (hidden dice x 35/12).
- **Informed customers** (20% by default) trade whenever the price is wrong.
- **Other customers** value the contract at fair value plus a random error of up to 4.

Two kinds of strategy are compared: `Fixed` keeps the same distance from fair
value, and `Scaled` narrows its prices as more dice are shown.

## Results

Average profit per round over 50,000 rounds:

| Distance from fair value | Profit |
| --- | --- |
| 0.5 | -0.12 |
| 1.0 | 1.53 |
| 1.5 | 2.62 |
| **2.0** | **3.16** |
| 2.5 | 3.13 |
| 3.0 | 2.55 |
| 3.5 | 1.41 |

- **2.0 and 2.5 are too close to separate** with this many rounds.
- **Narrowing prices as dice are shown did not help.** On fresh rounds, the best
  scaled strategy earned 0.24 less per round than the best fixed one
  (+/- 0.02). Uninformed customers' errors stay the same size throughout, so
  narrowing gives up profit on them.
- **More informed customers favour wider prices.** The best distance tested moves
  from 2.0 to 2.5 once 30% are informed, and profit falls from 5.0 with none to
  1.6 at 40%.

## Testing

- Fair value and uncertainty are checked against every possible roll of up to 4 dice.
- With only informed customers, the bot must never make money.
- With none, simulated profit must match the exact formula:
  dice x width x (1 - width / 4).

## Build and run

Needs OCaml 4.14 or later and dune 3.0 or later.

```
dune test
dune exec bin/main.exe
```

The full run takes about a minute.

## Limits

The bot ignores what it already holds, customers trade one unit at a time, and
the customer model is made up, so the best width applies only to this game.
