#!/usr/bin/env bash

set -eux

if ! command -v npm >/dev/null; then
  echo 'Error: npm is required to install Claude Code' >&2
  exit 1
fi

npm install -g @anthropic-ai/claude-code

declare -A mcp_servers=(
  [notion]='https://mcp.notion.com/mcp'
  [linear]='https://mcp.linear.app/mcp'
)

for name in "${!mcp_servers[@]}"; do
  claude mcp remove --scope user "${name}" >/dev/null 2>&1 || true
  claude mcp add --transport http --scope user "${name}" "${mcp_servers[${name}]}"
done

# Slack does not support dynamic client registration, so use the client ID
# from Slack's official Claude Code plugin (slackapi/slack-skills-plugin).
claude mcp remove --scope user slack >/dev/null 2>&1 || true
claude mcp add --transport http --scope user \
  --client-id '1601185624273.8899143856786' --callback-port 3118 \
  slack 'https://mcp.slack.com/mcp'
