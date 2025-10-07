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
cell_in_look_direction(R1, C1, P) :- 
