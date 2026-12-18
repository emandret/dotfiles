#!/bin/bash
# Claude Code hook: show the session state in the tmux tab and ring the bell
# when Claude needs attention. While busy, a background loop spins the marker.
#
# Usage: tmux-claude-status.sh busy|waiting|done|clear

set -eu

[[ -n "${TMUX_PANE:-}" ]] || exit 0

state="${1:?usage: tmux-claude-status.sh busy|waiting|done|clear}"

# Stop does not fire when the user interrupts Claude with Esc, so check the pane
# instead: while Claude works, its footer (the last non-empty line) shows this
# hint.
working() {
  tmux capture-pane -p -t "${TMUX_PANE}" |
    awk 'NF {last = $0} END {exit !index(last, "esc to interrupt")}'
}

spin() {
  local frame=0
  while [[ "$(tmux show -wqv -t "${TMUX_PANE}" @claude)" == 'busy' ]]; do
    tmux set -w -t "${TMUX_PANE}" @claude_frame "${frame}"
    frame=$(((frame + 1) % 10))
    # Check about once a second
    if [[ "${frame}" -eq 0 ]] && ! working; then
      tmux set -w -t "${TMUX_PANE}" @claude 'done'
    fi
    sleep 0.12
  done
  tmux set -w -u -t "${TMUX_PANE}" @claude_spinner
}

case "${state}" in
  clear)
    tmux set -w -u -t "${TMUX_PANE}" @claude
    ;;
  busy)
    tmux set -w -t "${TMUX_PANE}" @claude 'busy'
    pid="$(tmux show -wqv -t "${TMUX_PANE}" @claude_spinner)"
    if [[ -z "${pid}" ]] || ! kill -0 "${pid}" 2>/dev/null; then
      # Detach so the hook returns immediately
      spin </dev/null >/dev/null 2>&1 &
      tmux set -w -t "${TMUX_PANE}" @claude_spinner "$!"
    fi
    ;;
  waiting | done)
    tmux set -w -t "${TMUX_PANE}" @claude "${state}"
    # Mark the bell as Claude's for the alert-bell hook in ~/.tmux.conf, and
    # drop the mark shortly after, so a later shell bell is not misattributed.
    tmux set -w -t "${TMUX_PANE}" @claude_ringing '1'
    # Ring the bell on the pane's tty, since Claude captures stdout
    printf '\a' >"$(tmux display -p -t "${TMUX_PANE}" '#{pane_tty}')"
    (
      sleep 0.5
      tmux set -w -u -t "${TMUX_PANE}" @claude_ringing
    ) </dev/null >/dev/null 2>&1 &
    ;;
  *)
    echo "Unknown state: ${state}" >&2
    exit 1
    ;;
esac
