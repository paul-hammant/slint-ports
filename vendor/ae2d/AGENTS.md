# Notes to self (an agent working on ae2d)

- **What this is.** The 2D kernel that aether-ui (AeVG) and Ae3D can both
  depend on, so that neither depends on the other. Keep it that way: nothing
  here imports `ui`, `vg` or `ae3d`, and `./ci.sh` fails if it does.
- **Two layers.** `ae2d/` is the kernel; `vg/` is AeVG, the drawing language
  over it (moved here from aether-ui, 2026-12-30, so that Ae3D can use it).
  `vg` imports `ae2d`, never the other way about, and names no toolkit: what
  it needs of one is a `vg_host_*` function in `vg/host.ae`, with a weak "no
  answer" in `vg/host.c`. `vg.live`, `vg.backend.canvas` and `vg.chart` are
  aether-ui's, in its own `vg/` folder: the two folders are one package on the
  module path, so a name is in one of them only.
- **Nothing but Aether's standard library.** Plain functions, caller-owned
  buffers. `ae2d.gl` is the one module that calls out (OpenGL, in a context
  the host has current); `ae2d/gl_win32.c` is the functions Windows' own
  OpenGL lacks.
- **The CPU and the GPU draw the same picture, to the byte.** `ae2d.gpu` asks
  `ae2d.draw` for each path, stroke, glyph run and gradient as a tile and the
  GPU composites. A change that breaks that equality is a bug, whichever side
  looks better. `tests/test_gpu.ae` and `tests/gl` hold it.
- **A device is nine operations** (`ae2d/gpu.ae`). `ae2d.gpusoft` is the
  reference in plain memory; a new device (Vulkan, Metal) is held to it.
- **The record format is not frozen yet.** Changing it is Paul's and Nic's
  decision, and every consumer in aether-ui and Ae3D moves with it.
- **Third-party code:** `ae2d/cover.ae` is a port of font-zy's rasteriser
  (MIT, `THIRD_PARTY_LICENSES.md`). Nothing from GPUI or any other source
  whose licence forbids it.
- **Checks:** `./ci.sh` before a push; run it on Linux and Windows too when
  `gl.ae` or anything about bytes changes (lab lanes, `aelane`).
- **`tests/gpl/` is GPL test data** (the Ghostscript tiger, baked), kept
  apart from the MIT package on Paul's word (2026-12-26: "We can put select
  GPL pieces in the test base"). Never import it from `ae2d/`, never copy it
  into aether-ui or ae3d outside their own test trees, and keep its NOTICE.
- **The gallery** (`sh tests/gallery/run.sh`) is a test and a page to show
  people. Its 3D section is `tests/gallery/space.ae`: TEST CODE. Do not move
  a camera, depth or perspective into `ae2d/`; the package stays 2D.
