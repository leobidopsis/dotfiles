#!/bin/bash
set -euo pipefail

echo "🚀 Starting dotfiles setup..."

# Request sudo upfront and keep it alive throughout the script
sudo -v
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

# Require Apple Silicon
if [[ "$(uname -m)" != "arm64" ]]; then
    echo "❌ This setup only supports Apple Silicon Macs. Detected: $(uname -m)"
    exit 1
fi

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$SCRIPT_DIR/macos-install"

# Make all install scripts executable
chmod +x "$INSTALL_DIR"/*.sh

echo "📦 Step 1/9: Installing Homebrew..."
bash "$INSTALL_DIR/01_install_homebrew.sh"

# Each step runs as its own child process, so the brew PATH set inside step 1
# dies with it. Load it here: install.sh exports PATH to every later step.
eval "$(/opt/homebrew/bin/brew shellenv)"

echo "🍺 Step 2/9: Installing Homebrew packages..."
bash "$INSTALL_DIR/02_install_brew_formulae_and_casks.sh"

echo "🛠️  Step 3/9: Installing utilities (ble.sh, uv)..."
bash "$INSTALL_DIR/03_install_utils.sh"

echo "🦀 Step 4/9: Installing Rust..."
bash "$INSTALL_DIR/09_rust_setup.sh"

echo "🔗 Step 5/9: Setting up dotfiles symlinks..."
bash "$INSTALL_DIR/04_dotfiles_setup.sh"

echo "👤 Step 6/9: Configuring Git..."
bash "$INSTALL_DIR/05_git_setup.sh"

echo "🐍 Step 7/9: Setting up Python with uv..."
bash "$INSTALL_DIR/06_uv_setup.sh"

echo "🌟 Step 8/9: Setting up Starship..."
bash "$INSTALL_DIR/07_starship_setup.sh"

# WezTerm/wezmux retired in favour of cmux; configs kept in archive/wezterm/.
# echo "🖥️  Step XX: Setting up WezTerm..."
# bash "$INSTALL_DIR/XX_wezterm_setup.sh"

echo "🤖 Step 9/9: Installing Claude Code CLI..."
bash "$INSTALL_DIR/10_claude_code_setup.sh"

echo "🎉 Dotfiles setup complete!"
echo "Please restart your terminal or run 'source ~/.bash_profile' to apply changes."