#!/usr/bin/env bash
# That these pages are right: every link leads somewhere, the numbers in the README's table
# are what there is, and an excerpt after "<!-- from FILE -->" is that file's own lines.
# --offline leaves out what is on the network.
set -uo pipefail
cd "$(dirname "$0")"
offline=0; [ "${1:-}" = --offline ] && offline=1
bad=0; say() { echo "docs: $*"; bad=1; }
seen="$(mktemp -d)"; trap 'rm -rf "$seen"' EXIT

# A file's text as an excerpt is compared: without what each line is set in by.
flat() { sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//'; }
# One of an original's, by the address of its page, kept for the next time it is wanted.
fetched() {
    local at="$seen/$(echo "$1" | cksum | cut -d' ' -f1)"
    [ -s "$at" ] || curl -sfL --retry 3 --max-time 30 "$(echo "$1" | sed -E 's#github.com/([^/]+/[^/]+)/blob/#raw.githubusercontent.com/\1/#')" >"$at"
    echo "$at"
}

pages=$(git ls-files --cached --others --exclude-standard '*.md' | grep -v '^vendor/.*/')
for page in $pages; do
    dir="$(dirname "$page")"
    for link in $(grep -oE '\]\([^) ]+\)' "$page" | sed -E 's/^\]\(//; s/\)$//' | sort -u); do
        case "$link" in
            http*) echo "$link" >>"$seen/links";;
            '#'*) ;;
            *) [ -e "$dir/${link%%#*}" ] || say "$page: no $link";;
        esac
    done
    while IFS= read -r from; do
        case "$from" in http*) [ $offline = 1 ] && continue; file="$(fetched "$from")";; *) file="$from";; esac
        block="$(awk -v mark="<!-- from $from -->" '$0==mark{on=1;next} on==1&&/^```/{on=2;next} on==2&&/^```/{exit} on==2' "$page" | flat)"
        whole="$(flat <"$file")"
        [ -n "$block" ] && [[ "$whole" == *"$block"* ]] || say "$page: its excerpt is not in $from"
    done < <(sed -nE 's/^<!-- from (.*) -->$/\1/p' "$page")
done

for app in daw-app concaet-app; do
    row="$(grep "^| \[\`$app/\`\]" README.md | head -1)"
    pictures=$(grep -c '^!\[' "$app/README.md"); tests=$(cat "$app"/tests/*.ae | grep -c 'spec\.it(')
    [ "$(echo "$row" | cut -d'|' -f3 | tr -d ' ')" = "$pictures" ] || say "README.md: $app has $pictures screenshots"
    [ "$(echo "$row" | cut -d'|' -f5 | tr -d ' ')" = "$tests" ] || say "README.md: $app has $tests tests"
    for png in "$app"/screenshots/*.png; do grep -qF "screenshots/$(basename "$png")" "$app/README.md" || say "$png is in no page"; done
done

# On GitHub, by git and not by its pages: that the commit is there, and has the file, or
# with /tree/ the folder, that is linked. Anything else by whether it answers.
on_github() {
    local repo kind commit path at
    IFS=/ read -r _ _ _ owner name kind commit path <<<"$1"
    repo="https://github.com/$owner/$name"
    if [ -z "$kind" ]; then git ls-remote "$repo" HEAD 2>/dev/null | grep -q HEAD; return; fi
    at="$seen/$owner-$name"
    if [ ! -d "$at" ]; then
        git init -q --bare "$at" && git -C "$at" fetch -q --depth 1 --filter=tree:0 "$repo" "$commit" 2>/dev/null
        git -C "$at" remote add origin "$repo"; git -C "$at" config remote.origin.promisor true; git -C "$at" config remote.origin.partialclonefilter blob:none
    fi
    [ "$(git -C "$at" ls-tree -d "$commit" "${path%/}" 2>/dev/null | awk '{print $2}')" = tree ] && [ "$kind" = tree ] && return 0
    [ -z "$path" ] && [ "$kind" = tree ] && git -C "$at" cat-file -e "$commit" 2>/dev/null && return 0
    [ "$kind" = blob ] && [ "$(git -C "$at" ls-tree "$commit" "$path" 2>/dev/null | awk '{print $2}')" = blob ]
}
if [ $offline = 0 ]; then
    while IFS= read -r link; do
        case "$link" in
            https://github.com/*) on_github "$link" || say "no $link";;
            *) curl -sfL -o /dev/null --retry 3 --max-time 30 "$link" || say "no $link";;
        esac
    done < <(sort -u "$seen/links")
fi
[ $bad = 0 ] && echo "ok   docs"
exit $bad
