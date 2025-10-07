% 'Fog-of-war' is a cone in the direction that the player is facing

#const view_distance = 2.

% player sees themself
visible(R, C) :- at(R, C, player).

% left-facing entities see cells in a cone to the left
visible(Look_r, Look_c) :- setting(row(Look_r)), setting(col(Look_c)),
  at(1,1,looking),
  at(At_r, At_c, player),
  |Look_r - At_r| <= At_c - Look_c,
  At_c - Look_c <= view_distance.

% up-facing entities see cells in a cone upwards
visible(Look_r, Look_c) :- setting(row(Look_r)), setting(col(Look_c)),
  at(1,2,looking),
  at(At_r, At_c, player),
  |Look_c - At_c| <= At_r - Look_r,
  At_r - Look_r <= view_distance.

% right-facing entities see cells in a cone to the right
visible(Look_r, Look_c) :- setting(row(Look_r)), setting(col(Look_c)),
  at(2,1,looking),
  at(At_r, At_c, player),
  |Look_r - At_r| <= Look_c - At_c,
  Look_c - At_c <= view_distance.

% down-facing entities see cells in a cone downward
visible(Look_r, Look_c) :- setting(row(Look_r)), setting(col(Look_c)),
  at(2,2,looking),
  at(At_r, At_c, player),
  |Look_c - At_c| <= Look_r - At_r,
  Look_r - At_r <= view_distance.

% fog if things are in the wrong direction
observe(fog(R,C)) :- setting(row(R)), setting(col(C)),
    not visible(R,C).

% Without fog, observe everything
observe(at(R,C,O)) :- at(R,C,O), not observe(fog(R,C)).

% look direction is always known
observe(at(R,C,looking)) :- at(R,C,looking).

% With fog, only observe water/land and connections
observe(at(R,C,water)) :- at(R,C,water), observe(fog(R,C)).
observe(at(R,C,land)) :- at(R,C,land), observe(fog(R,C)).
observe(at(R,C,connection)) :- at(R,C,bridge), observe(fog(R,C)).
observe(at(R,C,connection)) :- at(R,C,broken_bridge), observe(fog(R,C)).

% Color the water appropriately (with/without fog)
decorate(bgcolor,R,C,hex_aac) :- at(R,C,water), observe(fog(R,C)).
decorate(bgcolor,R,C,hex_ddf) :- at(R,C,water), not observe(fog(R,C)).
