% board_size/2
% Gets size from board term
board_size(board(Size, _), Size).

% opposite_color/2
% Gets opposite color for given color
opposite_color(black, white).
opposite_color(white, black).

% neighbor/2
% Gets orthogonal and diagonal neighbors
neighbor((X, Y), (NX, NY)) :-
    member((DX, DY), [(-1,0), (1,0), (0,-1), (0,1), (-1,-1), (1,1)]),
    NX is X + DX,
    NY is Y + DY.