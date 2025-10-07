% 'Fog-of-war' is a cone in the direction that the player is facing

% left-facing entities see cells to the left
cell_in_look_direction(Look_r, Look_c, Entity) :-
  setting(row(Look_r)), setting(col(Look_c)),
  at(At_r, At_c, Entity),
  facing(left, Entity),
  Look_c < At_c.

% right-facing entities see cells to the right
cell_in_look_direction(Look_r, Look_c, Entity) :-
  setting(row(Look_r)), setting(col(Look_c)),
  at(At_r, At_c, Entity),
  facing(right, Entity),
  At_c < Look_c.

% upward-facing entities see cells above
cell_in_look_direction(Look_r, Look_c, Entity) :-
  setting(row(Look_r)), setting(col(Look_c)),
  at(At_r, At_c, Entity),
  facing(up, Entity),
  Look_r < At_r.

% downward-facing entities see cells below
cell_in_look_direction(Look_r, Look_c, Entity) :-
  setting(row(Look_r)), setting(col(Look_c)),
  at(At_r, At_c, Entity),
  facing(up, Entity),
  At_r < Look_r.

% fog if things are too far away
observe(fog(R1,C1)) :-
    setting(row(R1)), setting(col(C1)),
    at(R2,C2,player), facing(Direction, player),
    |R1 - R2| + |C1 - C2| > 2.

% fog if things are in the wrong direction
observe(fog(R1,C1)) :-
    setting(row(R1)), setting(col(C1)),
    at(R2,C2,player), facing(Direction, player),
    C1 != C2,
    R1 != R2,
    not cell_in_look_direction(R1, C1).

% Without fog, observe everything
observe(at(R,C,O)) :- at(R,C,O), not observe(fog(R,C)).

% With fog, only observe water/land and connections
observe(at(R,C,water)) :- at(R,C,water), observe(fog(R,C)).
observe(at(R,C,land)) :- at(R,C,land), observe(fog(R,C)).
observe(at(R,C,connection)) :- at(R,C,bridge), observe(fog(R,C)).
observe(at(R,C,connection)) :- at(R,C,broken_bridge), observe(fog(R,C)).

% Color the water appropriately (with/without fog)
decorate(bgcolor,R,C,hex_aac) :- at(R,C,water), observe(fog(R,C)).
decorate(bgcolor,R,C,hex_ddf) :- at(R,C,water), not observe(fog(R,C)).
