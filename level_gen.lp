% The game is played on a 12x8 grid
#const w=12.
#const h=8.
#const n=w*h.
setting(grid_width(w)).
setting(grid_height(h)).
setting(row(1..H)) :- setting(grid_height(H)).
setting(col(1..W)) :- setting(grid_width(W)).

% Time bound: 100 steps
setting(time_bound(100)).

% Start looking in an arbitrary direction
1 { at(1..2,1..2,looking) } 1.

% Create some islands
1 { num_islands(4..8) } 1.
island(1..N) :- num_islands(N).
1 { topleft(R,C,I) : cell(R,C) } 1 :- island(I).
1 { bottomright(R,C,I) : cell(R,C) } 1 :- island(I).
:- island(I), topleft(R1,C1,I), bottomright(R2,C2,I), R1 >= R2.
:- island(I), topleft(R1,C1,I), bottomright(R2,C2,I), C1 >= C2.
% that are not too big..
:- island(I), topleft(R1,C1,I), bottomright(R2,C2,I),
    (R2-R1+1)*(C2-C1+1) >= 12.
% and that are non-overlapping..
on_island(R,C,I) :- cell(R,C), island(I),
    topleft(R1,C1,I), bottomright(R2,C2,I),
    R1 <= R, R <= R2, C1 <= C, C <= C2.
:- cell(R,C), on_island(R,C,I1), on_island(R,C,I2), I1 != I2.
% and even separated by water..
:- adjacent(R1,C1,R2,C2), on_island(R1,C1,I1), on_island(R2,C2,I2), I1 != I2.

% Define land and water based on the islands
at(R,C,land) :- on_island(R,C,I), island(I).
at(R,C,water) :- cell(R,C), not at(R,C,land).

% Forbid 2x2 squares of water
:- cell(R,C), cell(R,C+1), cell(R+1,C), cell(R+1,C+1),
    at(R,C,water), at(R,C+1,water), at(R+1,C,water), at(R+1,C+1,water).

% Generate possible bridge locations between the islands
{ connection(R,C) : cell(R,C), at(R,C,water) }.
:- adjacent(R1,C1,R2,C2), connection(R1,C1), connection(R2,C2).
connection_justified(R,C) :- connection(R,C), direction(D),
    movement(R,C,R1,C1,D1), at(R1,C1,land),
    opposite_direction(D1,D2),
    movement(R,C,R2,C2,D2), at(R2,C2,land).
:- connection(R,C), not connection_justified(R,C).

% The islands must form a connected graph with possible bridges
pos_link(I1,I2) :- island(I1), island(I2), I1 < I2, connection(R,C),
    movement(R1,C1,R,C,D), movement(R,C,R2,C2,D), direction(D),
    on_island(R1,C1,I1), on_island(R2,C2,I2).
pos_link(I1,I2) :- pos_link(I2,I1).
transitive_pos_link(I1,I2) :- pos_link(I1,I2).
transitive_pos_link(I1,I3) :- pos_link(I1,I2), transitive_pos_link(I2,I3).
:- island(I1), island(I2), I1 != I2, not transitive_pos_link(I1,I2).

% For each possible bridge, either it's broken or not
1 { at(R,C,bridge); at(R,C,broken_bridge) } 1 :- connection(R,C).
% and there must be a significant number of broken bridges
:- B = #count { R,C : at(R,C,bridge) },
    NB = #count { R,C : at(R,C,broken_bridge) },
    |B-NB| > 2.

% Define links with (non-broken) bridges between islands
link(I1,I2) :- island(I1), island(I2), I1 < I2, at(R,C,bridge),
    movement(R1,C1,R,C,D), movement(R,C,R2,C2,D), direction(D),
    on_island(R1,C1,I1), on_island(R2,C2,I2).
link(I1,I2) :- link(I2,I1).

% The player is randomly placed
1 { at(R,C,player) : cell(R,C), at(R,C,land) } 1.
player_on_island(I) :- at(R,C,player), on_island(R,C,I), island(I).
% The flag is randomly placed
1 { at(R,C,flag) : cell(R,C), at(R,C,land) } 1.
flag_on_island(I) :- at(R,C,flag), on_island(R,C,I), island(I).
% They are reachable from each other, but not too close
reachable(I1,I2) :- reachable(I1,I2,D).
reachable(I,I,0) :- island(I).
reachable(I1,I3,D) :-
    num_islands(N), D <= N,
    island(I1), island(I2), island(I3),
    link(I1,I2), reachable(I2,I3,D-1).
:- player_on_island(I), flag_on_island(I).
:- player_on_island(I1), flag_on_island(I2), link(I1,I2).
:- player_on_island(I1), flag_on_island(I2),
    not reachable(I1,I2).
:- player_on_island(I1), flag_on_island(I2),
    reachable(I1,I2,2).

% All islands must be connected to some other island
:- island(I1),
    not link(I1,I2) : island(I2), I1 != I2.

% Randomize level generation
#heuristic at(RANDINT(1,8),RANDINT(1,12),player). [10,true]
#heuristic at(RANDINT(1,2),RANDINT(1,2),looking). [10,true]
#heuristic at(RANDINT(1,8),RANDINT(1,12),flag). [10,true]
#heuristic at(RANDINT(1,8),RANDINT(1,12),water). [10,true]
#heuristic at(RANDINT(1,8),RANDINT(1,12),water). [10,true]
#heuristic at(RANDINT(1,8),RANDINT(1,12),water). [10,true]
#heuristic at(RANDINT(1,8),RANDINT(1,12),water). [10,true]
#heuristic topleft(RANDINT(1,8),RANDINT(1,12),1). [10,true]
#heuristic topleft(RANDINT(1,8),RANDINT(1,12),2). [10,true]
#heuristic topleft(RANDINT(1,8),RANDINT(1,12),3). [10,true]
#heuristic topleft(RANDINT(1,8),RANDINT(1,12),4). [10,true]

% Visualization info
decorate(game_type,grid).
decorate(label,flag,font_f024).
decorate(label,player,font_f007).
decorate(label,bridge,font_25a0).
decorate(label,broken_bridge,font_2717).
decorate(label,connection,font_2022).
decorate(label,water,empty).
decorate(label,land,empty).
decorate(label,looking,empty).
decorate(label,flashlight,font_f0eb).
