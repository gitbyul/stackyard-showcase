#!/bin/sh
# Rejects invisible and bidirectional control characters in the files given as arguments (pre-commit hook).
# AI tools read files such as AGENTS.md, CLAUDE.md and .claude/** as instructions; these characters can hide
# text from a human reviewer while the model still reads it. Keep this file identical to the shared original.
#
# Usage: sh scripts/check-invisible-chars.sh FILE...
#   lefthook: run: sh scripts/check-invisible-chars.sh {staged_files}
#
# Characters rejected (UTF-8):
#   U+200B-U+200F  zero-width space/joiners, left-to-right and right-to-left marks
#   U+202A-U+202E  bidirectional embeddings and overrides
#   U+2060         word joiner
#   U+2066-U+2069  bidirectional isolates
#   U+FEFF         zero-width no-break space (byte order mark)
#   U+E0000-U+E007F tag characters
#
# POSIX sh only: runs with macOS /bin/sh (bash 3.2) and with dash. Matching is done on bytes (LC_ALL=C).

LC_ALL=C
export LC_ALL

p1=$(printf '\342\200[\213-\217\252-\256]')
p2=$(printf '\342\201[\240\246-\251]')
p3=$(printf '\357\273\277')
p4=$(printf '\363\240[\200\201][\200-\277]')

fail=0
for file in "$@"; do
  [ -f "$file" ] || continue
  lines=$(grep -n -e "$p1" -e "$p2" -e "$p3" -e "$p4" "$file" | cut -d: -f1 | tr '\n' ' ' | sed 's/ $//')
  if [ -n "$lines" ]; then
    echo "check-invisible-chars: $file: invisible or bidirectional control character on line(s) $lines" >&2
    fail=1
  fi
done

if [ "$fail" -ne 0 ]; then
  echo "check-invisible-chars: remove these characters; they can hide text from reviewers" >&2
fi
exit "$fail"
