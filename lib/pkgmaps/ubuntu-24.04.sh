# Package name map for ubuntu-24.04 (abstract name -> apt package)
# Used by lib/pkg.sh. Keep abstract names distro-neutral.
# Empty value = distro package is unsuitable/absent; the core script installs it another way.

declare -gA PKG=(
  [ca-certificates]=ca-certificates
  [curl]=curl
  [wget]=wget
  [git]=git
  [unzip]=unzip
  [tar]=tar

  [tmux]=tmux
  [zsh]=zsh
  [fzf]=fzf
  # noble ships neovim 0.9.5, too old for LazyVim -> upstream release (core/neovim.sh)
  [neovim]=
  [ripgrep]=ripgrep
  [fd-find]=fd-find
  [gcc]=gcc
  [g++]=g++
  [libc6-dev]=libc6-dev
  [make]=make
  [cmake]=cmake
  [ninja]=ninja-build
  [clangd]=clangd
  [clang-format]=clang-format
  [clang-tidy]=clang-tidy
  [lldb]=lldb
  [bear]=bear
  [pkg-config]=pkg-config
  [zip]=zip
)
