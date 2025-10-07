% Player can do at most one action per time step
:- do(X), do(Y), X != Y.

% Effect of move(up;down;left;right): the player moves in the appropriate direction
move_result(R2,C2) :- do(move(D)), direction(D),
    at(R1,C1,player), movement(R1,C1,R2,C2,D).
next(R,C,player) :- move_result(R,C).
next(R,C,player) :- at(R,C,player), not move_result(R',C') : cell(R',C').

% Effect of look(direction)
% workaround to propagate direction of sight,
% since the next() predicate only understands world position.
% this is "nature memory" :)
% facing left:  "looking" entity located at 0,0
% facing up:    "looking" entity located at 0,1
% facing right: "looking" entity located at 1,0
% facing down:  "looking" entity located at 1,1
next(0,0,looking) :- do(look(left)).
next(0,1,looking) :- do(look(up)).
next(1,0,looking) :- do(look(right)).
next(1,1,looking) :- do(look(down)).
next(R,C,looking) :- at(R,C,looking), not do(look(D)) : direction(D).

% The player can't run through water (without a non-broken bridge)
:- next(R,C,player), at(R,C,water), not at(R,C,bridge).

% Flag, land, water and (broken) bridges stay in place
next(R,C,flag) :- at(R,C,flag).
next(R,C,land) :- at(R,C,land).
next(R,C,water) :- at(R,C,water).
next(R,C,bridge) :- at(R,C,bridge).
next(R,C,broken_bridge) :- at(R,C,broken_bridge).
