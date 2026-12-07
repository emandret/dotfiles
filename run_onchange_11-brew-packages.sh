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
  cmake-lint
  coreutils
  dotenv-linter
  eslint
  etcd
  flake8
  fzf
  gh
  git
  gnupg
  go
  go-jsonnet
  goimports
  golangci-lint
  golines
  google-java-format
  hadolint
  helm
  htop
  isort
  jq
  jsonlint
  kind
  kubecolor
  argoproj/tap/kubectl-argo-rollouts
  kubectx
  kubernetes-cli
  markdownlint-cli
  neovim
  nmap
  node
  opa
  pandoc
  php-code-sniffer
  php-cs-fixer
  prettier
  pyenv
  pylint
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
  trivy
  vim
  vint
  watch
  wget
  yamlfmt
  yamllint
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
  terraform-linters/tap/tflint
)

if ! command -v brew >/dev/null 2>&1; then
  echo 'Error: Homebrew is not installed; see https://brew.sh' >&2
  exit 1
fi

brew update
brew install "${packages[@]}"
brew install --cask "${casks[@]}"
