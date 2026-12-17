#!/bin/sh
# Renders test pictures without a screen. usage: shoot.sh <folder> [views]
cd "$(dirname "$0")/.." && mkdir -p "$1"
xvfb-run -a -s "-screen 0 1280x720x24" "${GODOT:-godot}" --path . --audio-driver Dummy --resolution 960x540 res://tests/shots.tscn -- "$@"
