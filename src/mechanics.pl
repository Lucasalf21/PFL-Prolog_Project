:- consult(utils).
:- use_module(library(lists)).
:- use_module(library(between)).

% get_player_color/2
% Maps player numbers to colors
get_player_color(1, black).
get_player_color(2, white).

% switch_player/2
% Alternates between players
switch_player(1, 2).
switch_player(2, 1).

% valid_move/4
% Validates a move by checking all game rules
% Returns true if move is legal according to all constraints
valid_move(board(Size, Stones), Row, Col, Color) :-
    check_valid_position(Size, Row, Col),
    check_empty_point(Stones, Row, Col),
    check_no_naked_diagonals(Stones, Row, Col, Color),
    check_no_knight_bends(Stones, Row, Col, Color),
    check_no_long_switch(Stones, Row, Col, Color),
    check_no_loose_crosscuts(Stones, Row, Col, Color).

% check_valid_position/3
% Ensures move is within board boundaries
check_valid_position(Size, Row, Col) :-
    valid_position(Size, Row, Col),
    !.
check_valid_position(_, _, _) :-
    write('The selected position is not valid.\n'),
    write('Make sure you selected in-bounds integers as coordinates.\n'),
    fail.

% check_empty_point/3
% Verifies selected point has no stone
check_empty_point(Stones, Row, Col) :-
    empty_point(Stones, Row, Col),
    !.
check_empty_point(_, _, _) :-
    %write('You can\'t overlay stones! Select an empty position.\n'),
    fail.

% check_no_naked_diagonals/4
% Ensures move doesn't create naked diagonal pattern
check_no_naked_diagonals(Stones, Row, Col, Color) :-
    no_naked_diagonals(Stones, Row, Col, Color),
    !.
check_no_naked_diagonals(_, _, _, _) :-
    %write('Naked diagonal detected! Try again.\n'),
    fail.

% check_no_knight_bends/4
% Ensures move doesn't create knight bend pattern
check_no_knight_bends(Stones, Row, Col, Color) :-
    no_knight_bends(Stones, Row, Col, Color),
    !.
check_no_knight_bends(_, _, _, _) :-
    %write('Knight bend detected! Try again.\n'),
    fail.

% check_no_long_switch/4
% Ensures move doesn't create long switch pattern
check_no_long_switch(Stones, Row, Col, Color) :-
    no_long_switch(Stones, Row, Col, Color),
    !.
check_no_long_switch(_, _, _, _) :-
    %write('Long switch detected! Try again.\n'),
    fail.

% check_no_loose_crosscuts/4
% Ensures move doesn't create loose crosscut pattern
check_no_loose_crosscuts(Stones, Row, Col, Color) :-
    no_loose_crosscuts(Stones, Row, Col, Color),
    !.
check_no_loose_crosscuts(_, _, _, _) :-
    %write('Loose crosscut detected! Try again.\n'),
    fail.

% valid_position/3
% Checks if position is within board boundaries
valid_position(Size, Row, Col) :-
    integer(Row),
    integer(Col),
    Row >= 0,
    Col >= 0,
    Row < Size,
    Col < Size.

% empty_point/3
% Verifies no stone exists at given coordinates
empty_point(Stones, Row, Col) :-
    \+ member(stone(Col, Row, _), Stones).

% no_naked_diagonals/4
% Detects naked diagonal pattern:
% Two same-colored stones diagonally adjacent
% without supporting stones
no_naked_diagonals(Stones, Row, Col, Color) :-
    \+ (
        member((RO, CO), [(1,1), (1,-1), (-1,1), (-1,-1)]),
        
        Row1 is Row + RO,
        Col1 is Col + CO,

        Row2 is Row + RO,     Col2 is Col,      
        Row3 is Row,          Col3 is Col + CO,  
        
        member(stone(Col1, Row1, Color), Stones),
        
        \+ member(stone(Col2, Row2, Color), Stones),
        \+ member(stone(Col3, Row3, Color), Stones)
    ).

% no_knight_bends/4
% Detects knight bend pattern:
% 2×3 area with specific stone arrangement
no_knight_bends(Stones, Row, Col, Color) :-
    \+ (
        opposite_color(Color, OppositeColor),
        member((RO1, CO1, RO2, CO2), [
            (2,0, 2,1),  (2,0, 2,-1),   (-2,0, -2,1),  (-2,0, -2,-1),
            (0,2, 1,2),  (0,2, -1,2),   (0,-2, 1,-2),  (0,-2, -1,-2),
            (1,0, 1,2),  (1,0, 1,-2),   (-1,0, -1,2),  (-1,0, -1,-2),
            (0,1, 2,1),  (0,1, -2,1),   (0,-1, 2,-1),  (0,-1, -2,-1)
        ]),

        Row1 is Row + RO1,  Col1 is Col + CO1,
        Row2 is Row + RO2,  Col2 is Col + CO2,

        MinRow is min(Row, min(Row1, Row2)),
        MaxRow is max(Row, max(Row1, Row2)),
        MinCol is min(Col, min(Col1, Col2)),
        MaxCol is max(Col, max(Col1, Col2)),

        findall((R,C),
            ( between(MinRow, MaxRow, R),
              between(MinCol, MaxCol, C),
              empty_point(Stones, R, C)
            ),
            Empties
        ),
        length(Empties, 4),

        member(stone(Col1, Row1, OppositeColor), Stones),
        member(stone(Col2, Row2, Color), Stones)
    ).

% no_long_switch/4
% Detects long switch pattern:
% 2×4 area with alternating color arrangement
no_long_switch(Stones, Row, Col, Color) :-
    \+ (
        opposite_color(Color, OppColor),
        member((RO, CO), [
            (3,1), (3,-1), (-3,1), (-3,-1),
            (1,3), (-1,3), (1,-3), (-1,-3)
        ]),

        Row1 is Row + RO,  Col1 is Col + CO,
        Row2 is Row + RO,  Col2 is Col,
        Row3 is Row,       Col3 is Col + CO,

        MinRow is min(Row, min(Row1, Row2)),
        MaxRow is max(Row, max(Row1, Row2)),
        MinCol is min(Col, min(Col1, Col2)),
        MaxCol is max(Col, max(Col1, Col3)),

        findall((R,C),
            ( between(MinRow, MaxRow, R),
              between(MinCol, MaxCol, C),
              empty_point(Stones, R, C)
            ),
            Empties
        ),
        length(Empties, 5),

        member(stone(Col1, Row1, Color), Stones),
        member(stone(Col2, Row2, OppColor), Stones),
        member(stone(Col3, Row3, OppColor), Stones)
    ).

% no_loose_crosscuts/4
% Detects loose crosscut pattern:
% 3×3 area with specific stone arrangement
no_loose_crosscuts(Stones, Row, Col, Color) :-
    \+ (
        opposite_color(Color, OppColor),
        member((RO, CO), [(2,2), (2,-2), (-2,2), (-2,-2)]),

        Row1 is Row + RO,  Col1 is Col + CO,
        Row2 is Row + RO,  Col2 is Col,
        Row3 is Row,       Col3 is Col + CO,

        MinRow is min(Row, min(Row1, Row2)),
        MaxRow is max(Row, max(Row1, Row2)),
        MinCol is min(Col, min(Col1, Col2)),
        MaxCol is max(Col, max(Col1, Col3)),

        findall((R,C),
            ( between(MinRow, MaxRow, R),
              between(MinCol, MaxCol, C),
              empty_point(Stones, R, C)
            ),
            Empties
        ),
        length(Empties, 6),

        member(stone(Col1, Row1, Color), Stones),
        member(stone(Col2, Row2, OppColor), Stones),
        member(stone(Col3, Row3, OppColor), Stones)
    ).

% make_move/5
% Executes a move if valid and returns new board state
make_move(board(Size, Stones), Row, Col, Color, board(Size, NewStones)) :-
    valid_move(board(Size, Stones), Row, Col, Color),
    NewStones = [stone(Col, Row, Color)|Stones].

% game_over/2
% Checks win conditions for both players
% Returns winning player if game is over

% Check white victory (left to right connection)
game_over([Board, PlayerNum, _Diff1, _Diff2, _SwitchFlag], Winner) :-
    get_player_color(PlayerNum, Player),
    Player = white,
    connected_edges(Board, Player, left, right),
    Winner = Player,
    !.

% Check black victory (top to bottom connection)
game_over([Board, PlayerNum, _Diff1, _Diff2, _SwitchFlag], Winner) :-
    get_player_color(PlayerNum, Player),
    Player = black,
    connected_edges(Board, Player, top, bottom),
    Winner = Player,
    !.

% connected_edges/4
% Verifies if path exists between two board edges
connected_edges(Board, Player, Edge1, Edge2) :-
    edge_positions(Board, Edge1, Player, Positions1),
    edge_positions(Board, Edge2, Player, Positions2),
    member(Start, Positions1),
    member(End, Positions2),
    path_exists(Board, Start, End, Player).

% edge_positions/4
% Gets list of stone positions on specified edge
edge_positions(board(_, Stones), top, black, Positions) :-
    findall((Col, 0), member(stone(Col, 0, black), Stones), Positions).
edge_positions(board(Size, Stones), bottom, black, Positions) :-
    EndRow is Size - 1,
    findall((Col, EndRow), member(stone(Col, EndRow, black), Stones), Positions).
edge_positions(board(_, Stones), left, white, Positions) :-
    findall((0, Row), member(stone(0, Row, white), Stones), Positions).
edge_positions(board(Size, Stones), right, white, Positions) :-
    EndCol is Size - 1,
    findall((EndCol, Row), member(stone(EndCol, Row, white), Stones), Positions).

% path_exists/4
% Main predicate for finding path between points using BFS
path_exists(_, [X|_], [X], _, _) :- 
    write('Unexpected pattern in BFS path_exists/5.\n'), fail.

path_exists(Board, Start, End, Player) :-
    bfs(Board, [Start], End, Player, []).

% bfs/5
% Breadth-first search implementation for path finding
bfs(_, [End | _], End, _, _).
bfs(Board, [Current | Rest], End, Player, Visited) :-
    findall(Next, (
        neighbor(Current, Next),
        contains_stone(Board, Next, Player),
        \+ member(Next, Visited)
    ), NextNodes),
    append(Rest, NextNodes, Queue),
    bfs(Board, Queue, End, Player, [Current | Visited]).

% contains_stone/3
% Checks if position contains player's stone
contains_stone(board(_, Stones), (Col, Row), Player) :-
    member(stone(Col, Row, Player), Stones).