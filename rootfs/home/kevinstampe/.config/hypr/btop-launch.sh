#!/bin/sh
# Single-instance guard: bail out if a btop window already exists.
if hyprctl -j clients | grep -q 'dev\.tui\.btop'; then
    exit 0
fi

# --refocus: once btop's window has mapped (on ws 13 / eDP-1), return focus to
# workspace 1. Used at startup, where btop appears after lid-init has already
# focused ws 1 and would otherwise leave focus on 13.
if [ "$1" = "--refocus" ]; then
    (
        for _ in $(seq 50); do
            hyprctl -j clients | grep -q 'dev\.tui\.btop' && break
            sleep 0.2
        done
        hyprctl dispatch 'hl.dsp.focus({ workspace=1 })'
    ) &
fi

# Lock guards against two near-simultaneous launches racing past the check.
exec flock -n /tmp/btop-launch.lock \
    ghostty --class=dev.tui.btop -e btop
# The class must look like a reverse-DNS app id; ghostty silently ignores a
# bare --class=btop and keeps com.mitchellh.ghostty, which breaks window rules.
