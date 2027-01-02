# ae2d

2D vector pictures for Aether, held as data and drawn two ways: on the CPU
to pixels, or composited by a GPU, to the same picture within 2 of 255 a
channel. <https://aether-lang-dev.github.io/ae2d/> shows it.

It is a package of its own so that a UI toolkit and a 3D engine can both use
it and neither has to depend on the other. aether-ui's AeVG can draw
with it in place of the operating system's 2D library
(`AETHER_UI_VG=own`); an engine draws the same scenes over its own frame.
Plain functions over buffers the caller owns, and nothing imported but
Aether's standard library. `ae2d.gl` alone calls out, to the OpenGL the host
has current.

It began as `vgcore/` inside aether-ui and was moved here, with its history,
on 2026-12-26.

## Using it

    ae add github.com/aether-lang-dev/ae2d

or a checkout patched in (a git submodule under `deps/`, with `[patch]` in
`aether.toml`), then:

```aether
import ae2d.scene
import ae2d.picture (picture, at, turned, disc, rect, rgb)

s = scene.scene_new(800, 600, 1.0)
picture(s) {
    red = rgb(214, 58, 44)
    at(160, 160) {
        for (i = 0; i < 12; i++) { turned(i * 30) { rect(-2, -150, 4, 20, 2, red) } }
        disc(11, red)
    }
}
scene.scene_settle(s)
// ae2d.draw fills a premultiplied RGBA8 buffer of yours from it, whole or
// only where the scene says it changed; ae2d.gpu gives a GPU its instances.
```

The blocks run once, as code: a loop is `for`, a choice is `if`. What they
leave is the scene's records, the same ones the calls of `ae2d.scene` make,
and either can be used on one scene. `ae2d/picture.ae` has all the words;
`move` and `turn` change a place afterwards. `ae2d.picture` needs
Aether 0.1038.0.

A group can have a name, and be found by it when the picture is long built:

```aether
picture(s) {
    named("Bridge") {
        named("Cables") { rect(0, 0, 200, 2, 1, grey) }
        named("Road") { rect(0, 60, 200, 8, 0, grey) }
    }
}
cables = find(s, "Cables")            // null when there is none
move(cables, 0, 12)                   // 12 down; what is in it goes along
show(find(s, "Bridge"), false)        // all of it gone, and back with true
```

A scene made with plain calls names a transform with `scene_name`, and a
picture baked into source keeps its names. A group's shapes have its id
(`scene_item_id`) where they are given none of their own, so any consumer can
tell one group from another. Names are kept beside the records and are no
part of the format.

`ae2d/scene.ae`'s header is the description of the format and is meant to be
read in place of a design document. `ae2d/gpu.ae`'s is the same for the GPU
consumer and the nine operations it asks of a device.

## What holds it to account

`./ci.sh`: ae2d names no toolkit and no engine; every `tests/test_*.ae` runs
linked with nothing but libaether; `ae2d.gl` is run on this machine's OpenGL
with no window and held to the device in memory and to the CPU's pictures.
aether-ui's own suite holds the CPU consumer to its rasteriser byte for byte
on its reference scenes.

## The gallery: test results to look at

    sh tests/gallery/run.sh          # writes build/gallery/tiger.html and svg2009.html

The latest published run is at <https://aether-lang-dev.github.io/ae2d/>, behind
a front page (`web/`) that says what ae2d is for. The gallery is a test result and is never committed: the `Gallery` workflow draws it
and deploys it to GitHub Pages when someone runs it (`gh workflow run gallery`).

One self-contained HTML page of about fifty pictures, every one drawn by ae2d
as the page is made, from the tiger's baked records: sizes from 16 pixels to
800, turns, mirrors and shears, a tree of transforms, a zoom to 1024 times,
clips, a layer, colours changed and redrawn by damage, nine tigers restyled
pop-art fashion by rewriting colour records, a film of one running scene
restyled and moved frame after frame, a map of which item is
under each pixel, and the CPU rasteriser beside the GPU consumer. Each picture
lists what was checked about it and how long it took. The program exits 1 if
a check fails, and `ci.sh` runs it.

A second page, `svg2009.html`, does the same for a picture of groups in
groups: the SVG Open 2009 banner, in `tests/nested/svg2009.ae`, written as its
SVG is, `g() { id("Bridge") g() { id("Cables") ... } }`. Groups are shown,
found and moved by name, and the SVG's own animations are played. The words it
is written in, `tests/nested/tree.ae`, are test code too: they make ordinary
ae2d records.

A third, `rules.html` (`tests/gallery/rules.ae`), has pictures that are rules: a
sunflower from one angle, a tree from a function that calls itself, a flock
from a formula, each printed beside what it drew. It uses the package as it is.

> **The 3D pictures are test code. They are not in the package.**
> ae2d is two-dimensional: a transform is six numbers, and there is no
> camera, no depth and no perspective anywhere under `ae2d/`. The gallery's
> last section (a page turned in space, a floor of pages, a box, a cylinder,
> a flag, the picture pulled apart into its layers) is made by
> `tests/gallery/space.ae`, which takes each point of the records through a
> camera and hands ae2d an ordinary flat scene to draw. It showed what
> an engine could do with these records, and nothing in the package depends
> on it. Ae3D now does it for real: `ae3d.pageshapes` and `ae3d.scene2d`, in
> its [docs/scene2d.md](https://github.com/aether-lang-dev/ae3d/blob/main/docs/scene2d.md).

## AeVG: drawing written as SVG is written

**The shapes of SVG, with loops and ifs, compiled.**

It reads like a declaration, as SVG does, but it is Aether code: a `for` draws
the 24 ticks of a dial, and an `if` decides their colour.

`vg/` is a layer over ae2d: shapes in groups, with their colours, gradients,
clips, filters, text, bindings, animation and clicks said in their blocks.

```aether
import vg
import vg (rect, circle, g, text, fill, stroke, transform, on_click)
import vg.offscreen (offscreen, frame, pixels, input_pointer)

off = offscreen(320, 200)
frame(off) {
    rect(0, 0, 320, 200) { fill("#101820") }
    g() {
        transform("translate(40 40)")
        circle(30, 30, 30) { fill("gold"); on_click() callback |x: float, y: float| { println("hit") } }
        text(80, 36, "Hello") { fill("#fff") }
    }
}
rgba = pixels(off)                    // and input_pointer(off, x, y, down) for the clicks
```

It draws to pixels (`pixels(off)`), or into an ae2d scene of the program's
(`into(off, scene)`), which any consumer of one then draws: the same bytes. It reads SVG
(`vg.icon_open`, `vg.svg.loader`) and writes one as AeVG source
(`vg.svg.transpiler`).

A scene is written as SVG, and an SVG is read as shapes of a scene, to be
changed and written again:

```aether
svg, left_out = vg.scene_svg(scene)     // its g()s nested, css_id as id
g() { css_id("plan");  error = vg.load_svg_into(svg) }
```

What a scene has no verb for (a `<use>`, a mask, a text with `<tspan>`s) is
kept as it was written, drawn so, and written so again. `css_style("…")` gives
a shape or a `g()` any property of SVG's that has no verb. What SVG has no word
for (`backdrop_blur`, a live region) is named in `left_out`.

A scene made again each frame from an app's own model keeps what did not
change with `kept`: its shapes are made the first time, and when the version
is another one.

```aether
kept("hills", season) callback |at| { hundreds_of_shapes(at) }
sun = kept("sun", "") callback |at| { circle(at, 0, 0, 40) { fill("gold") } }
transform(sun, "translate(${x} ${y})")
```

And a circle, rectangle, line or path that is as it was at the last flush, in a
`kept` or in any scene flushed again, is given to the backend as it was: its
style, colours and points are not worked out again until something they came
from changes.

It needs no window. What it would ask of a program that has one, such as the
width of the system's own text, is in `vg/host.ae`, with answers of its own
for a program that has none. aether-ui is the toolkit it came from and has the
rest: a scene live in a window (`vg.live`), drawn by the platform's canvas.

`ae2d/` does not know of `vg/`, and `ci.sh` keeps it so: a program that wants
records and a rasteriser takes those alone.

## A picture from somewhere else

ae2d's own modules have no SVG reader and want none (`vg` has one). A picture
read by it can be baked into Aether source that imports only `ae2d.scene`
(`ae2d.scenecode`), and that source is built into the program:

    svg_bake badge.svg badge badge.ae 512        # aether-ui's apps/svg_bake

```aether
import badge
under = scene.scene_xf(s, 0, 0.5, 0.0, 0.0, 0.5, 100.0, 40.0)
badge.badge(s, under)                 // half the size, at (100, 40)
```

`tests/gpl/tiger.ae` is the [Ghostscript tiger](https://commons.wikimedia.org/wiki/File:Ghostscript_Tiger.svg)
made that way, 305 records,
drawn by `tests/test_tiger.ae`. It is GPL test data, apart from the package:
see `tests/gpl/NOTICE.md`.

## What is not settled

The record format is a proposal that has been built and measured, not a
promise: see "NOT HERE YET" in `ae2d/scene.ae`. Until it is declared stable,
pin a commit.

## The modules

| module | what it does | used by |
|---|---|---|
| `ae2d.cover` | Each pixel's exact covered area under the nonzero or the even-odd rule, from an outline's lines. A port of font-zy's rasteriser (MIT, `THIRD_PARTY_LICENSES.md`). | `vg.backend.pixels`: every fill, every glyph mask |
| `ae2d.flatten` | How many chords a quadratic or a cubic needs to stay within a tolerance at the size it is drawn. | `vg.grammar.flatpath` (both backends), glyph curves in `vg.backend.pixels` |
| `ae2d.masks` | Coverage masks kept under a number the caller makes up, in two generations within a budget. | `vg.backend.pixels`: glyphs by face, size and quarter pixel |
| `ae2d.outline` | The lines of a shape: polygons, discs, a polyline's fill and its stroke (a quad a segment, a wedge a joint, butt, round and square caps, miter, round and bevel joints), all wound one way. | `vg.backend.pixels`: every shape's edges |
| `ae2d.paint` | One colour, or a gradient along a line or out from a point (an ellipse, turned, with a focal point; pad, reflect, repeat), laid a row of coverage at a time onto a buffer or into a clip. | `vg.backend.pixels`: every fill |
| `ae2d.surface` | Premultiplied RGBA8 buffers of the caller's: source-over, a layer over what is under it, the straight copy, a picture pixel for pixel or scaled (nearest, or the four texels about). | `vg.backend.pixels`: its frame, groups, images |
| `ae2d.damage` | Which rectangle of a picture a new frame changes: each drawing step's number (a hash of all it depends on) and box, held against the frame before. | `vg.backend.pixels`: `pixels_damage_begin` |
| `ae2d.blur` | A Gaussian blur of an RGBA8 buffer, two passes, which costs the same however wide it is from a sigma of 2 on. | shadows and filters (`vg/raster/render_as_raster.ae`) |
| `ae2d.pixmap` | The blurred picture behind a shape, and a picture with another's alpha. | both backends: `backdrop_blur`, `image_mask` |
| `ae2d.scene` | A picture as records: what to draw, held as flat arrays that any number of consumers read. See below. | `vg.backend.records`; the consumers here |
| `ae2d.picture` | A scene written as nested blocks: `picture`, `at`, `turned`, `named`, `disc`, `rect`, `rgb`. Each is a call or two of `ae2d.scene`. | new here |
| `ae2d.draw` | A scene's records as pixels on the CPU, whole or only where the scene says it changed. | `vg.backend.records` |
| `ae2d.batch` | A scene's items in the sequence and the runs a GPU draws them in, and rectangles and discs as instance records. | nothing: for a device with a pipeline a kind, which `ae2d.gpu`'s is not |
| `ae2d.gpu` | A scene's records as what a GPU draws: instances, one quad each, tiles in two atlases, and nine operations asked of a device. Owns no GPU. See below. | `examples/gpuscene_demo` |
| `ae2d.gpusoft` | That device in plain memory: for a machine with no GPU, and the statement of what a shader must work out. | tests |
| `ae2d.gl` | That device on OpenGL 3.3 core or ES 3.0, in a context the host has current. `gl_win32.c` is the functions Windows' own OpenGL lacks. | `examples/gpuscene_demo`, in a `gpuview` |
| `ae2d.scenedump` | A scene as text, a line an item. | tests |

## The scene: one format, several consumers

A proposal, built to be run and measured, not yet what vg draws with:
`vg.backend.pixels` is untouched and is still the rasteriser.
`vg.backend.records` is the same scenes by way of records, there to be held
against it. Whether records become the way is Paul's and Nic's to decide.

**What it is.** Items of 64 bytes in the order they are painted, each with
its kind, the caller's id, and indexes into four side tables: transforms
(each with a parent), paints, clips (each inside a parent clip) and
resources (pictures and font faces, the only pointers). Geometry is numbers
in one pool, in the item's own units. Each item's box in device pixels and
its *order* are worked out by the scene. `ae2d/scene.ae`'s header is the
whole description; it is meant to be read in place of a design document.

**What was chosen, and what it costs.**

| wanted | how | the cost |
|---|---|---|
| fast | Flat arrays read in sequence; a change is a number written, and `scene_settle` finds what it touched in one pass. | A settle after any change reads every item (10,000: 0.14 ms on the Mac). |
| correct | The CPU consumer is held to `vg.backend.pixels` byte for byte on every reference scene and over generated ones, and drawing by damage or by order to drawing whole. | Geometry is 64-bit, as the rasteriser's is, so that it can be: twice the bytes of 32-bit. |
| queryable | `scene_at` (the item under a point, by its shape), `scene_in` (a rectangle), `scene_find`, `scene_id_box`; `scene_named` (a group by its name), `scene_xf_name` (the group an item is in). | No index but the order grid: a lookup reads every box (10,000 items: 3 µs). |
| low RAM | 64 bytes an item; a plain colour is 56 bytes, shared by `scene_color`; a path filled and stroked is stored once. | A rebuilt scene keeps two frames of items (not of geometry) to match them. |
| changeable | Transforms are slots with parents: a group moves by one write. Paints, a layer's opacity, a rectangle's sides, hide and remove likewise; `scene_xf_hide` hides a group. | An item cannot yet be put between two others of a kept scene; a rebuilt one can have anything. |
| CPU and GPU | Items that share an order touch no pixel in common, so they can go to threads or into one draw call. Indexes, not pointers; fixed strides; `batch` gives runs and instances. | Curves are flattened by whoever makes the scene, for the size it is drawn at. |
| several consumers | A consumer needs the accessors and nothing else. Three are here. | Each says what it could not do (`draw_skipped`); the format does not promise every consumer does everything. |
| room to grow | Kinds from `HOST` up are the caller's, stepped over by consumers that do not know them; a path says its `form`. | None yet taken up. |

**What it measures** (`benchmarks/scene_bench.sh`, fastest of many runs; the
page scene at 1600 x 1200; "kept" is 10,000 rounded rectangles in 100 groups):

| | Mac mini (arm64) | Linux N100 |
|---|---|---|
| page, whole: `pixels` | 12.3 ms | 40.8 ms |
| page, whole: by records | 11.5 ms | 37.5 ms |
| page, nothing changed: `pixels` / records | 0.11 / 0.15 ms | 0.36 / 0.54 ms |
| page, one card changed: `pixels` / records | 1.37 / 1.13 ms | 6.1 / 4.5 ms |
| kept: 10,000 items made | 0.10 ms | 0.31 ms |
| kept: settled (boxes and orders) | 0.14 ms | 0.56 ms |
| kept: drawn whole | 4.1 ms | 17.1 ms |
| kept: one group of 100 moved, and drawn | 0.13 ms | 0.51 ms |
| kept: one colour changed, and drawn | 0.024 ms | 0.080 ms |
| kept: a point looked up | 3 µs | 8 µs |
| kept: sorted into a GPU's runs, then packed | 0.13 + 0.03 ms | 0.33 + 0.13 ms |
| kept: bytes an item (item, geometry, its own colour) | 217 | 217 |

Read with care: by records the whole page is faster only because a layer
is cleared and laid down over its own box, where `pixels` does the whole
buffer; `pixels` could do the same. With nothing changed records are
slower: the ops are still turned into records to find that out. The
Windows VM passes every check; its times that day were too unsteady to
print (fastest and median a factor of 1.5 apart).

**Not here.** More than one thread. Curves as curves. Putting an item
between two others of a kept scene. A spatial index. `vg/live.ae` does not
use any of this.

## The GPU consumer

`ae2d.gpu` reads the same records and draws them on a GPU, by way of a
*device* it is given. It is in three files so that the next device is a
small one:

| file | what is in it | lines |
|---|---|---|
| `gpu.ae` | Everything that is not an API: which items become which instances, the tiles and their atlases, layers, clips, damage, what is kept between frames. | 900 |
| `gpusoft.ae` | The device as loops over bytes. Its `_pixel` is the fragment shader, in Aether. | 350 |
| `gl.ae` | The device on OpenGL: nine operations, one program. | 640 |

**A device is nine operations** (`DEV_BEGIN`, `END`, `TARGET`, `SCISSOR`,
`CLEAR`, `COVER`, `COLOUR`, `DRAW`, `READ`), given as one closure. A Vulkan
or a Metal one is those nine and the shader again; nothing in `gpu.ae`
changes.

**An instance is declared once**, in `gpu_layout`:

```
field("box", 4)       // the device pixels the quad covers: x0 y0 x1 y1
field("shape", 4)     // RECT: x0 y0 x1 y1 in its own units. DISC, RING: cx cy r and a ring's half width
field("how", 4)       // a RECT's corner radii rx ry; the mode; opacity
field("back", 4)      // from a device pixel back to the shape's units: the matrix a b c d
field("back2", 4)     //   and its e f; device pixels to a unit; 1 when clipped
field("colour", 4)    // premultiplied r g b a, 0..1
field("from", 4)      // added to a pixel to get its texel: of its tile (x y), of its clip (x y)
```

`gl.ae` makes its vertex attributes and its shader's inputs by reading that,
and describes its program the same way (`inputs()`, `sampler("cover")`,
`sampler("colour")`, `sampler("layer")`, `over()`), so the two files cannot
disagree about what an instance is.

**Where a pixel's coverage comes from** is the instance's mode:

| mode | what | cost of a change |
|---|---|---|
| `RECT`, `DISC`, `RING` | Worked out in the shader: straight sides exactly, a curve from the distance to it, sixteen samples near a curved edge. | 112 bytes, whatever changed: place, turn, size, colour. |
| `COVER` | A tile of coverage times the instance's colour: paths, strokes, runs of glyphs. | Nothing for a move by whole pixels or a new colour; the tile again for a new shape. |
| `COLOUR` | A tile of colour: gradients, pictures, a blurred backdrop. | The same. |
| `LAYER` | A layer's own picture at its opacity. | Its items. |

Tiles are drawn by `ae2d.draw` (`draw_tile`: one item, by itself), so what
comes from a tile is on the GPU what it is on the CPU. They are kept by what
they are a picture of. One program draws every mode, so a run of items is
one draw call whatever kinds are in it; a call ends only at a layer's start
or end and at a blurred backdrop.

**What it measures** (`benchmarks/gpu_bench.sh`, fastest of many runs, each
GPU time to `glFinish`; the page at 1600 x 1200 is 31 items; "kept" is
10,000 rounded rectangles in 100 groups):

| | Mac mini, Apple M6 | Linux N100, Intel UHD |
|---|---|---|
| page, whole: CPU | 11.1 ms | 47.1 ms |
| page, whole: GPU, every tile to make (a first frame) | 10.6 ms | 48.7 ms |
| page, whole: GPU, tiles kept (every frame after) | 0.49 ms | 3.6 ms |
| page, one card's colour changed: CPU / GPU | 0.97 / 0.20 ms | 4.6 / 0.32 ms |
| page, nothing changed: GPU | 0 (the device is not spoken to) | 0 |
| kept, whole: CPU / GPU | 4.1 / 0.71 ms | 17.1 / 12.6 ms |
| kept, one group of 100 moved: CPU / GPU | 0.13 / 0.35 ms | 0.51 / 0.97 ms |
| kept, one colour changed: CPU / GPU | 0.024 / 0.15 ms | 0.080 / 0.22 ms |

Read with care. A first frame is no faster than the CPU: it is the CPU
drawing the tiles, and 11 MB going up. What the GPU buys is every frame
after it. For a small change to a scene of rectangles the CPU is the faster
of the two: a GPU frame has a cost of its own (state, a framebuffer, the
wait for it to finish) of 0.15 to 0.3 ms before it draws anything. On the
N100 the 10,000 rounded rectangles are barely faster than the CPU: they
are 12 by 8 pixels with corners of 2, nearly all curved edge, each of whose
pixels is sixteen samples in the shader.

**How near the CPU's picture it is.** Tiles: within 2 in 255 on the device
in memory, over 60 scenes from seeds (every kind, transforms, layers, clips
in clips), the eight reference scenes and a blurred backdrop. Curves in the
shader: within 17, on curved edges only, because the CPU fills a polygon
(its chords up to 0.07 of a pixel inside the curve) and the shader uses the
curve; `gpu_set_curves(g, 0)` makes them tiles for a host that wants the
CPU's pixels. A frame drawn by damage is the frame drawn whole, to the byte.
On OpenGL: within 1 of the device in memory on Apple's, within 3 on Mesa
(Intel hardware and llvmpipe), whose blending rounds each step to a byte.

**Not here.** The blur of a backdrop on the device: it is read back, blurred
on the CPU and uploaded (`gpu_reads` counts them), which is right and a
stall. Gradients and pictures in the shader: they are tiles, so a gradient
the size of the window is a window of bytes when it changes, and a picture
that turns is not drawn (as on the CPU). Eviction a tile at a time: an
atlas that fills is emptied whole. A Vulkan, Metal or Direct3D device.
Windows with a driver: `gl.ae` compiles and links there with `gl_win32.c`,
and no machine here has an OpenGL 3.3 driver on Windows to run it on.
`gpuview` on Win32 and UIKit answers that it is not available, so the demo
there says so.

## What holds it to account

- `tests/test_cover.ae`: areas worked out by hand (half-pixel edges,
  either winding, holes, overlaps, outlines larger than the patch).
- `tests/test_flatten.ae`: the counts keep every chord within the
  tolerance, and a third as many would not.
- `tests/test_masks.ae`: kept, found, replaced, and let go within the
  budget.
- `tests/test_outline.ae`: the area inside a stroke with each cap and
  each joint, a closed one, repeated points, a ring, at a scale.
- `tests/test_paint.ae`: colours along a gradient at points worked out
  by hand (each spread, three stops, an ellipse, a turned one, a focal
  point), rows laid with and without a clip, a clip made of coverage.
- `tests/test_surface.ae`: the bytes of a blend, a layer, a stack, a
  blit and a scaled picture.
- `tests/test_damage.ae`: frames the same, changed in one step, a
  step fewer, a step more, steps with no box, the numbers themselves.
- `tests/test_names.ae`: groups with names, found, moved, hidden, and built
  again. `tests/scenecode`: a baked picture keeps them.
- `tests/test_blur.ae`: the kernel and the blur of small pictures.
- `tests/test_scene.ae`: boxes, orders and transforms inside
  transforms worked out by hand; the item under a point; 60 scenes from
  seeds drawn by order against drawn as given; 480 frames of kept scenes and
  240 of rebuilt ones drawn by their damage against drawn whole; an item
  more in the middle of a rebuilt scene is its own box of damage.
- `tests/test_gpu.ae`: `ae2d.gpu` on the device in memory against
  `ae2d.draw`: 60 scenes from seeds with curves as tiles and in the
  shader, 240 frames of kept scenes by damage against drawn whole and
  against the CPU, what is and is not drawn again when a shape moves by
  whole pixels, by part of one, turns or changes colour, an atlas emptied
  in the middle of a frame, a blurred backdrop in a layer through a clip.
  Seven deliberate faults (a tile's key without the fraction of a pixel or
  without its paint, a clip's texel off by one, a layer's opacity ignored,
  an atlas emptied before what waited was drawn, the shader's curve moved a
  tenth of a pixel, its clip not applied) each fail it or `gl_check`.
- `tests/test_leaks.ae`: drawers and GPU consumers made, given closures (once
  and again) and freed leave the heap as it was.
- `tests/gl/run.sh`: `ae2d.gl` on this machine's OpenGL with no
  window (CGL, or EGL without a display), against the device in memory and
  the CPU. `ci.sh` runs it and prints the driver it ran on, or SKIP and why.
- `vg/test/test_gpu_scenes.ae`: the eight reference scenes (real text,
  shadows, gradients, frosted glass) as records on the GPU consumer, at one
  and two pixels to a unit, and frames of the page by what they change.
- `tests/gpuscene_demo`: a vg picture in a `gpuview`, a pixel read back off
  the GPU before and after a change.
- `vg/test/test_svg_paint.ae`: an SVG's gradients under a turn and in a box
  that is not square, several stops at one place, what one has by href, `currentColor`,
  `mix-blend-mode`, and a path that goes on after a `Z`, by a browser's pixels.
- `vg/test/test_records.ae` and `test_pixels_property`: every reference
  scene, and scenes from seeds through a run of changes, by way of records
  against `vg.backend.pixels`, to the byte.
- Through vg: `vg/test/trace_pixels.sh` (the same bytes on arm64 and x86-64,
  clang and gcc, -O0 and -O2, with and without AVX2 and FMA, on macOS, Linux
  and Windows), `test_pixels_invariants` (drawn twice the same; moved by
  whole pixels it moves, to the byte; drawn at scale 2 by the backend it is
  the scene laid out at 2), `test_pixels_property` (a kept scene changed and
  drawn again is the scene made anew, over scenes from seeds), and
  `svg-score-pixels.py` against librsvg.
- `benchmarks/vg_bench.sh`, with the three lab machines' numbers and what
  they said to do in `benchmarks/vg_bench_results.md`.

## What is not here yet

The whole of filling a shape is here now: lines from `outline`, coverage
from `cover`, colour from `paint`, onto a `surface`. What `vg.backend.pixels`
still does itself is what is vg's: reading an op's options, a face's glyph
outlines, the stack of groups and clips, and which of these to call. Moving
the code changed no byte of the reference scenes (`vg/test/trace_pixels.sh`)
and no count of the work they cost (`budget_pixels.sh`).

Drawing less than the whole buffer is here in its parts: `damage` says which
rectangle, `cover` lets rows go unread, `paint` lays a part of a row, and
`surface` keeps a picture or a layer to a rectangle. Putting them together
(which ops to give twice, when to give up and draw everything) is
`vg.backend.pixels`'s and `vg/live.ae`'s.

Not here: anything that runs on more than one thread, though `cover`'s rows
are worked out apart from each other so that they could be.

## For a second user

A caller needs Aether's own library and these files, and should build with
the flags of `ae cflags`: `-ffp-contract=off` is among them, and without it a
compiler may fuse a multiply and an add and round differently from the next
machine. On the reference scenes that changed no byte when tried on arm64,
but nothing promises it for a scene not tried.
