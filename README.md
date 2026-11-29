# Crosswind in Prolog

A terminal implementation of Crosswind, a two-player connection game. Black tries to connect the top and bottom edges, and White tries to connect the left and right edges with orthogonally adjacent stones.

**Team** · Lucas Alfonsi and Gonçalo Carvalho.

## Key Features

- **Rule checking** rejects moves that create any of Crosswind’s four forbidden patterns. White can choose to swap sides on its first turn.
- **Flexible play** supports a selectable board size, two human players, mixed play, or two computer opponents.
- **Two bot strategies** use either random legal moves or a heuristic based on position, blocking, and contact with target edges. [Move selection](src/bots.pl)

## Run locally

Use SICStus Prolog, the interpreter specified in the [course report](README.pdf).

```bash
cd src
sicstus
```

At the Prolog prompt, enter:

```prolog
consult('game.pl').
play.
```

Choose a mode, then follow the prompts for board size and bot difficulty. In a human turn, enter the row and column separately, using zero-based indices. The report includes board examples and diagrams of the forbidden patterns.
