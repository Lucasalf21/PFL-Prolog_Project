:- consult(utils).
:- use_module(library(lists)). 

% display_game/1
% Main predicate to display the current game state
% Input: GameState = [board(Size, Stones) | _]
% Prints the board with column numbers and stones
display_game([board(Size, Stones) | _]) :-
    nl,
    write('  '),                    
    display_column_numbers(Size),   
    nl,
    display_rows(board(Size, Stones), 0).  

% display_column_numbers/1
% Wrapper predicate for column number display
% Input: Size - board size
display_column_numbers(Size) :-
    display_column_numbers(0, Size).

% display_column_numbers/2
% Recursively prints column numbers from 0 to Size-1
% Base case: when current number equals Size
display_column_numbers(Size, Size) :- !.

% Recursive case: print current number and continue
display_column_numbers(N, Size) :-
    write(N), write(' '),         
    N1 is N + 1,                   
    display_column_numbers(N1, Size).

% display_rows/2
% Recursively displays each row of the board
% Input: Board - board(Size, Stones)
%        Row - current row number
% Base case: reached end of board
display_rows(Board, Row) :-
    board_size(Board, Size),
    Row = Size,                    
    !.                            

% Recursive case: display current row and continue
display_rows(Board, Row) :-
    board_size(Board, Size),
    Row < Size,                    
    write(Row), write(' '),        
    display_row(Board, Row, 0),    
    nl,                            
    NextRow is Row + 1,            
    display_rows(Board, NextRow).

% display_row/3
% Displays all cells in a single row
% Input: Board - board(Size, Stones)
%        Row - current row number
%        Col - current column number
% Base case: reached end of row
display_row(Board, _, Col) :-
    board_size(Board, Size),
    Col = Size,                    
    !.                            

% Recursive case: display current cell and continue
display_row(Board, Row, Col) :-
    board_size(Board, Size),
    Col < Size,                    
    display_cell(Board, Row, Col), 
    write(' '),                    
    NextCol is Col + 1,            
    display_row(Board, Row, NextCol).

% display_cell/3
% Displays a single cell based on its content
% Three cases: black stone, white stone, or empty

% Case 1: Black stone present
display_cell(board(_, Stones), Row, Col) :-
    member(stone(Col, Row, black), Stones),
    write('B').

% Case 2: White stone present
display_cell(board(_, Stones), Row, Col) :-
    member(stone(Col, Row, white), Stones),
    write('W').

% Case 3: Empty cell (no stone present)
display_cell(board(_, Stones), Row, Col) :-
    \+ member(stone(Col, Row, _), Stones),
    write('.').