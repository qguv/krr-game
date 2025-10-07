% 'Fog-of-war' is a ring of one around the player
observe(fog(R1,C1)) :-
    setting(row(R1)), setting(col(C1)),
    at(R2,C2,player), |C1-C2| >= 2.
observe(fog(R1,C1)) :-
    setting(row(R1)), setting(col(C1)),
    at(R2,C2,player), |R1-R2| >= 2.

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
