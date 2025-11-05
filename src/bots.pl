:- consult(mechanics).        
:- use_module(library(random)). 
:- use_module(library(lists)).  
:- use_module(library(between)).

% valid_moves(+GameState, -ListOfMoves)
% Gets all valid moves for the current game state
% GameState = [Board, PlayerNum | _]
% ListOfMoves = list of (Row, Col) coordinates
valid_moves([Board, PlayerNum | _], ListOfMoves) :-
    get_player_color(PlayerNum, Color),
    board_size(Board, Size),
    MaxIndex is Size - 1,
    findall((Row, Col), (
        between(0, MaxIndex, Row),
        between(0, MaxIndex, Col),
        valid_move(Board, Row, Col, Color)
    ), ListOfMoves).

% choose_random_move(+GameState, -Move)
% Selects a random move from all valid moves
% Used by level 1 AI and as fallback
choose_random_move(GameState, Move) :-
    valid_moves(GameState, Moves),
    length(Moves, L),
    L > 0,
    random_member(Move, Moves).

% choose_move(+GameState, +Level, -Move)
% Main move selection predicate with different AI levels

% Level 1: Random valid move
choose_move(GameState, 1, Move) :-
    choose_random_move(GameState, Move).

% Level 2: Improved Greedy approach
% Evaluates all possible moves and selects the highest scoring one
choose_move(GameState, 2, BestMove) :-
    [Board, PlayerNum | _] = GameState,
    valid_moves(GameState, Moves),
    get_player_color(PlayerNum, Color),
    evaluate_moves(Board, Moves, Color, ScoredMoves),
    keysort(ScoredMoves, SortedMoves),
    reverse(SortedMoves, [_Score-BestMove|_]).

% computer_switch/3
% Handles the computer's decision to switch sides

% Level 1: Random switch decision
computer_switch(_GameState, 1, Response) :-
    random_member(Response, [y, n]).

% Level 2: Strategic switch decision based on position evaluation
computer_switch(GameState, 2, Response) :-
    [Board, _PlayerNum | _] = GameState,
    evaluate_position(Board, white, WhiteScore),
    evaluate_position(Board, black, BlackScore),
    (BlackScore > WhiteScore -> Response = y ; Response = n).

% evaluate_moves(+Board, +Moves, +Color, -ScoredMoves)
% Evaluates all possible moves and assigns scores
% Returns list of Score-Move pairs
evaluate_moves(Board, Moves, Color, ScoredMoves) :-
    findall(
        Score-Move,
        (
            member(Move, Moves),
            evaluate_move(Board, Move, Color, Score)
        ),
        ScoredMoves
    ).

% evaluate_move(+Board, +Move, +Color, -Score)
% Evaluates a single move considering multiple factors:
% - Position value (center and edges)
% - Blocking opponent moves
% - Edge connections
evaluate_move(board(Size, Stones), (Row, Col), Color, Score) :-
    NewStones = [stone(Col, Row, Color)|Stones],
    position_value(Size, Row, Col, PositionScore),
    blocking_value(Size, NewStones, Row, Col, Color, BlockingScore),
    edge_connection_value(Size, NewStones, Color, ConnectionScore),
    Score is PositionScore + BlockingScore * 2 + ConnectionScore * 3.

% position_value/4
% Calculates value of a position based on:
% - Distance from center (closer is better)
% - Edge bonuses for connection opportunities
position_value(Size, Row, Col, Score) :-
    Center is Size // 2,
    RowDist is abs(Row - Center),
    ColDist is abs(Col - Center),
    (Row =:= 0 -> EdgeBonus1 = 20 ; EdgeBonus1 = 0),
    (Row =:= Size - 1 -> EdgeBonus2 = 20 ; EdgeBonus2 = 0),
    (Col =:= 0 -> EdgeBonus3 = 20 ; EdgeBonus3 = 0),
    (Col =:= Size - 1 -> EdgeBonus4 = 20 ; EdgeBonus4 = 0),
    CenterScore is 30 - (RowDist + ColDist) * 5,
    Score is CenterScore + EdgeBonus1 + EdgeBonus2 + EdgeBonus3 + EdgeBonus4.

% blocking_value/6
% Calculates value of blocking opponent's moves
% Higher score for moves that block multiple opponent stones
blocking_value(Size, Stones, Row, Col, Color, Score) :-
    opposite_color(Color, OppColor),
    findall(1, (
        neighbor((Row, Col), (NRow, NCol)),
        check_valid_pos(Size, NRow, NCol),
        member(stone(NCol, NRow, OppColor), Stones)
    ), Blocks),
    length(Blocks, BlockCount),
    Score is BlockCount * 15.

% edge_connection_value/4
% Calculates value of moves that connect to edges
% Higher score for moves that progress toward winning condition
edge_connection_value(Size, Stones, Color, Score) :-
    get_edge_type(Color, Edge1, Edge2),
    count_edge_stones(Size, Stones, Color, Edge1, Count1),
    count_edge_stones(Size, Stones, Color, Edge2, Count2),
    Score is (Count1 + Count2) * 25.

% Edge type helpers
get_edge_type(black, top, bottom).
get_edge_type(white, left, right).

% count_edge_stones/5
% Counts stones on a specific edge
count_edge_stones(Size, Stones, Color, Edge, Count) :-
    findall(1, (
        edge_position(Size, Edge, X, Y),
        member(stone(X, Y, Color), Stones)
    ), Counts),
    length(Counts, Count).

% edge_position/4
% Gets valid positions along specified edge
edge_position(Size, top, X, 0) :- 
    UpperBound is Size-1,
    between(0, UpperBound, X).
edge_position(Size, bottom, X, Y) :- 
    Y is Size-1, 
    between(0, Y, X).
edge_position(Size, left, 0, Y) :- 
    UpperBound is Size - 1,
    between(0, UpperBound, Y).
edge_position(Size, right, X, Y) :- 
    X is Size-1, 
    between(0, X, Y).

% Utility predicates

% check_valid_pos/3
% Verifies if position is within board bounds
check_valid_pos(Size, Row, Col) :-
    integer(Row), integer(Col),
    Row >= 0, Row < Size,
    Col >= 0, Col < Size.

% evaluate_position/3
% Evaluates overall position strength for switching decisions
evaluate_position(board(Size, Stones), Color, Score) :-
    get_edge_type(Color, Edge1, Edge2),
    count_edge_stones(Size, Stones, Color, Edge1, Count1),
    count_edge_stones(Size, Stones, Color, Edge2, Count2),
    Score is (Count1 + Count2) * 25.