#!/bin/bash

set -euxo pipefail

user="$(whoami)"

if ! zsh_path="$(command -v zsh)"; then
  echo 'Error: zsh is not installed' >&2
  exit 1
fi

# chsh refuses shells not listed in /etc/shells
if ! grep -qxF "${zsh_path}" /etc/shells; then
  echo "${zsh_path}" | sudo tee -a /etc/shells
fi

if [[ "$(uname)" == 'Darwin' ]]; then
  current_shell="$(dscl . -read "/Users/${user}" UserShell | awk '{print $2}')"
else
  current_shell="$(getent passwd "${user}" | cut -d: -f7)"
fi

if [[ "${current_shell}" != "${zsh_path}" ]]; then
  sudo chsh -s "${zsh_path}" "${user}"
fi
