#!/usr/bin/env bash
# Gate git publish commands — requires user approval in Cursor.
# Policy: docs/agent/git-policy.md

set -euo pipefail

input=$(cat)

if command -v jq >/dev/null 2>&1; then
  command_str=$(echo "$input" | jq -r '.command // empty')
else
  command_str=$(echo "$input" | sed -n 's/.*"command"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)
fi

if echo "$command_str" | grep -qE 'gh pr create|git push|gh pr merge|git push --force'; then
  cat <<'EOF'
{
  "permission": "ask",
  "user_message": "This will publish code or open/update a PR. Review the command before approving.",
  "agent_message": "Publishing actions require explicit user approval per docs/agent/git-policy.md."
}
EOF
  exit 0
fi

echo '{"permission": "allow"}'
exit 0
