#!/usr/bin/env bash
# Create/start a Lima VM, install Neovim + dev tools, and clone an nvim config.
# Usage: ./setup-lima-nvim.sh [instance-name]   (default: "default")
set -euo pipefail

VM="${1:-default}"
REPO="https://github.com/josephmachado/nvim.git"
NVIM_VERSION="v0.13.0"
NODE_VERSION="v26.15.1"

run() { limactl shell "$VM" -- bash -lc "$1"; }

command -v limactl >/dev/null || { echo "limactl not found. Install Lima first (brew install lima)."; exit 1; }

if limactl list -q 2>/dev/null | grep -qx "$VM"; then
  echo "==> VM '$VM' exists; deleting it to recreate with $PWD mounted (anything stored inside the VM is lost)"
  limactl delete --force "$VM"
fi

echo "==> Creating VM '$VM' (mounting $PWD read-write)"
limactl start --name="$VM" --tty=false --mount-only .:w template://default

echo "==> Installing system packages"
run 'sudo apt-get update && sudo apt-get install -y \
  git curl unzip xz-utils ripgrep fd-find build-essential xdg-utils \
  python3-venv python3-pynvim pipx'

echo "==> Installing Node.js $NODE_VERSION"
run '
  set -e
  ARCH=$(uname -m); case "$ARCH" in x86_64) ARCH=x64;; aarch64) ARCH=arm64;; esac
  V='"$NODE_VERSION"'
  cd /tmp
  curl -fsSLO "https://nodejs.org/dist/$V/node-$V-linux-$ARCH.tar.xz"
  sudo rm -rf /opt/node && sudo mkdir -p /opt/node
  sudo tar -xJf "node-$V-linux-$ARCH.tar.xz" -C /opt/node --strip-components=1
  for b in node npm npx; do sudo ln -sf /opt/node/bin/$b /usr/local/bin/$b; done
  rm "node-$V-linux-$ARCH.tar.xz"'

echo "==> Installing Neovim $NVIM_VERSION"
run '
  set -e
  ARCH=$(uname -m); [ "$ARCH" = "aarch64" ] && ARCH=arm64
  cd /tmp
  curl -fsSLO "https://github.com/neovim/neovim/releases/download/'"$NVIM_VERSION"'/nvim-linux-$ARCH.tar.gz"
  sudo rm -rf /opt/nvim && sudo mkdir -p /opt/nvim
  sudo tar -xzf "nvim-linux-$ARCH.tar.gz" -C /opt/nvim --strip-components=1
  sudo ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim
  rm "nvim-linux-$ARCH.tar.gz"'

echo "==> Installing pyright and ruff"
run 'sudo npm install -g pyright
  for b in pyright pyright-langserver; do sudo ln -sf /opt/node/bin/$b /usr/local/bin/$b; done'
run 'pipx install ruff || pipx upgrade ruff; pipx ensurepath'

echo "==> Cloning Neovim config from $REPO"
run "
  set -e
  mkdir -p ~/.config
  if [ -d ~/.config/nvim/.git ] && [ \"\$(git -C ~/.config/nvim remote get-url origin)\" = '$REPO' ]; then
    echo 'Config already cloned from $REPO; pulling latest.'
    git -C ~/.config/nvim pull --ff-only
  else
    if [ -e ~/.config/nvim ]; then
      mv ~/.config/nvim ~/.config/nvim.bak.\$(date +%s)
      echo 'Other config found; moved to ~/.config/nvim.bak.*'
    fi
    git clone '$REPO' ~/.config/nvim
  fi"

echo "==> Versions"
run 'export PATH="$HOME/.local/bin:$PATH"
  nvim --version | head -1
  rg --version | head -1
  echo "node $(node -v)"
  echo "pyright $(pyright --version)"
  ruff --version'

echo
echo "Done. Open Neovim with:  limactl shell $VM -- nvim"
