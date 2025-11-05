:- consult(mechanics).  
:- consult(config).     
:- consult(board).      
:- consult(bots).       

% move(+GameState, +Move, -NewGameState)
% Main move predicate that handles a single game turn
% GameState = [Board, PlayerNum, Diff1, Diff2, SwitchFlag]
% Move = (Row, Col)
% Updates game state after a valid move is made
move(GameState, (Row, Col), NewGameState) :-
    GameState = [Board, PlayerNum, Diff1, Diff2, SwitchFlag],
    get_player_color(PlayerNum, Color),
    valid_move(Board, Row, Col, Color),
    make_move(Board, Row, Col, Color, NewBoard),
    handle_move_result(NewBoard, Color, PlayerNum, Diff1, Diff2, SwitchFlag, NewGameState).

% Recursive fallback for invalid moves
% Returns to game loop if move is invalid
move(GameState, (_Row, _Col), _NewGameState) :-
    GameState = [Board, PlayerNum, _Diff1, _Diff2, _SwitchFlag],
    get_player_color(PlayerNum, Color),
    get_invalid_reason(Board, _Row, _Col, Color, Reason),
    format('~w detected at (~w, ~w)! Please choose another move.\n', [Reason, _Row, _Col]),
    game_loop(GameState).

% get_invalid_reason/5
% Retrieves the reason for an invalid move
get_invalid_reason(board(Size, _), Row, Col, _, 'Invalid position') :-
    \+ valid_position(Size, Row, Col).

get_invalid_reason(board(Size, Stones), Row, Col, _, 'Stone overlay') :-
    valid_position(Size, Row, Col),
    \+ empty_point(Stones, Row, Col).

get_invalid_reason(board(Size, Stones), Row, Col, Color, 'Naked diagonal') :-
    valid_position(Size, Row, Col),
    empty_point(Stones, Row, Col),
    \+ no_naked_diagonals(Stones, Row, Col, Color).

get_invalid_reason(board(Size, Stones), Row, Col, Color, 'Knight bend') :-
    valid_position(Size, Row, Col),
    empty_point(Stones, Row, Col),
    no_naked_diagonals(Stones, Row, Col, Color),
    \+ no_knight_bends(Stones, Row, Col, Color).

get_invalid_reason(board(Size, Stones), Row, Col, Color, 'Long switch') :-
    valid_position(Size, Row, Col),
    empty_point(Stones, Row, Col),
    no_naked_diagonals(Stones, Row, Col, Color),
    no_knight_bends(Stones, Row, Col, Color),
    \+ no_long_switch(Stones, Row, Col, Color).

get_invalid_reason(board(Size, Stones), Row, Col, Color, 'Loose crosscut') :-
    valid_position(Size, Row, Col),
    empty_point(Stones, Row, Col),
    no_naked_diagonals(Stones, Row, Col, Color),
    no_knight_bends(Stones, Row, Col, Color),
    no_long_switch(Stones, Row, Col, Color),
    \+ no_loose_crosscuts(Stones, Row, Col, Color).

% handle_move_result/7
% Handles the result of a move based on whether it's a winning move
% If game is over, displays winner and prompts for new game
handle_move_result(NewBoard, Color, _PlayerNum, _Diff1, _Diff2, _SwitchFlag, _NewGameState) :-
    game_over([NewBoard, _PlayerNum, _Diff1, _Diff2, _SwitchFlag], _Winner),
    display_game([NewBoard]),
    format('~w wins!~n', [Color]),
    play_again_prompt.

% Continues game if move is not winning
% Switches player and updates game state
handle_move_result(NewBoard, _Color, PlayerNum, Diff1, Diff2, SwitchFlag, NewGameState) :-
    \+ game_over([NewBoard, _PlayerNum, _Diff1, _Diff2, _SwitchFlag], _Winner),
    switch_player(PlayerNum, NextPlayer),
    NewGameState = [NewBoard, NextPlayer, Diff1, Diff2, SwitchFlag],
    display_game(NewGameState),
    game_loop(NewGameState).

% game_loop/1
% Main game loop for computer players
% Handles computer's turn including move selection and execution
game_loop(GameState) :-
    [Board, PlayerNum, Diff1, Diff2, SwitchFlag | _] = GameState,
    board_size(Board, Size),
    get_player_color(PlayerNum, Color),
    should_use_bot(PlayerNum, Diff1, Diff2),  % Checks if current player is computer
    format('Current Player: ~w~n', [Color]),
    handle_computer_turn(Color, SwitchFlag, GameState, Size).
% Main game loop for human players
game_loop(GameState) :-
    [Board, PlayerNum, Diff1, Diff2, SwitchFlag | _] = GameState,
    board_size(Board, Size),
    get_player_color(PlayerNum, Color),
    \+ should_use_bot(PlayerNum, Diff1, Diff2),  % Checks if current player is human
    format('Current Player: ~w~n', [Color]),
    handle_human_turn(Color, SwitchFlag, GameState, Size).

% Handle computer's turn when it's White's turn and switch is available
handle_computer_turn(white, true, GameState, Size) :-
    handle_computer_switch(GameState, Size).

% Handle regular computer move when no switch is available
handle_computer_turn(_Color, _SwitchFlag, GameState, Size) :-
    handle_computer_move(GameState, Size).

% Handle human's turn when it's White's turn and switch is available
handle_human_turn(white, true, GameState, Size) :-
    handle_human_switch(GameState, Size).

% Handle regular human move when no switch is available
handle_human_turn(_Color, _SwitchFlag, GameState, Size) :-
    handle_human_move(GameState, Size).

% handle_computer_move/2
% Handles computer player move selection and execution
% Uses bot difficulty to determine move strategy
handle_computer_move(GameState, _Size) :-
    [_, PlayerNum, Diff1, Diff2, _SwitchFlag] = GameState,
    get_player_color(PlayerNum, Color),
    get_bot_difficulty(PlayerNum, Diff1, Diff2, Difficulty),
    format('Computer (~w) is thinking...~n', [Color]),
    choose_move(GameState, Difficulty, (Row, Col)),
    format('Computer plays: Row ~w, Column ~w~n', [Row, Col]),
    Move = (Row, Col),
    move(GameState, Move, _NewGameState).

% handle_human_move/2
% Handles human player move input and execution
% Prompts for row and column coordinates
handle_human_move(GameState, Size) :-
    format('Enter row (0-~d): ', [Size - 1]),
    read(Row),
    format('Enter column (0-~d): ', [Size - 1]),
    read(Col),
    Move = (Row, Col),
    move(GameState, Move, _NewGameState).

% handle_human_switch/2
% Handles the pie rule (switch sides) option for human players
handle_human_switch(GameState, Size) :-
    write('Do you wish to switch sides with the other player (y/n)?\n'),
    read(Response),
    handle_switch_response(Response, GameState, Size).

% handle_computer_switch/2
% Handles the pie rule decision for computer players
handle_computer_switch(GameState, Size) :-
    write('Computer is thinking if it should switch...\n'),
    [_, PlayerNum, Diff1, Diff2, _SwitchFlag] = GameState,
    get_bot_difficulty(PlayerNum, Diff1, Diff2, Difficulty),
    computer_switch(GameState, Difficulty, Response),
    handle_switch_response(Response, GameState, Size).

% handle_switch_response/3
% Processes the response to a switch offer
% Implements the pie rule by swapping player difficulties
handle_switch_response(y, GameState, _Size) :-
    [Board, PlayerNum, Diff1, Diff2, _SwitchFlag] = GameState,
    write('Players have been swapped...\n'),
    game_loop([Board, PlayerNum, Diff2, Diff1, false]).

handle_switch_response(n, GameState, _Size) :-
    [Board, PlayerNum, Diff1, Diff2, _SwitchFlag] = GameState,
    write('Players have not been swapped...\n'),
    game_loop([Board, PlayerNum, Diff1, Diff2, false]).

handle_switch_response(_, GameState, Size) :-
    write('Please enter a valid option!\n'),
    handle_human_switch(GameState, Size).

% should_use_bot/3
% Determines if current player should be controlled by computer
% True if difficulty > 0 for current player
should_use_bot(1, Diff1, _) :- Diff1 > 0.  % Black is computer
should_use_bot(2, _, Diff2) :- Diff2 > 0.  % White is computer

% get_bot_difficulty/4
% Retrieves difficulty setting for current computer player
get_bot_difficulty(1, Diff1, _, Diff1).    % Get Black's difficulty
get_bot_difficulty(2, _, Diff2, Diff2).    % Get White's difficulty

% play/0
% Main entry point for the game
% Launches game menu
play :-
    menu.

% play_again_prompt/0
% Handles end-of-game options
% Prompts player to start new game or quit
play_again_prompt :-
    write('Do you want to play again? (y/n): '),
    read(Response),
    handle_response(Response).

% handle_response/1
% Processes response to play again prompt
handle_response(y) :-
    play.

handle_response(n) :-
    write('Thanks for playing!\n'),
    abort.

handle_response(_) :-
    write('Please enter a valid option!'),
    play_again_prompt.