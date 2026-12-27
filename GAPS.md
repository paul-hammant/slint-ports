# Gaps met in Aether and aether-ui

Any that is met goes in this file, and comes out of it when it is fixed. There is one in Aether
at 0.1038.0, and one in aether-ui at `eb17c47`, which is mended here: [the changes made to
each](vendor/README.md).

## Of two literals given where a sum is taken, what a call put in one is released twice

Aether evaluates the first ahead of the second, in a temporary, and what a call gave a field of
it is then freed with the statement as well as with the sum:

```
struct Data { parts: int[] }
struct Add { data: Data }
struct Del { at: int }
type Edit = Add | Del
struct Box { all: Data[] }

mk(n: int) -> Data { int[] ps = []  for (i = 0; i < 40; i++) { ps.push(n) }  return Data { parts: ps } }
keep(b: *Box, e: Edit) { match e { Add -> { b.all.push(e.data) }  Del -> { println("none") } } }
both(b: *Box, e: Edit, f: Edit) { keep(b, e)  keep(b, f) }
main() {
    b = heap.new(Box)
    for (i = 0; i < 50; i = i + 2) { both(b, Add { data: mk(i) }, Add { data: mk(i + 1) }) }
    for d in b.all { println("${d.parts[0]}") }
}
```

It should print 0 to 49. It prints other numbers, or stops with `double free or corruption`.
An array of a sum, `[Add { data: mk(i) }, Del { at: i }]`, does the same.

**It is easily missed.** With nothing kept, the answer is right and the program ends well, and
only `valgrind` tells of the reads of what was freed. Neither app has such a line.

Until it is fixed, put the literal in a variable first.

## A textarea cannot be lower than 80 on GTK

`set_height(area, 55)` leaves it 80 high, over what is under it: the scroll view around it is
made with a least height that nothing takes back. Mended here.
