% Goal: reach the flag
win :- at(R,C,player), at(R,C,flag).

% You lose if time runs out..
lose(timeout) :- current_time(T), setting(time_bound(S)), T >= S.
