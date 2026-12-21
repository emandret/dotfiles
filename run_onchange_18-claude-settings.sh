#!/bin/bash

set -eu

settings="${HOME}/.claude/settings.json"

overrides="$(
  jq -n '
    {
      disableClaudeAiConnectors: true,
      enableArtifact: false
    }
  '
)"

mkdir -p "${settings%/*}"
[[ -f "${settings}" ]] || printf '{}\n' >"${settings}"

tmp="$(mktemp "${settings}.XXXXXX")"
trap 'rm -f "${tmp}"' EXIT

jq --argjson overrides "${overrides}" '. + $overrides' "${settings}" >"${tmp}"
mv "${tmp}" "${settings}"
trap - EXIT

echo "Applied $(jq 'length' <<<"${overrides}") settings"
