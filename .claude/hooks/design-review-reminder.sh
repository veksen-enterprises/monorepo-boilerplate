#!/bin/bash
# Advisory PostToolUse hook: the first time a session edits a UI-layer file,
# point at the design rules. Non-blocking. Fires once per session: the gate
# itself is /finish step 7, so a copy on every edit only adds context.

input=$(cat)
file=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')
[ -z "$file" ] && exit 0

# UI layer = component/route .tsx under the app or shared lib, or any stylesheet.
# Tests describe code rather than ship UI, so they're out of scope.
case "$file" in
  *.test.tsx | *.test.ts) exit 0 ;;
  *packages/ui/src/*.tsx | *apps/*/src/*.tsx | *.css) ;;
  *) exit 0 ;;
esac

session=$(printf '%s' "$input" | jq -r '.session_id // empty')
marker="${TMPDIR:-/tmp}/claude-design-reminder-${session:-none}"
[ -n "$session" ] && [ -e "$marker" ] && exit 0
[ -n "$session" ] && : >"$marker"

read -r -d '' msg <<'EOF'
This session is editing the UI layer. The design skill applies
(.claude/skills/design/design.md and design-anti-slop.md), and /finish runs
/design-review on UI diffs before the work counts as done.
EOF

jq -n --arg ctx "$msg" '{
  hookSpecificOutput: {
    hookEventName: "PostToolUse",
    additionalContext: $ctx
  }
}'
exit 0
