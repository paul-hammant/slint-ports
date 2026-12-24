# Gaps met in Aether and aether-ui

## Fixed in the vendored copies

Each is a commit of its own; [vendor/README.md](vendor/README.md) describes them.

## Not fixed, and worked round

- **Aether**: an array literal sliced where it is passed, `total([1, 2][..])`, emits C that
  does not compile. Naming the array first does.
- **A push into a borrowed struct's slice is lost, silently.** This prints 0:

      struct Lane { xs: int[] }
      add(l: Lane) { l.xs.push(1) }
      main() { int[] e = []  l = Lane { xs: e }  add(l)  n = l.xs.len  print("${n}\n") }

  Pushing to a slice parameter is refused with E0901; the same through a struct's
  field is not. Functions here take a pointer or return the new value.
- **`for (long i = 0; …)` does not parse** (E0100). A counter past an int is
  declared before a `while`.
- **aether-ui's driver cuts an accessible description at 512 bytes**, so a canvas
  cannot describe itself through one. The canvases use `/canvas/{id}/nodes`.
- **An SVG path is read by regular expressions each time it is drawn.** `scene-kit`
  keeps what it has read.
