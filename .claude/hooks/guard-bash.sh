#!/bin/bash
# PreToolUse(Bash): block destructive commands and commits made directly on main/master.
cmd=$(jq -r '.tool_input.command // ""')

case "$cmd" in
  *"rm -rf /"*|*"rm -rf ~"*|*"rm -rf ."*|*"git reset --hard"*|*"git push --force"*|*"git push -f "*)
    echo "Blocked: destructive command (rm -rf on /, ~ or a path starting with '.', git reset --hard, or git push --force/-f, which includes --force-with-lease). For a force-push the work needs, give the user the exact command to run." >&2
    exit 2
    ;;
esac

# Block commits while HEAD is on main/master. Checks the actual branch, not the
# commit message, so messages that mention "main" are not falsely blocked.
if echo "$cmd" | grep -qE '(^|\s|&&|\|\||;)\s*git\s+commit'; then
  branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
  if [ "$branch" = "main" ] || [ "$branch" = "master" ]; then
    echo "Blocked: cannot commit directly to '$branch'. Create a feature branch first (git checkout -b <type>/<desc>)." >&2
    exit 2
  fi
fi

# Remind at the moment a subject is written: commits land as-is under rebase merges.
if echo "$cmd" | grep -qE '(^|\s|&&|\|\||;)\s*(git\s+commit|gh\s+pr\s+(create|edit))'; then
  subject="The subject says what changed and why. If behavior changes, the effect must be in it, with the technical change when it fits; a refactor's subject is the technical change."
  jq -n --arg ctx "$subject" '{hookSpecificOutput:{hookEventName:"PreToolUse",additionalContext:$ctx}}'
fi

exit 0
