# Crosswind in Prolog

A terminal implementation of the two-player connection game Crosswind, developed for Functional and Logic Programming (PFL) at FEUP in 2024/25. The project explores rule validation, graph search and heuristic AI through declarative programming.

## Features

- Configurable square board and four play modes: human vs. human, human vs. computer, computer vs. human and computer vs. computer.
- Move validation for occupied or out-of-bounds positions and four forbidden patterns: naked diagonal, knight bend, long switch and loose crosscut.
- A first-turn side-swap option for White (the pie rule).
- Breadth-first search to detect a stone connection across the board, and two computer-player difficulty levels.
- Easy AI chooses a random legal move. Hard AI greedily scores legal moves using position, blocking and target-edge presence; it does not search multiple future turns.

## Run locally

**Prerequisite:** SICStus Prolog, the interpreter specified in the [course report](README.pdf).

```bash
cd src
sicstus
```

At the Prolog prompt:

```prolog
consult('game.pl').
play.
```

Choose a mode, a board size and the difficulty of any computer players. Enter coordinates separately using zero-based indices, and end all input terms with a period (for example, `2.` or `y.`). Black aims to connect the top and bottom edges, and White aims to connect the left and right edges.

The original course report describes orthogonal connectivity; the implementation's shared neighbour predicate additionally includes diagonal offsets. The game is an academic implementation rather than a formally verified rules engine.

## Project structure

| File | Purpose |
| --- | --- |
| [src/game.pl](src/game.pl) | Game loop, turn management and input handling |
| [src/mechanics.pl](src/mechanics.pl) | Legal-move checks and connection detection |
| [src/bots.pl](src/bots.pl) | Random and greedy computer opponents |
| [src/board.pl](src/board.pl) | Text-mode board rendering |
| [src/config.pl](src/config.pl) | Menu and initial game configuration |
| [src/utils.pl](src/utils.pl) | Shared board and neighbour predicates |
| [README.pdf](README.pdf) | Game rules, sample boards and technical report |

## Authors

Lucas Alfonsi and Gonçalo Carvalho · FEUP, PFL 2024/25.
