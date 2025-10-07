% Predicates for (adjacent) cells
cell(R,C) :- setting(row(R)), setting(col(C)).
direction(left;right;up;down).
opposite_direction(left,right).
opposite_direction(up,down).
opposite_direction(D1,D2) :- opposite_direction(D2,D1).
movement(R,C,R,C+1,right) :- cell(R,C), cell(R,C+1).
movement(R,C,R,C-1,left) :- cell(R,C), cell(R,C-1).
movement(R,C,R+1,C,down) :- cell(R,C), cell(R+1,C).
movement(R,C,R-1,C,up) :- cell(R,C), cell(R-1,C).
adjacent(R1,C1,R2,C2) :- direction(D), movement(R1,C1,R2,C2,D).

% Because the next() predicate in "Nature's moves" can only
% update the positions of objects in the world, 
% we encode the current direction that the player is looking
% using the position of an object called "looking".
% This is a form of "nature memory" as discussed after class one day. :)
direction_index(1,1,left).
direction_index(1,2,up).
direction_index(2,1,right).
direction_index(2,2,down).

% Cone-based visibility
#const view_distance = 2.
visible_from(At_r, At_c, left, Look_r, Look_c) :-
  setting(row(At_r)),
  setting(col(At_c)),
  setting(row(Look_r)),
  setting(col(Look_c)),
  |Look_r - At_r| <= At_c - Look_c,
  At_c - Look_c <= view_distance.
visible_from(At_r, At_c, up, Look_r, Look_c) :-
  setting(row(At_r)),
  setting(col(At_c)),
  setting(row(Look_r)),
  setting(col(Look_c)),
  |Look_c - At_c| <= At_r - Look_r,
  At_r - Look_r <= view_distance.
visible_from(At_r, At_c, right, Look_r, Look_c) :-
  setting(row(At_r)),
  setting(col(At_c)),
  setting(row(Look_r)),
  setting(col(Look_c)),
  |Look_r - At_r| <= Look_c - At_c,
  Look_c - At_c <= view_distance.
visible_from(At_r, At_c, down, Look_r, Look_c) :-
  setting(row(At_r)),
  setting(col(At_c)),
  setting(row(Look_r)),
  setting(col(Look_c)),
  |Look_c - At_c| <= Look_r - At_r,
  Look_r - At_r <= view_distance.
