# concat-app

A video editor: a port of [Concat](https://github.com/jub0t/Concat), commit
`06ae7e5`, from Rust and Slint to Aether and aether-ui. It is not the official
Concat, and its author does not endorse it. Concat's name and logo are not
licensed with its source, so this port has no logo, and needs a name of its own
before anyone distributes it.

Copyright 2026 Jareer Abdullah and Concat contributors.
AGPL-3.0-or-later, see [LICENSE](LICENSE). The Hanken Grotesk typeface is under the
[SIL Open Font Licence](assets/fonts/LICENSE-HankenGrotesk.txt), the icons are
[Lucide's](assets/LICENSE-Lucide.txt).

    ../build.sh concat-app && ../build/concat-app.sh [Film.concat]

Exporting needs the `ffmpeg` program.

## Ported

- Start screen, bin, preview, inspector and timeline, in the original's dark theme.
- Clips dragged from the bin, between lanes, trimmed, split, duplicated; snapping,
  the magnetic timeline, several timelines, lanes hidden, muted, locked and sized.
- Film strips and waves; volume and fades set on the clip.
- Titles, ten shapes, adjustment layers; position, scale, rotation and opacity by
  handles in the preview or by number; speed; detached audio.
- Keyframes on place, size, turn, opacity, volume, every number of a mask and every
  setting of an effect: diamonds in the inspector and on the ruler, and a pane with
  the dopesheet and the curves. Eases are CSS's cubic timings, as in the original.
- Masks on video and stills: six shapes, stacked by adding, subtracting and
  intersecting, with feather and expansion, held by grips in the preview.
- Seven effects, checked against the original's own reference values, and the dissolve.
- Undo and redo, and the original's `.concat` project format. Opening a project
  that uses something this port lacks says so, because saving would lose it.
- Export to MP4 in H.264, HEVC or AV1.

## Not ported

Stretching a picture one way (and so its Width and Height keys), blend modes, crop,
speed curves, masks an effect is held to, mask tracking, chroma key; the other effects and
transitions, LUTs and custom effects; captions, speech, voices, transcripts and every
AI feature; voiceover recording; stickers, templates and nested timelines; the audio
page, pitch and loudness; HDR; the GPU renderer; movable panels, themes, languages
and accounts.

Pictures are composed on the CPU and decoded on the window's thread: 1080p previews
well at half size, and 4K sources or many layers will drop frames. Importing reads a
file's whole sound into memory, so a long film takes a moment.

## Layout

`core/` the document, its edits and its file. `engine/` decodes, composes, mixes and
exports. `ui/` the panes, with `editor.ae` the state behind them and `host.ae`
everything outside the window.
