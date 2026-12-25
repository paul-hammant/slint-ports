# Gaps met in Aether and aether-ui

Any that is met goes in this file, and comes out of it when it is fixed. There are two in
Aether at 0.1029.0 and two in aether-ui at `6ab7fbe`; what of them is already mended here is
with [the changes made to each](vendor/README.md):

## A loop's variable takes the type of another of that name

Two loops of one function over different things cannot share a name, and it is the C compiler
that says so, about lines that are not in the source:

```
struct R { file: string }
main() {
    R[] rs = []
    rs.push(R { file: "a" })
    for one in ["x", "y"] { println(one) }
    for one in rs { println(one.file) }
}
```

> error: request for member 'file' in something not a structure or union

Worse, a loop inside a closure takes the type of a variable outside it that it has nothing to
do with. That can build, and then stop when it runs: `for q in names` in a closure did, in a
function that has a `q` of another type.

Until it is fixed, give each its own name.

## A string field of another module's constants is compared by its address

A module that reads another's table of structs does not know what type a field of it has, and
`==` on a string then compares where the two are and not what is in them. Nothing is said:

```
// table.ae
exports ( Row, ROWS )
struct Row { id: string }
const ROWS[] = [ Row { id: "one" }, Row { id: "two" } ]

// uses.ae
import table
exports ( is_second )
is_second(s: string) -> bool { return table.ROWS[1].id == s }

// main.ae
import uses
import std.string
main() { println("${uses.is_second(string.substring("xtwox", 1, 4))}") }
```

> false

It is right when `main.ae` imports `table` before `uses`, and so a test of the same module can
pass where the program fails. In a function above `main` it is wrong even then. A list of plain
strings is not affected.

Until it is fixed, let the module that has the table do the looking up. `run-tests.sh` looks for
such a comparison in the C made of each app.

## A textarea cannot be lower than 80 on GTK

`set_height(area, 55)` leaves it 80 high, over what is under it: the scroll view around it is
made with a least height that nothing takes back. Mended here.

## `focus` of a textarea does nothing on GTK

It asks the scroll view around the text, which takes no focus, and the keys go on to whatever
had them. Mended here.
