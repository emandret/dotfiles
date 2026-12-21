#!/bin/bash
set -eu

# Claude Code hook: keep the session state in the @claude window option, which
# ~/.tmux.conf shows as a marker on the tab, and ring the bell when Claude needs
# attention.
#
# Usage: tmux-claude-status.sh busy|waiting|done|clear

[[ -n "${TMUX_PANE:-}" ]] || exit 0

state="${1:?usage: tmux-claude-status.sh busy|waiting|done|clear}"

set_state () {
  tmux set -w -t "${TMUX_PANE}" @claude "$1"
}

# Stop does not fire when the user interrupts Claude with Esc, so check the pane
# instead: while Claude works, its footer (the last non-empty line) shows this
# hint.
working () {
  tmux capture-pane -p -t "${TMUX_PANE}" |
    awk 'NF {last = $0} END {exit !index(last, "esc to interrupt")}'
}

# While busy, check once a second whether Claude is still working
watch_interrupt () {
  while sleep 1 && [[ "$(tmux show -wqv -t "${TMUX_PANE}" @claude)" == 'busy' ]]; do
    if ! working; then
      set_state 'done'
    fi
  done
  tmux set -w -u -t "${TMUX_PANE}" @claude_watcher
}

case "${state}" in
  clear)
    tmux set -w -u -t "${TMUX_PANE}" @claude
    ;;
  busy)
    set_state 'busy'
    pid="$(tmux show -wqv -t "${TMUX_PANE}" @claude_watcher)"
    if [[ -z "${pid}" ]] || ! kill -0 "${pid}" 2>/dev/null; then
      # Detach so the hook returns immediately
      watch_interrupt </dev/null >/dev/null 2>&1 &
      tmux set -w -t "${TMUX_PANE}" @claude_watcher "$!"
    fi
    ;;
  waiting | done)
    set_state "${state}"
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
