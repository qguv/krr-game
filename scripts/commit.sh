#!/bin/sh
set -e
game="$(ls | grep game | head -n 1)"
mv "$game" game.json
git add game.json
git commit -m "$game"
