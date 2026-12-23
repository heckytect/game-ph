# Bili ng Suka

A short Philippine-themed platformer. Lola needs vinegar for the adobo: get home before dinner.

## Three.js version (`web/`), 10 stages

Barangay, beach, rice terraces, Chocolate Hills, El Nido, underground river, Mayon, Manila at night, balete forest, and a Christmas fiesta.

**Play it: https://heckytect.github.io/game-ph/**

Or open `web/index.html` in a browser. It needs an internet connection, because Three.js loads from a CDN.

- `sim.js`: level data and game rules, no rendering
- `index.html`: 3D graphics, sound, input and menus
- `test.js`: `node web/test.js` checks the layouts and plays all 10 stages with a bot

To publish a change, commit it, then run `git subtree push --prefix web origin gh-pages`.

## Godot version (2D), 3 stages

Open this folder in Godot 4.7, or run `godot --path .`

Bot test: `godot --headless --fixed-fps 60 --path . --script res://tests/playthrough.gd`
(add `-- --level=1`, `2` or `3` to run one level; the three can run in parallel).

The two versions keep separate level data: `levels.gd` and the top of `web/sim.js`.

## Controls

Run: A/D or arrows. Jump: Space (hold for higher). Throw tsinelas: J or X. Pause: P. Mute: M. Gamepads work; the web version also has touch buttons.
