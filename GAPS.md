# Gaps met in Aether and aether-ui

One in Aether 0.1062.0, none in aether-ui at `0a8574c`. Both are [vendored](vendor/README.md) as
they are upstream.

**A struct that is imported by another name is not known in the C that is made**, where a function is:

```aether
// m/module.ae: exports ( Job )  struct Job { n: int }
import m (Job as Work)
main() { k = Work { n: 7 }  println("${k.n}") }
```

`error: unknown type name 'Work'`, from the C compiler, and not `7`. `m.Job` goes round it, as in
`concaet-app/tests/test_ui.ae`.
