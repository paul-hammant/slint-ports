# What Concaet does

Back to [the README](README.md).

## Ported

- Start screen, bin, preview, inspector and timeline, in the original's dark theme.
- Clips dragged from the bin, between lanes, trimmed, split, duplicated; snapping,
  the magnetic timeline, several timelines, lanes hidden, muted, locked and sized.
- Film strips and waves; volume and fades set on the clip.
- Titles, ten shapes, adjustment layers; position, scale, rotation and opacity by
  handles in the preview or by number; detached audio.
- Speed, one or one that changes: a curve through points on a graph of doublings, eased or
  straight, or one of six ready-made shapes. The film strip, the wave and the sound follow it.
- A voice at another speed is as high as it was, unless asked to go up and down with it. The
  stretcher is Bungee, as the original's is, ported here, and gives back what the C++ does. It is
  worked out once for a clip, out of the way; until then the pitch goes with the speed.
- Keyframes on place, size, turn, opacity, volume, every number of a mask and every
  setting of an effect: diamonds in the inspector and on the ruler, and a pane with
  the dopesheet and the curves. Eases are CSS's cubic timings, as in the original.
- A picture pulled wider or higher, with keys; its edges cropped; and six ways for it to meet
  what is under it. Light is what is mixed, at a gamma of 2.4, as the original mixes it.
- Masks on video and stills: six shapes, stacked by adding, subtracting and
  intersecting, with feather and expansion, held by grips in the preview.
- **Added here**, and not in the original: a mask that follows what it is on, from the playhead
  to the clip's end, as it moves, turns and grows. It is found by the corner tracker of the
  original's stabilizer. What comes of it are ordinary keys on the mask, which the original plays.
- An effect held to one of its clip's masks, or to a new one that cuts nothing else. The
  original keeps this in its project files but neither offers nor draws it; a file that has
  one looks different here.
- All 47 of the original's effects, 57 filters and 29 transitions, by its own shaders, checked
  against all of its own reference values for them. A filter goes on a layer over the lanes, as much of it
  as you like; its card shows it on a small view drawn here, where the original has
  photographs.
- All 25 of the original's effects on sound, by FFmpeg's own filters as the original has them: each
  comes to the very chain the original says it does. A clip's are worked out once, out of the
  way, and it sounds as it did until then. A setting is one thing for all of the clip.
- Treatments: loudness brought to a broadcast level, noise taken out and a voice lifted, each a switch
  on a clip's Audio page with its settings under it, or on all the clips that are chosen.
- Level meters beside the lanes, on a scale of decibels, with the loudest of the last moment and a
  light for a sound that was too loud. They show what is heard, not what was made ahead of it.
- Sound layers: effects on the sum of all that is heard while one runs, by a strength and fades.
- Voiceovers: words recorded over the film as it plays, from a microphone of your choosing with its
  level and its gain, counted in or not, with the film silent or not, and a script that scrolls.
  A take is one clip however often it is paused, on a lane over the film where it was spoken; it is
  written as it is heard, and one that a crash cut off is put back in the bin. The pane takes the
  bin's place, where the original's floats. A take begins at the frame that the sound card says was
  heard with the film's first, by half a second of comparing its clock with the microphone's. With
  this repository's pretend sound card that is some 30 ms early; no real one has been tried. If the film's
  sound runs dry meanwhile, it says how far out the take may be.
- Timelines in timelines: a clip that is another timeline, placed, masked, sped up and given effects
  as a film is, over what is under it. The original keeps these in its project files but neither
  makes nor draws them; a file that has one looks different here. Made from the clips chosen, or
  from a timeline's tab, and opened by two presses.
- Stabilize: a film's shake is measured once, as it waits, and taken out from then on by how
  smooth it is to be, or as if on a tripod, with no more zoom than is allowed. What was measured
  is kept, in `~/.cache/concaet/stabilize`, as the original writes it.
- Adjust, a page for every clip with a picture: temperature and tint, light and its tones,
  sharpness, fade and vignette, three wheels and four curves, all with keys but the curves.
- Effects, filters and transitions from folders, as the original keeps its own: a manifest and a
  WGSL shader, compiled here and run on the processor. [`EFFECTS.md`](EFFECTS.md) says how to make
  one; the app's own are kept and run the same way.
- Whole pictures by the graphics card, through OpenGL 4.1: clips laid, turned, masked and mixed over
  each other, with their effects, filters, LUTs and transitions, and brought back once, when all of
  it is done. The preview and the export are both made so, with the processor for
  whatever that cannot do and where there is none that will do. The original's shaders are turned
  into OpenGL's language here, a person's own as well, so nothing is made beforehand. The View menu
  turns it off, as `CONCAET_GPU=off` does. Titles and shapes are drawn, films read and the
  window itself painted by the processor. Only Linux, and nobody has tried a real card yet:
  `./card-speed.sh` says what yours does.
- A project that is saved has a copy of every effect and LUT it uses that does not come with the
  app, in a folder beside it, `Film effects` for `Film.concat`, so that it opens with them on
  another computer. They are there while it is open, and stand in for none that is here already:
  the original also takes a later version from a project, and this does not. What it keeps in
  `effects` in a project's own folder is read, and left alone.
- LUTs from `.cube` files, read as the original reads them, those for ACEScct in log. A copy is
  kept for every project, in `~/.config/concaet/luts`; a project names the look it uses
  and says when that is not here.
- All 29 of its transitions, checked the same way. One lies half either side of its cut, and
  both clips run on through it, or are held at a frame where a file has no more.
- Which of a film's sounds a clip plays, when it has several: a language, a commentary, a
  microphone each. What there are is asked of `ffprobe`, which comes with FFmpeg.
- The window in the original's 26 other languages, by its own translations, from View, Language.
  A `locales/de.json` beside the settings puts words of your own over them, or adds a language, by
  the original's keys or by the English. What the original does not say in the same words stays
  English, as do effects and their settings, which are English there too. Arabic, Hebrew, Persian
  and Urdu are written from the right, but the window is not turned round for them.
- The dark theme and the light one, in the original's own colours, with its six accents or one of
  your own, from the View menu; remembered. The playhead stays lime, where the original lets that
  be chosen as well, and the size of everything is the display's.
- The pauses in a talk, found and cut out with the timeline closed up over them, by the button with
  two bars or the Edit menu. Silero's small neural network says where somebody speaks, as it does
  for the original, and how loud it is beside the voice what else is heard: applause stays, a fan
  does not. One person's pause that is another's line stays, as does a title put in one. They are
  marked on the timeline, which the original does in its transcript.
- A song's beats, and which begin a bar, heard by the neural network that the original hears them
  by, Beat This!, which is written out here in Aether and says the same to a thousandth. They are
  marked along its clips, edges catch on them, clips over the song are cut on them or laid one
  after another to change on them. A minute of music takes a few seconds, out of the window's way,
  and once.
- What is said on the timeline, as text, heard by OpenAI's Whisper, which is written out here in
  Aether and says what whisper.cpp does. It is got from whisper.cpp's author when a button asks for
  it, 78 to 488 MB by its size, and hears on this computer: nothing is sent. Words that are chosen
  in the text are cut out of the film, as are "um", a word said twice, and phrases like "you know";
  what is heard is found again by its words, and is kept for the next time. Base takes some 5
  seconds to a minute of talk on four cores.
- Captions of what is said, each word lit, boxed or popping in as it is said, in the original's seven
  styles, three sizes and three places; or out of a SubRip file, and into one. They stay with the
  words they were heard as: cut, move, split or speed up the film and they go with it. Each can be
  written anew, split, merged, moved and given a word that matters. They are titles on a lane of
  their own, in the project as the original has them. A title in letters that the app's typeface has
  not, Russian, Greek, Japanese or Korean, is in one of this computer's. Arabic, Hebrew, Hindi and
  other scripts that run from the right or join their letters are not set as they should be yet.
- Undo and redo, and the original's `.concat` project format. Opening a project
  that uses something this port lacks says so, because saving would lose it.
- Export to MP4 in H.264, HEVC or AV1.

## Not ported

Cutting people out by a model; effects from the original's Hub; shorts out of a talk, the original's faster
model for some languages (Parakeet), speech, voices and every other AI feature; stickers and templates;
HDR; movable panels and accounts.

Films are decoded on the window's thread, and without a graphics card that will do pictures are
composed by the processor: 1080p previews well at half size, and 4K sources or many layers will
drop frames. Importing reads a
file's whole sound into memory, so a long film takes a moment.
