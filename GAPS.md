# Gaps met in Aether and aether-ui

Any that is met goes in this file, and comes out of it when it is fixed. There are two in Aether
0.1040.0, and none in aether-ui at `89cc3e3`. The one change made here is a warning that Aether
does not give: [vendored sources](vendor/README.md).

## A program's `var` is taken for a module's own local of that name

A name that a module's function gives a value to, for the first time and in a block, is its own.
When the program that imports the module has a module-level `var` of the same name, the two are
taken for one, and the module does not compile. It should not matter to a module what the program
calls its variables.

```aether
// m/module.ae
exports ( f )
f(n: int) -> int { if n > 0 { own = n * 2  return own } return 0 }

// main.ae
import m
struct K { v: int }
var own: K[] = []
main() { own.push(K { v: 1 })  println("${m.f(3)} ${own.len}") }
```

`ae run main.ae --lib .` says `Type mismatch in assignment to 'own': expected array, got int`, at
the module's line. Here the variable is called something else, in `concat-app/tests/test_picture.ae`.

## A parameter called `map` is not found by a closure

A closure that calls a function it was given under that name does not compile. Under any other
name it does.

```aether
twice(map: fn) -> float { again = |f: float| { float s = call(map, f)  return s }  float v = call(again, 2.0)  return v }
main() { println("${twice(|x: float| { return x * 2.0 })}") }
```

`ae run` gets as far as the C compiler, which says `'map' undeclared (first use in this function)`.
Here it is called `place`, in `concat-app/engine/stretch.ae`.
