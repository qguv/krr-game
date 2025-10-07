% 'Fog-of-war' is a cone in the direction that the player is facing

% player sees themself
visible(R, C) :- at(R, C, player).

% cone-based sight
visible(Look_r, Look_c) :-
  setting(row(At_r)),
  setting(col(At_c)),
  setting(row(Look_r)),
  setting(col(Look_c)),
  direction_index(DR, DC, Direction),
  at(DR, DC, looking),
  at(At_r, At_c, player),
  visible_from(At_r, At_c, Direction, Look_r, Look_c).

% fog if things are in the wrong direction, or too far away
observe(fog(R,C)) :- setting(row(R)), setting(col(C)),
    not visible(R,C).

% Without fog, observe everything
observe(at(R,C,O)) :- at(R,C,O), not observe(fog(R,C)).

% Look direction is always known
observe(at(R,C,looking)) :- at(R,C,looking).

% With fog, only observe water/land and connections
observe(at(R,C,water)) :- at(R,C,water), observe(fog(R,C)).
observe(at(R,C,land)) :- at(R,C,land), observe(fog(R,C)).
observe(at(R,C,connection)) :- at(R,C,bridge), observe(fog(R,C)).
observe(at(R,C,connection)) :- at(R,C,broken_bridge), observe(fog(R,C)).

% Color the water appropriately (with/without fog)
decorate(bgcolor,R,C,hex_aac) :- at(R,C,water), observe(fog(R,C)).
decorate(bgcolor,R,C,hex_ddf) :- at(R,C,water), not observe(fog(R,C)).
