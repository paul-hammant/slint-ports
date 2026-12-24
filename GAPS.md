# Gaps met in Aether and aether-ui

## Fixed in the vendored copies

Each is a commit of its own; [vendor/README.md](vendor/README.md) describes them.
In Aether, met in writing the apps and first worked round in them:

- a view of an array literal, `total([1, 2][..])`, did not compile;
- `for (long i = 0; …)` did not parse;
- a push into the slice of a by-value struct parameter was lost without a word: it is
  warned of (W1008) when the function does not use the struct after. One that goes on to
  return it is as it was;
- a struct a function returns, given straight to a parameter of a sum it is a variant of,
  was freed twice.

## Not fixed, and worked round

- **aether-ui's driver cuts an accessible description at 512 bytes**, so a canvas
  cannot describe itself through one. The canvases use `/canvas/{id}/nodes`.
- **An SVG path is read by regular expressions each time it is drawn.** `scene-kit`
  keeps what it has read.
