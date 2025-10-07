#!/bin/sh
set -e
for name in aux goal level_gen nature player_move visibility; do
    jq -r ".${name}_program" < game.json > "${name}.lp"
done
