#!/bin/sh
# Apertrust, a free, non-destructive, cross-platform raw photo editor
# Copyright (C) 2026  Apertrust developers
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.

# Lists every repository path that the kit's skills, agents and commands name
# and that does not exist in a checkout of Apertrust. Exits 1 if there are any.
#
#   tools/check-paths.sh CHECKOUT
#
# A path is any word with a slash whose first element is a top-level name the
# checkout's git tree holds (docs/, crates/, tools/, AGENTS.md, Cargo.toml ...),
# in prose, code spans or code blocks alike. Placeholders (<name>, {a,b}, globs,
# "...") end a path: `crates/op/<id>/src` must at least have crates/op/. A path
# the checkout's .gitignore covers is skipped: it exists only on some machines
# or after an install (AGENTS.local.md, test-images/, .claude/skills/). Paths of
# other trees that share a first element are skipped where the kit names them:
# darktable's data/kernels/ and rawler's data/cameras/. Any other such path is
# reported; read the list.
set -eu

[ $# -eq 1 ] && [ -d "$1" ] || {
    echo "usage: $0 CHECKOUT" >&2
    exit 2
}
checkout=$(cd "$1" && pwd -P)
kit=$(cd "$(dirname "$0")/.." && pwd -P)

words=$(mktemp)
top=$(mktemp)
trap 'rm -f "$words" "$top"' EXIT

# The checkout's top-level names, as its git tree holds them.
git -C "$checkout" ls-tree --name-only HEAD >"$top" || {
    echo "not a git checkout: $checkout" >&2
    exit 2
}

# Every candidate word in the kit's Markdown files, one per line with its file.
find "$kit/skills" "$kit/agents" "$kit/commands" -name '*.md' | sort |
    while read -r file; do
        grep -oE '[A-Za-z0-9_.<>{}*…-]+(/[A-Za-z0-9_.<>{}*…,-]+)+|[A-Za-z0-9_.-]+\.(md|toml|lock|json|yaml|yml)' "$file" |
            while read -r word; do
                printf '%s\t%s\n' "${file#"$kit"/}" "$word"
            done
    done >"$words"
sort -u -o "$words" "$words"

missing=0
checked=0
report() {
    printf '%s: %s\n' "$1" "$2"
    missing=$((missing + 1))
}

while IFS="$(printf '\t')" read -r file word; do
    # The first path element must be a top-level name of the checkout.
    grep -Fxq -- "${word%%/*}" "$top" || continue
    # Other projects' paths that the kit names on purpose.
    case $word in
    data/kernels | data/kernels/* | data/cameras | data/cameras/*) continue ;;
    esac
    # Cut the path at its first placeholder, glob or ellipsis, and trim punctuation.
    path=$(printf '%s' "$word" | sed 's/[<{*].*$//; s/…$//; s/[,;:.)]*$//')
    path=${path%/}
    [ -n "$path" ] || continue
    # What the checkout ignores is not in every checkout.
    git -C "$checkout" check-ignore -q -- "$path" && continue
    checked=$((checked + 1))
    [ -e "$checkout/$path" ] || report "$file" "$word"
done <"$words"

echo "checked $checked paths against $checkout" >&2
if [ "$missing" -gt 0 ]; then
    echo "$missing missing" >&2
    exit 1
fi
