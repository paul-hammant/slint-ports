# Gaps met in Aether and aether-ui

Three in Aether 0.1062.0, and one in ae2d at `76e75fe`, which aether-ui at `0a8574c` draws with. All
are [vendored](vendor/README.md) as they are upstream.

**A struct that is imported by another name is not known in the C that is made**, where a function is:

```aether
// m/module.ae: exports ( Job )  struct Job { n: int }
import m (Job as Work)
main() { k = Work { n: 7 }  println("${k.n}") }
```

`error: unknown type name 'Work'`, from the C compiler, and not `7`. `m.Job` goes round it, as in
`concaet-app/tests/test_ui.ae`.

**An empty list cut as it is given makes C that does not compile**, where one with anything in it does:

```aether
f(a: int[]) -> int { return a.len }
main() { println("${f([][..])}") }
```

`error: expected expression before '{' token`, and not `0`. A name for it goes round that.

**Less than how many there are in a list within a list is refused**, where the number by itself is not:

```aether
struct L { n: int }
struct T { ls: L[] }
struct P { ts: T[] }
main() { p = heap.new(P)  p.ts.push(T { })  p.ts[0].ls.push(L { n: 1 })  k = p.ts[0].ls.len - 1  println("${k}") }
```

`error[E0200]: Invalid operation for given types`, and not `0`. `n = p.ts[0].ls.len` first goes round it.

**`vg.font` sets letters one after another, as they come.** What runs from the right, as Hebrew, is
the wrong way about, and what joins, as Arabic and Hindi, does not. The window's own text is right, by
Pango; a title on a film is of outlines, and has nothing to ask.
