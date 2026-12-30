#!/bin/bash

set -eu

settings="${HOME}/.claude/settings.json"
hooks_dir="${HOME}/.claude/hooks"

for hook in approve-compound-bash.py git-approve.py kubectl-guard.py log-permission-request.py tmux-claude-session.sh tmux-claude-status.sh; do
  if [[ ! -x "${hooks_dir}/${hook}" ]]; then
    echo "Error: ${hooks_dir}/${hook} is missing or not executable" >&2
    exit 1
  fi
done

hooks="$(
  jq -n '
    {
      SessionStart: [
        { hooks: [ { type: "command", command: "~/.claude/hooks/tmux-claude-session.sh record" } ] }
      ],
      PreToolUse: [
        {
          matcher: "Bash",
          hooks: [
            { type: "command", command: "~/.claude/hooks/approve-compound-bash.py" },
            { type: "command", command: "~/.claude/hooks/git-approve.py" },
            { type: "command", command: "~/.claude/hooks/kubectl-guard.py" }
          ]
        }
      ],
      PermissionRequest: [
        { hooks: [ { type: "command", command: "~/.claude/hooks/log-permission-request.py" } ] }
      ],
      UserPromptSubmit: [
        { hooks: [ { type: "command", command: "~/.claude/hooks/tmux-claude-status.sh busy" } ] }
      ],
      PostToolUse: [
        { hooks: [ { type: "command", command: "~/.claude/hooks/tmux-claude-status.sh busy" } ] }
      ],
      Notification: [
        {
          matcher: "permission_prompt|elicitation_dialog",
          hooks: [ { type: "command", command: "~/.claude/hooks/tmux-claude-status.sh waiting" } ]
        }
      ],
      Stop: [
        { hooks: [ { type: "command", command: "~/.claude/hooks/tmux-claude-status.sh done" } ] }
      ],
      SessionEnd: [
        { hooks: [ { type: "command", command: "~/.claude/hooks/tmux-claude-status.sh clear" } ] }
      ]
    }
  '
)"

[[ -f "${settings}" ]] || printf '{}\n' >"${settings}"

tmp="$(mktemp "${settings}.XXXXXX")"
trap 'rm -f "${tmp}"' EXIT

# Keep the hooks that other tools registered, and replace only our own
jq --argjson hooks "${hooks}" '
  def ours: any(.hooks[]; (.command // "") | startswith("~/.claude/hooks/"));
  .hooks = (
    reduce ($hooks | to_entries[]) as $e (
      (.hooks // {} | map_values(map(select(ours | not))));
      .[$e.key] += $e.value
    ) | with_entries(select(.value != []))
  )
' "${settings}" >"${tmp}"
mv "${tmp}" "${settings}"
trap - EXIT

echo "Registered $(jq '[.hooks[][].hooks[]] | length' "${settings}") hooks"
