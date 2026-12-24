#!/bin/sh
# W1008: a push into a by-value struct parameter that nothing reads after is lost,
# and said to be; one that is returned, read, or through a pointer is not.
#   sh tests/syntax/test_lost_push_warns.sh path/to/aetherc
aetherc=${1:-build/aetherc}
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
cat > "$dir/t.ae" <<'AE'
struct Lane { xs: int[] }
struct Box { l: Lane }
lost(l: Lane) { l.xs.push(1) }
deep(b: Box) { if b.l.xs.len < 5 { b.l.xs.push(1) } }
back(l: Lane) -> Lane { l.xs.push(1)  return l }
round_(l: Lane) -> int { n = 0  for (i = 0; i < 3; i++) { n = n + l.xs.len  l.xs.push(i) }  return n }
pointed(l: *Lane) { l.xs.push(1) }
elem(ls: Lane[]) { ls[0].xs.push(4) }
main() { println("ok") }
AE
got=$("$aetherc" "$dir/t.ae" "$dir/t.c" 2>&1 | grep -A1 'W1008' | grep -o 't.ae:[0-9]*' | tr '\n' ' ')
[ "$got" = "t.ae:3 t.ae:4 " ] && echo "ok" && exit 0
echo "FAIL: warned at: $got"
exit 1
