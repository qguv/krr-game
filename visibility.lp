% 'Fog-of-war' is a cone in the direction that the player is facing

view_distance(2).

% right-facing entities see cells in a cone to the right
visible_to(Look_r, Look_c, Entity) :-
  setting(row(Look_r)), setting(col(Look_c)),
  at(At_r, At_c, Entity),
  facing(right, Entity),
  |Look_r - At_r| <= Look_c - At_c,
  view_distance(View_n), 
  Diff_c <= View_n.

% fog if things are in the wrong direction
observe(fog(R1,C1)) :-
    setting(row(R1)), setting(col(C1)),
    at(R2,C2,player), facing(Direction, player),
    C1 != C2,
    R1 != R2,
    not visible_to(R1, C1, player).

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
