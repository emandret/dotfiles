#!/bin/bash
set -eu

# Restore each tmux pane's own Claude session. "claude --continue" resumes the
# latest session in the directory, so panes that share one would all get the same.
#
# Usage: tmux-claude-session.sh record        (Claude SessionStart hook)
#        tmux-claude-session.sh save <file>   (tmux-resurrect post-save-layout hook)

usage='usage: tmux-claude-session.sh record|save <file>'

# Whether the Claude that runs this hook was started from the pane's shell. A
# nested one (e.g. "claude -p" run by Claude) inherits TMUX_PANE, but must not
# replace the pane's session.
started_from_pane () {
  local pane_pid pid="${PPID}" ppid comm
  pane_pid="$(tmux display -p -t "${TMUX_PANE}" '#{pane_pid}')"
  while [[ "${pid}" -gt 1 ]]; do
    read -r ppid comm < <(ps -o ppid=,comm= -p "${pid}") || return 1
    if [[ "${comm##*/}" == claude* ]]; then
      [[ "${ppid}" == "${pane_pid}" ]]
      return
    fi
    pid="${ppid}"
  done
  return 1
}

# Keep the transcript path in the @claude_transcript pane option
record () {
  local transcript
  [[ -n "${TMUX_PANE:-}" ]] || return 0
  transcript="$(jq -r '.transcript_path // empty')"
  if [[ -n "${transcript}" ]] && started_from_pane; then
    tmux set -p -t "${TMUX_PANE}" @claude_transcript "${transcript}"
  fi
}

# Print "session<TAB>window<TAB>pane<TAB>id" for each pane with a session to resume
list_sessions () {
  local session window pane transcript
  tmux list-panes -a -f '#{@claude_transcript}' \
    -F $'#{session_name}\t#{window_index}\t#{pane_index}\t#{@claude_transcript}' |
    while IFS=$'\t' read -r session window pane transcript; do
      # The transcript only appears with the first message. Until then there is
      # nothing to resume.
      if [[ -s "${transcript}" ]]; then
        printf '%s\t%s\t%s\t%s\n' "${session}" "${window}" "${pane}" "$(basename "${transcript}" .jsonl)"
      fi
    done
}

# Point the saved command of each Claude pane at the pane's own session
save () {
  local file="$1" tmp
  tmp="$(mktemp "${TMPDIR:-/tmp}/tmux-claude-session.XXXXXX")"
  # Expanded now, since the variable is gone by the time the trap runs
  # shellcheck disable=SC2064
  trap "rm -f '${tmp}'" EXIT
  list_sessions |
    awk 'BEGIN {FS = OFS = "\t"}
      FILENAME == "-" {id[$1, $2, $3] = $4; next}
      $1 == "pane" && $11 ~ /^:([^ ]*\/)?claude( |$)/ && ($2, $3, $6) in id {
        $11 = ":claude --resume " id[$2, $3, $6]
      }
      {print}' - "${file}" >"${tmp}"
  cat "${tmp}" >"${file}"
}

case "${1:?${usage}}" in
  record) record ;;
  save) save "${2:?${usage}}" ;;
  *)
    echo "${usage}" >&2
    exit 1
    ;;
esac
