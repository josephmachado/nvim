#!/usr/bin/env bash
# Create/start a Lima VM, install Neovim + dev tools, and clone an nvim config.
# Usage: ./setup-lima-nvim.sh [instance-name]   (default: "default")
set -euo pipefail

VM="${1:-default}"
REPO="https://github.com/josephmachado/nvim.git"

run() { limactl shell "$VM" -- bash -lc "$1"; }

command -v limactl >/dev/null || { echo "limactl not found. Install Lima first (brew install lima)."; exit 1; }

echo "==> Starting VM '$VM'"
if limactl list -q 2>/dev/null | grep -qx "$VM"; then
  limactl start "$VM" 2>/dev/null || true   # already running is fine
else
  limactl start --name="$VM" --tty=false template://default
fi

echo "==> Installing system packages"
run 'sudo apt-get update && sudo apt-get install -y \
  git curl unzip ripgrep fd-find build-essential xdg-utils \
  python3-venv python3-pynvim pipx'

echo "==> Installing Node.js LTS"
run 'curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash - && sudo apt-get install -y nodejs'

echo "==> Installing latest Neovim"
run '
  set -e
  ARCH=$(uname -m); [ "$ARCH" = "aarch64" ] && ARCH=arm64
  cd /tmp
  curl -fsSLO "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$ARCH.tar.gz"
  sudo rm -rf /opt/nvim && sudo mkdir -p /opt/nvim
  sudo tar -xzf "nvim-linux-$ARCH.tar.gz" -C /opt/nvim --strip-components=1
  sudo ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim
  rm "nvim-linux-$ARCH.tar.gz"'

echo "==> Installing pyright and ruff"
run 'sudo npm install -g pyright'
run 'pipx install ruff || pipx upgrade ruff; pipx ensurepath'

echo "==> Cloning Neovim config"
run "
  if [ -d ~/.config/nvim ]; then
    mv ~/.config/nvim ~/.config/nvim.bak.\$(date +%s)
    echo 'Existing config moved to ~/.config/nvim.bak.*'
  fi
  mkdir -p ~/.config
  git clone $REPO ~/.config/nvim"

echo "==> Versions"
run 'export PATH="$HOME/.local/bin:$PATH"
  nvim --version | head -1
  rg --version | head -1
  echo "node $(node -v)"
  echo "pyright $(pyright --version)"
  ruff --version'

echo
echo "Done. Open Neovim with:  limactl shell $VM -- nvim"
