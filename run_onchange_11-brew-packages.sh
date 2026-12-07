#!/bin/bash

set -euxo pipefail

packages=(
  argocd
  asmfmt
  bash
  bibtex-tidy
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
  go-jsonnet
  goimports
  golines
  helm
  htop
  isort
  jq
  kind
  kubecolor
  argoproj/tap/kubectl-argo-rollouts
  kubectx
  kubernetes-cli
  neovim
  nmap
  node
  pandoc
  php-cs-fixer
  prettier
  pyenv
  qemu
  ripgrep
  rubyfmt
  shellcheck
  shfmt
  sqlfluff
  stylua
  hashicorp/tap/terraform
  tex-fmt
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
