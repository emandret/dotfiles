#!/bin/bash

set -euxo pipefail

packages=(
  argocd
  bash
  black
  clang-format
  cmake
  coreutils
  etcd
  fzf
  gh
  git
  gnupg
  go
  helm
  htop
  jq
  kind
  kubecolor
  kubectx
  kubernetes-cli
  neovim
  nmap
  node
  pandoc
  prettier
  pyenv
  qemu
  ripgrep
  shellcheck
  shfmt
  stylua
  hashicorp/tap/terraform
  tmux
  tree
  tree-sitter-cli
  vim
  watch
  wget
  yamlfmt
  yq
)

casks=(
  bitwarden
  font-dejavu-sans-mono-nerd-font
  iterm2
  monitorcontrol
  notion
  linear
  docker
  gcloud-cli
  datagrip
  mactex-no-gui
)

if ! command -v brew >/dev/null 2>&1; then
  echo 'Error: Homebrew is not installed; see https://brew.sh' >&2
  exit 1
fi

brew update
brew install "${packages[@]}"
brew install --cask "${casks[@]}"
