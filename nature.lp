% Player can do at most one action per time step
:- do(X), do(Y), X != Y.

flashlight_is_on :- at(R,C,flashlight), cell(R,C).

% Effect of move(up;down;left;right): the player moves in the appropriate direction
move_result(R2,C2) :- do(move(D)), direction(D),
    at(R1,C1,player), movement(R1,C1,R2,C2,D),
    not flashlight_is_on.
next(R,C,player) :- move_result(R,C).
next(R,C,player) :- at(R,C,player), not move_result(R',C') : cell(R',C').

% Effect of look(direction)
next(DR,DC,looking) :- do(look(Direction)), direction_index(DR,DC,Direction).
next(DR,DC,looking) :- at(DR,DC,looking), not do(look(D)) : direction(D).

% Effect of turning flashlight on/off
next(R,C,flashlight) :- cell(R,C),
  at(R,C,player),
  do(turn_on_flashlight).
next(R,C,flashlight) :- cell(R,C),
  at(R,C,flashlight),
  not do(turn_off_flashlight).

% The player can't run through water (without a non-broken bridge)
:- next(R,C,player), at(R,C,water), not at(R,C,bridge).

% Flag, land, water and (broken) bridges stay in place
next(R,C,flag) :- at(R,C,flag).
next(R,C,land) :- at(R,C,land).
next(R,C,water) :- at(R,C,water).
next(R,C,bridge) :- at(R,C,bridge).
next(R,C,broken_bridge) :- at(R,C,broken_bridge).
