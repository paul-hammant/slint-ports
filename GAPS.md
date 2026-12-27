# Gaps met in Aether and aether-ui

Any that is met goes in this file, and comes out of it when it is fixed. There is one in Aether
at 0.1035.0 and one in aether-ui at `eb17c47`, and both are mended here: [the changes made to
each](vendor/README.md).

## A struct a call returns, given where a sum is taken, is released twice

What it holds is freed when the statement ends, and again with the sum it was put in. Whatever
kept hold of it is left with memory that is something else's by then:

```
struct Add { parts: int[] }
struct Del { at: int }
type Edit = Add | Del
struct Box { all: int[][] }

add(n: int) -> Add { int[] ps = []  for (i = 0; i < 40; i++) { ps.push(n) }  return Add { parts: ps } }
apply(b: *Box, e: Edit) { match e { Add -> { b.all.push(e.parts) }  Del -> { println("none") } } }
main() {
    b = heap.new(Box)
    for (i = 0; i < 50; i++) { apply(b, add(i)) }
    for ps in b.all { println("${ps[0]}") }
}
```

It should print 0 to 49. It prints other numbers, or stops with `free(): double free detected`.

**It is easily missed.** With one call and nothing kept, the answer is right and the program ends
well: `println("${total(many())}")` prints what it should, and only `valgrind` tells of the
reads of what was freed. An optional or a tuple in place of the sum does the same, and so does a
call that gives a field of what is passed, `apply(b, Add { data: mk(i) })`.

It is right with the struct in a variable first: `a = add(i)`, then `apply(b, a)`. Mended here,
in two changes, each with a test.

## A textarea cannot be lower than 80 on GTK

`set_height(area, 55)` leaves it 80 high, over what is under it: the scroll view around it is
made with a least height that nothing takes back. Mended here.
