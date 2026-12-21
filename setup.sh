#! /bin/bash
#
# Set up a new computer from this repo. Run it once per computer; after that,
# `git pull` and extract-useful.sh are enough to pick up changes.

set -euo pipefail

# Run from the repo, wherever this was called from
cd "$(dirname "$(readlink -f "$0")")"

has() {
  command -v "$1" > /dev/null 2>&1
}


echo "== packages"
if has pacman; then
  packages=(age bind jq shellcheck)
  # .bashrc loads kubectl's completion. Skip it if it was installed another way.
  has kubectl || packages+=(kubectl)
  sudo pacman -S --needed --noconfirm "${packages[@]}"
else
  echo "no pacman here. see packages.txt and install them by hand"
fi


# Before the config files: this installs Omarchy's nvim config only when there is
# no ~/.config/nvim, and extract-useful.sh creates that directory.
echo "== nvim config"
if has omarchy-nvim-setup && [[ ! -d "${HOME}/.config/nvim" ]]; then
  omarchy-nvim-setup
else
  echo "already there, or not omarchy. skipping"
fi


# Before the coding agents, so that adding the OpenCode plugin finds
# opencode.json already in place and keeps its options.
echo "== config files and scripts"
./extract-useful.sh


echo "== touchpad service"
if has omarchy-toggle-touchpad; then
  systemctl --user daemon-reload
  systemctl --user enable --now touchpad-autoswitch.service
else
  echo "not omarchy. skipping"
fi


echo "== ssh agent"
if has omarchy-setup-security-ssh-agent; then
  omarchy-setup-security-ssh-agent
else
  echo "not omarchy. skipping"
fi


# Get the plugin versions in lazy-lock.json. Starting nvim installs any missing
# plugins, but also rewrites the lock file with the versions already on this
# computer. So do that first, then put our lock file back and restore from it.
echo "== nvim plugins"
if has nvim && [[ -f "${HOME}/.config/nvim/lua/config/lazy.lua" ]]; then
  nvim --headless +qa
  cp .config/nvim/lazy-lock.json "${HOME}/.config/nvim/"
  nvim --headless "+Lazy! restore" +qa
  echo
else
  echo "no LazyVim here. skipping"
fi


echo "== coding agents"
bash setup-coding-agents.sh


cat << 'EOF'

Done. Still to do by hand:
  - log out and back in, so everything uses the new ssh agent
  - check ~/.config/hypr/monitors.lua suits this computer's screens
  - gh-login.sh --setup
  - mkdir -p ~/workspace && cd ~/workspace && bash ~/scripts_n_rcs/personal-repos.sh
EOF
