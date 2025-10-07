#!/usr/bin/env python3

import json


def read_lp(k):
    with open(f'{k}.lp', 'r') as f:
        return f.read()


program_names = ["aux", "goal", "level_gen", "nature", "player_move", "visibility"]
game = { f'{k}_program': read_lp(k) for k in program_names }
empty_keys = ["level_state", "level_settings"]
for k in empty_keys:
    game[k] = ""
print(json.dumps(game))
