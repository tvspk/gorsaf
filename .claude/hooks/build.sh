#!/bin/sh
# Claude Code hook (Stop): when the repository has changes, rebuild the generated files after every reply,
# so they are never forgotten (the workflow would fail otherwise). A failure goes back to Claude to fix.
input=$(cat)
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
[ -n "$(git status --porcelain 2>/dev/null)" ] || exit 0
if out=$( { python3 -I mnemo/make_en.py && python3 -I scripts/build_web.py ; } 2>&1 ); then exit 0; fi
# second failure in a row: do not loop, just show it
echo "$input" | grep -q '"stop_hook_active": *true' && { echo "$out" | tail -20 >&2; exit 0; }
{ echo "The build failed, fix it:"; echo "$out" | tail -20; } >&2
exit 2
