% Number cells for tie-breaking
cell_no(R,C,N) :- setting(grid_width(W)), cell(R,C), N = (W*(R-1))+C.

% cone-based sight
visible(LookR, LookC) :- cell(LookR, LookC),
  observe(at(At_r, At_c, player)), cell(AtR, AtC),
  observe(at(DR, DC, looking)), direction_index(DR, DC, Direction),
  visible_from(At_r, At_c, Direction, LookR, LookC).

% Remember where you've seen what
remember(at(R,C,flag)) :- observe(at(R,C,flag)).
remember(at(LookR,LookC,empty)) :- cell(LookR, LookC),
    visible(LookR, LookC),
    observe(at(LookR,LookC,land)),
    not observe(at(LookR,LookC,flag)).
remember(at(R,C,bridge)) :- observe(at(R,C,bridge)).
remember(at(R,C,broken_bridge)) :- observe(at(R,C,broken_bridge)).
remember(at(R,C,passable)) :- remember(at(R,C,empty)).
remember(at(R,C,passable)) :- remember(at(R,C,bridge)).
memory(at(R,C,O)) :- remember(at(R,C,O)).
unknown(R,C) :- cell(R,C), observe(at(R,C,connection)),
    not memory(at(R,C,bridge)),
    not memory(at(R,C,broken_bridge)).
unknown(R,C) :- cell(R,C), observe(at(R,C,land)),
    not memory(at(R,C,flag)),
    not memory(at(R,C,empty)).

% If turning can gather information, do that!
looking_can_help(D) :- direction(D),
  not path_to_flag_known,
  observe(at(AtR, AtC, player)), cell(AtR, AtC),
  unknown(LookR, LookC), cell(LookR, LookC),
  visible_from(AtR, AtC, D, LookR, LookC).

flashlight_is_on :- observe(at(R,C,flashlight)), cell(R,C)

do(turn_on_flashlight) :- not flashlight_is_on, looking_can_help(D), direction(D).

do(look(left))  :-      looking_can_help(left), flashlight_is_on.
do(look(up))    :-  not looking_can_help(left),     looking_can_help(up), flashlight_is_on.
do(look(right)) :-  not looking_can_help(left), not looking_can_help(up),     looking_can_help(right), flashlight_is_on.
do(look(down))  :-  not looking_can_help(left), not looking_can_help(up), not looking_can_help(right), looking_can_help(down), flashlight_is_on.

do(turn_off_flashlight) :- flashlight_is_on, not looking_can_help(D) : direction(D).

% Consider where the player *can* next move to
possible_target(PR,PC) :- cell(PR,PC),
  memory(at(PR,PC,passable)),
  observe(at(R,C,player)), adjacent(R,C,PR,PC).
possible_target(PR,PC) :- cell(PR,PC),
  memory(at(PR,PC,flag)),
  observe(at(R,C,player)), adjacent(R,C,PR,PC).

% Choose among those that are on a shortest path to a
% yet unexplored cell..
max_path_length(M) :- setting(grid_width(W)), setting(grid_height(H)), M=W+H.
path_length(0..M) :- max_path_length(M).
reachable_within(PR,PC,PR,PC,1) :- possible_target(PR,PC).
reachable_within(PR,PC,R1,C1,I) :-
    possible_target(PR,PC), path_length(I),
    cell(R1,C1), reachable_within(PR,PC,R2,C2,I-1),
    adjacent(R1,C1,R2,C2), memory(at(R2,C2,passable)).
select_possible_target(PR,PC) :-
    not path_to_flag_known,
    reachable_within(PR,PC,R,C,I), unknown(R,C),
    not reachable_within(PR',PC',R',C',J) :
        possible_target(PR',PC'), unknown(R',C'), path_length(J), J < I.

% Or if you know how to get to the flag..
path_to_flag_known :-
    reachable_within(PR,PC,R,C,I),
    possible_target(PR,PC), path_length(I),
    memory(at(R,C,flag)).
select_possible_target(PR,PC) :-
    path_to_flag_known,
    reachable_within(PR,PC,R,C,I), memory(at(R,C,flag)),
    not reachable_within(PR',PC',R',C',J) :
        possible_target(PR',PC'), memory(at(R',C',flag)), path_length(J), J < I.

% .. and pick one of these (using tie-breaking if needed) ..
target(R,C) :- select_possible_target(R,C),
    not select_possible_target(R',C') : cell(R',C'), (R',C') < (R,C).

% .. and move towards it
do(move(down))  :- observe(at(R,C,player)), target(R+1,C), not flashlight_is_on, not do(turn_on_flashlight), not do(look(D)) : direction(D).
do(move(up))    :- observe(at(R,C,player)), target(R-1,C), not flashlight_is_on, not do(turn_on_flashlight), not do(look(D)) : direction(D).
do(move(left))  :- observe(at(R,C,player)), target(R,C-1), not flashlight_is_on, not do(turn_on_flashlight), not do(look(D)) : direction(D).
do(move(right)) :- observe(at(R,C,player)), target(R,C+1), not flashlight_is_on, not do(turn_on_flashlight), not do(look(D)) : direction(D).
