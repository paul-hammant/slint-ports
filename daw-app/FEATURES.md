# What daw-app does

And how, where it is not plain from the window. Back to [the README](README.md).

## Ported

- Timeline: audio, instrument and return tracks; clips moved, trimmed, faded, split,
  duplicated, cut, copied, pasted and silenced, several at once if you like (Shift-click them, or
  draw a box over an empty part of the lanes; Alt-drag copies); markers, named, coloured, reordered and copied, which take
  the clips and automation under them along when that is set; loop, snapping, zoom.
- The piano roll picks several notes, with a box or shift; they are moved, copied with alt, made
  longer, louder, glued and deleted together, by pointer or keys. A pen draws; velocities are
  pulled, or painted across. Notes and keys sound when they are pressed. It zooms in time and
  pitch, has the clip's ends to drag, and Smart Quantize puts notes on the grid they were
  played to, as the original does.
- The window's zoom, from half to twice, with Ctrl and + or −, or in the View menu.
- AI apps can read and edit the open song by the Model Context Protocol, once Settings › General ›
  Let AI apps control Device is on: Copy setup gives what to paste into one. It has the
  original's six tools and all of the edits it documents, checked together and done as one step
  to undo. Each app is asked about once; only programs of this user on this computer get in; and
  it is off till it is switched on. What an app points at is ringed in the window.
- The assistant (`Ctrl+Shift+A`, or the star in the header): asked in words, it edits the song,
  all of an answer checked first and done as one step to undo; or in Point mode it never edits,
  and rings what to use with a note by it. It is told the song and what is selected, and, with
  Settings › General › Let the assistant listen to audio, how that measures: loudness, bands, key
  and tempo, worked out here. `Ctrl+K` asks about a clip, and a device's menu about that. It
  needs an Anthropic API key, kept in the system's keychain (by `secret-tool` on Linux and
  `security` on macOS) and nowhere else, or given in `ANTHROPIC_API_KEY`; what is asked, with
  the song's notes and names and none of its sound, goes to Anthropic and is charged to that
  key. The newest Opus the key can use answers, or the model named in `DSTUDIO_ASSISTANT_MODEL`;
  one that Anthropic picks stands in where that declines. The tests have a server of their own:
  this has not been tried with the real one yet, nor on macOS. What to try by hand is in
  [`CHECK.md`](../CHECK.md).
- Getting started, in the assistant's panel: four steps for somebody new, each ringed.
- Musical typing: K, or the piano in the header, and the computer's keys play the open clip's
  instrument, once its notes were last pressed. If another window is gone to while one is held,
  a press in this one's timeline lets go of it.
- A clip's scale, its own or the song's, of seventeen kinds: its rows are lit, or shown alone.
- The step sequencer: a clip on a Drum Rack is played by steps, a row for each pad, and any
  other clip of notes can be, a row for each pitch. Steps are painted, and pulled for how hard,
  how late, how often and how long; rows are muted and soloed; there are nine rates, swing, and
  up to 64 steps over pages that follow the song. Its notes can be edited too, and the steps
  follow them; the grooves that Create makes for the drums are the original's, note for note.
- A clip of sound is stretched by dragging its end with shift: slower or faster, at its pitch.
- Clips that go round, of notes or of sound: drag the top of a clip's end to fill as much as
  you like, or set the loop in its editor, over its ruler or at its foot. A new clip of notes
  does from the start. One that goes round and is warped is not split, nor is it in the original.
- The Marquee tool, beside the pencil: drag a stretch of time across tracks, clips and all, and
  cut, copy, duplicate, split, loop or delete just that. `Ctrl+L` loops what is selected.
- Consolidate (`Ctrl+J`) makes clips one, notes as notes and sound as a new file; Bounce
  (`Ctrl+B`) plays a clip through its track's devices onto a track below; a track can be
  bounced in its own place, and a clip written out (their right-click menus). The window waits
  while one is rendered, where the original goes on.
- Smart Fill: while it is on, drag over a gap in a track to fill it with chords, a bass, a
  lead or an arp in the feel of a genre, in the song's key and note for note as the original
  has them (`core/library.ae`); to have the assistant write what you describe; or to record
  into it, round and round if you like.
- A clip's patterns, at the left of its notes: six at a time of chords, basses, leads or arps,
  from the original's own library, played in place of what the clip has until its Original is
  asked for again.
- A clip's shape, beside them: sixteen controls that thin its notes, lengthen, repeat, nudge
  or voice them, turn chords over or play them as an arp, each with a curve that can be drawn
  over the notes; what they were is kept. The same notes come out as in the original.
- A track of its own height: drag the foot of its header. The bottom panel is pulled by its top
  edge, folds to its tabs (P, or a double click there), and has a height for the clip, the
  devices and the mixer each, kept with the song; the assistant is pulled by its left.
- A song with changes is not left without being asked about, by New, Open or closing the window.
  It is kept aside every two minutes while it changes, and if the program stops, however it
  does, the next start opens it as it was. A take that was being recorded is on the disk.
- Audio files that are not where they were: a song that lacks some asks for a folder to look in,
  and takes those of the same name and length, as one step to undo; also in the File menu.
- The browser lists the songs of a projects folder, to be opened.
- The browser's files are heard when they are pressed, beside the song or instead of it, with a
  bar to stop, step through them and set how loud; twice puts one on a track.
- A new key for the song, with the notes of its clips moved to it if you like.
- Piano roll: draw, move, resize, velocity, quantise.
- Mixer: faders, pan, sends, mute, solo, meters.
- Warping: a clip of sound opened in the Clip tab follows the song's tempo, from its own,
  which is found by its transients; at another speed, higher or lower, or backwards. Double
  click the row of pins to pin a beat, and drag it; Shift slides the sound under it. Drums
  plays each hit as it was recorded, Melody and Vocal stretch, Auto does whichever suits a
  passage, and in Re-pitch the pitch goes with the speed. The stretcher is this port's own
  (`engine/warping.ae`): the original uses signalsmith-stretch, and the two will not sound
  quite the same. A warped clip can be split here, which the original refuses.
- Groups: `Ctrl+G` puts the selected track in one, and Out, in its strip, puts others in.
  A group has a fader, devices and sends of its own, folds away its tracks in the timeline
  and the mixer, and moves with them.
- Recording: arm tracks (R), choose what an audio track hears (In), and record sound and
  notes together as one step of undo. Takes are placed where they were heard, by the
  clocks of both devices. A count-in of one or two bars (right-click the record button);
  round a loop, notes pile up in one clip and sound makes a take of each time round.
- MIDI keyboards, found as they are plugged in: they play the tracks that are armed or
  monitored (I), whether or not the song is playing. The sustain pedal is heard, and by
  Synth V2 and the samplers the bend, by Synth V2 the wheel and a key pressed on; clips
  record the keys only, as the original's do.
- Automation: lanes for a track's volume, pan, mute, trim, width and mono, the synth's
  cutoff, resonance and output, every device parameter and its switch, and the master's
  volume. Click the line for a point, drag it, Shift-drag to bend, box, or draw with the
  pencil (`B`); `A` shows the lanes, and a control's right click offers its own; the choice of one has a
  search. Controls
  follow their lanes, and with Automation arm on, moving one while the song plays writes it.
- Tempo changes along the song: in the master's row choose Song › Tempo. A point holds its
  tempo, or by its right click ramps to the next. They are marked on the ruler, and the
  transport shows and sets the one at the playhead. Bars stay put and time stretches.
- Devices: a simple synth and all 39 of the effects, each with its panel and a drawing of
  what it does.
  - Dynamics and utility: compressor, limiter, mastering limiter, gate, glue
    compressor, multiband compressor, character compressor (six circuits, and a rider that
    keeps a level), transient shaper, utility, stereo widener.
  - Tone: Channel EQ, and the twelve-band Character EQ, whose bands can move with the sound;
    both are dragged by their points; auto filter; distortion,
    soft clipper, tape saturation, bit crusher.
  - Movement: tremolo, auto-panner, chorus, flanger, phaser, ring mod; the character mod's
    eleven machines; trance gate, whose steps are clicked on and off; shaper, seven lines
    over a cycle that are drawn on, and whose points can be automated or moved by an LFO (right-click
    one). Rates can follow the song's tempo.
  - Space and pitch: delay, echo (tape loop, drum, cartridge), reverb (room, hall, plate,
    spring, shimmer, haze), grains, pitch shifter, pitch corrector.
  - Restoration: de-hummer, de-esser, de-noiser, de-clipper.
  - Listening: tuner, and spectrum (as a line, a landscape, or over its past).

  Each has all of the original's parameters, but for the echo's own-placed heads.
- Synth V2, the original's large synth: two oscillators up to eight deep, a sub, seven kinds
  of noise, a filter, two envelopes, two waves, 32 routes, eight macros and four effects,
  with its 100 sounds. Right-click a knob to have one of the synth's own sources move it, or
  a macro take it; the Matrix and Macros pages list what does. An instrument track has the
  simple synth until it is given this or a sampler.
- Samplers, each in place of an instrument track's synth: the Sampler plays a sound over the
  keys, whole, looped or in slices cut by the beat, by its hits or by hand, with envelopes,
  a filter, a wave, glide and stretching to a note's length; the Pad Sampler has up to eight
  sounds that take turns; the Drum Rack has sixteen such pads, from C2. Load a sound from the
  card or by pressing it under Files with the track selected; press the picture or a pad to
  hear it; drag its flags and cuts; or right-click a clip to send it to a sampler.
- Chains: devices under one switch, with eight macros. The original's 85 are under Chains in
  the browser. Press a device's name to put it in a new one, or a chain's to add to it,
  save it, load another in its place or unpack it; the arrows on a card take a device in and
  out. Pick several effects by their headers, with shift for more, to copy them, put them in a
  chain or unpack theirs by keys. Right-click a knob in a chain to map it to a macro, whose card shows what it moves
  and between where; double-click a macro's name to change it.
- LFO: right-click a knob to have an LFO move it, by as much as its card says; an arc about
  the knob shows how far. One LFO moves any number of knobs on its track, and a knob takes
  three. They go by the song, or by themselves.
- Presets: the original's 549, from the name on a device's card or the arrows beside it. A
  star says it has been changed since. As in the original, there are none of your own to
  save.
- Sidechain: a compressor (plain, glue or character), a shaper or an echo's ducking can go by another track,
  as it leaves its fader. That track may be anywhere in the list; one that already hears
  this one is not offered.
- Delay compensation: a device that sees ahead lets its sound out late, and the rest of the
  song waits for it, so that every track stays together, live and in a file.
- Undo and redo, and the original's `.dsproj` project format. Opening a project
  that uses something this port lacks says so, because saving would lose it.
- A large window for every effect, from the arrow on its card: its picture with room to work
  in, meters of what goes in and comes out, and every control it has at once. One is open at a
  time. The original draws more in some of its pictures there: the history of a compressor's
  levels, a spectrum behind an EQ.
- Settings, under the gear (Ctrl+,), found by typing: the last song opened again, a folder for
  songs, whether playing goes back to where it began, the theme, effect windows; the input, its
  mute, the buffer and the recording offset; the instrument of new tracks and the keyboards.
- Keys as the original has them, where there is the same to do, each to be changed, looked for
  or left out in the settings; or those of eight other programs, by its own table of them.
- A light theme: every colour is written for the dark, and turned
  as it is drawn, by the original's own rule.
- An Ableton Live project (File menu), for Live 11 and later: each track played into a file
  after its devices, its notes beside it on a track that is turned off, the returns and their
  sends, and the tempo as it changes, with a page of notes on what is lost. Compressors,
  utilities and channel EQs can be Live's own instead. Not tried in Live itself; the original's
  own checker finds the demo song's set sound, and its files add up to the mix.
- Opening an Ableton Live set of Live 11 or later (File menu), packed or not: its tracks with
  their volume and pan, the clips of its arrangement with their warp markers, notes, and drum
  racks whose pads play a sample. A clip that loops becomes a clip to each round. Its groups,
  returns, tempo changes, Session clips, other devices and plugins are left out, and counted.
  Tried on sets that this port wrote and on made-up ones, not on one saved by Live.
- MP3 out, at 192 or 320 kbps, the mix or its stems; and AIFF, FLAC, Ogg and MP3 in. Both by
  way of the `ffmpeg` program, which has to be installed for them.
- WAV import, and export of the mix or the loop as 16 or 24-bit WAV; of each track by
  itself, dry of any return, into a new folder (File menu); and of a MIDI clip as a
  Standard MIDI File, at the song's tempo as it changes (the clip's menu).

## Not ported

- MIDI on other than Linux.
- AU, VST3 and CLAP plugins.
- Talking to the assistant.
- Hearing an instrument's sounds from the browser.
- The settings' pages for plugins and downloads.
- What goes to the original's own servers, crash reports, feedback and its check for updates:
  left out on purpose, since a port has no business there.

## Sound and time

The engine runs on a thread of its own, with its own copy of the song, so a window busy
drawing does not hold the sound up. The window reaches it only through `engine/desk.ae`.
On a virtual sound card here a key was heard after a median of 37 ms, and it was 83 ms when
the engine shared the window's thread. Half of that is the card's: under the gear it can
be asked to take 5 ms at a time, not 10, for 20 ms in all, from the next start. Here, with
no graphics card and all the drawing done by the processor, 5 ms dropped 2% of the sound.
What a device needs to see ahead (20 ms for a limiter or a gate, 6 for the
mastering limiter, 21 for the de-noiser and the pitch corrector,
20 for a shaper that shifts pitch, 43 for the pitch shifter, a character compressor's Lookahead,
2 or less for the rest) is added to that for every track.
The thread asks for no real-time priority, so a computer busy with other things can still
make a gap. If a machine's sound card misreports itself, put takes right with Recording
offset, under the gear.

Recording has been checked against a virtual sound card whose microphone hears its
speakers, and a stand-in for a keyboard. It has not been tried with real ones.

What is recorded goes to `media` in the song's folder, or until there is one to
`~/.local/share/device-aether/Unsaved recordings`, where it stays.
