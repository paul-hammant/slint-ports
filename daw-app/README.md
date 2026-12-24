# daw-app

A port of [Device DAW](https://github.com/devicedaw/device), commit `2988be7`, from
Rust, Slint and C++ to Aether and aether-ui. It is not the official Device DAW and
its authors do not endorse it.

Copyright 2026 Chris Laupama and the Device DAW contributors.
AGPL-3.0-or-later, see [LICENSE](LICENSE). The Inter typeface is under the
[SIL Open Font Licence](assets/fonts).

    ../build.sh daw-app && ../build/daw-app.sh [Song.dsproj]

## Ported

- Timeline: audio, instrument and return tracks; clips moved, trimmed, split,
  duplicated; markers, loop, snapping, zoom.
- Piano roll: draw, move, resize, velocity, quantise.
- Mixer: faders, pan, sends, mute, solo, meters.
- Devices: five of the effects and a simple synth, with their panels.
- Undo and redo, and the original's `.dsproj` project format. Opening a project
  that uses something this port lacks says so, because saving would lose it.
- WAV import, and export of the mix or the loop as 16 or 24-bit WAV.

## Not ported

Recording; MIDI input; AU, VST3 and CLAP plugins; the other 39 or so devices and
the presets; automation; tempo changes along the song; groups, warping and
clip fades; Smart Fill, the assistant and MCP; stems, MP3, MIDI and Ableton export; the settings
panel and the light theme.

The engine runs on the window's own thread and not a real-time one, so a stalled
window can make a gap in the sound.

## Layout

`core/` the document, its commands and its file. `engine/` renders it. `ui/` the
panes, with `studio.ae` the state behind them and `host.ae` everything outside the window.
