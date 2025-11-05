:- consult(board).   
:- use_module(library(lists)).            

% initial_state/2
% Sets up the initial game state based on configuration
% Input: GameConfig = [Mode, Size, Diff1, Diff2]
%   Mode: Game mode (1-4)
%   Size: Board size
%   Diff1: Black player difficulty (0 for human)
%   Diff2: White player difficulty (0 for human)
% Output: GameState = [Board, PlayerNum, Diff1, Diff2, SwitchFlag]
initial_state(GameConfig, GameState) :-
    [_, Size, Diff1, Diff2] = GameConfig,
    Board = board(Size, []),         
    GameState = [Board, 1, Diff1, Diff2, true],  
    display_game(GameState),       
    game_loop(GameState).          

% menu/0
% Main menu interface for game configuration
% Displays options and handles mode selection
menu :-
    write('Welcome to Crosswind!\n'),
    write('-----------------------\n'),
    write('Please select a game mode:\n'),
    write('1 - Human vs Human\n'),
    write('2 - Human vs Computer\n'),
    write('3 - Computer vs Human\n'),
    write('4 - Computer vs Computer\n'),
    write('Choose an option: '),
    read(Mode),
    choose_mode(Mode).

% choose_mode/1
% Handles different game mode configurations
% Mode 1: Human vs Human
choose_mode(1) :-
    write('Human vs Human selected\n'),
    write('Enter board size (e.g., 5 for 5x5): '),
    read(Size),
    validate_size(Size),
    initial_state([1, Size, 0, 0], _). 

% Mode 2: Human vs Computer
% Human plays Black (first), Computer plays White
choose_mode(2) :-
    write('Human vs Computer selected\n'),
    write('Enter Computer difficulty (1-2): '),
    read(Diff),
    validate_difficulty(Diff),
    write('Enter board size (e.g., 5 for 5x5): '),
    read(Size),
    validate_size(Size),
    initial_state([2, Size, 0, Diff], _). 

% Mode 3: Computer vs Human
% Computer plays Black (first), Human plays White
choose_mode(3) :-
    write('Computer vs Human selected\n'),
    write('Enter Computer difficulty (1-2): '),
    read(Diff),
    validate_difficulty(Diff),
    write('Enter board size (e.g., 5 for 5x5): '),
    read(Size),
    validate_size(Size),
    initial_state([3, Size, Diff, 0], _).  

% Mode 4: Computer vs Computer
% Both players are computer-controlled
choose_mode(4) :-
    write('Computer vs Computer selected\n'),
    write('Enter first Computer difficulty (1-2): '),
    read(Diff1),
    validate_difficulty(Diff1),
    write('Enter second Computer difficulty (1-2): '),
    read(Diff2),
    validate_difficulty(Diff2),
    write('Enter board size (e.g., 5 for 5x5): '),
    read(Size),
    validate_size(Size),
    initial_state([4, Size, Diff1, Diff2], _).

% Handle invalid mode selection
choose_mode(_) :-
    write('Invalid mode selected. Please try again.\n'),
    menu.

% Validation Predicates

% validate_size/1
% Ensures board size is a positive integer
% Input: Size - proposed board size
validate_size(Size) :-
    integer(Size),
    Size > 0,
    !.
validate_size(_) :-
    write('Invalid size. Please enter a positive integer.\n'),
    fail.

% validate_difficulty/1
% Ensures difficulty level is either 1 or 2
% Input: Diff - proposed difficulty level
validate_difficulty(Diff) :-
    integer(Diff),
    Diff > 0,
    Diff =< 2,
    !.
validate_difficulty(_) :-
    write('Invalid difficulty. Please enter 1 or 2.\n'),
    fail.