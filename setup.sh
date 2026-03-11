#!/bin/bash
# setup.sh — One-command installer for Cindy Clawford Artist Management
#
# Usage:
#   git clone https://github.com/YOUR_USERNAME/cindy-clawford-artist-management.git
#   cd cindy-clawford-artist-management
#   ./setup.sh

set -e

echo ""
echo "🐾  Cindy Clawford — Artist Management Setup"
echo "=============================================="
echo ""

# --- Detect OS ---

OS="unknown"
if [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="linux"
else
    echo "WARNING: Unsupported OS ($OSTYPE). Proceeding anyway..."
    OS="linux"
fi
echo "Detected OS: $OS"

# --- Check/Install Node.js 22+ ---

install_node() {
    echo ""
    echo "[1/6] Checking Node.js..."

    if command -v node &> /dev/null; then
        NODE_VERSION=$(node -v | sed 's/v//' | cut -d. -f1)
        if [ "$NODE_VERSION" -ge 22 ]; then
            echo "  Node.js $(node -v) — OK"
            return
        else
            echo "  Node.js $(node -v) found but need v22+."
        fi
    else
        echo "  Node.js not found."
    fi

    echo ""
    read -p "  Install Node.js 22? (y/n): " INSTALL_NODE
    if [[ "$INSTALL_NODE" != "y" && "$INSTALL_NODE" != "Y" ]]; then
        echo "  Skipping Node.js install. Please install Node.js 22+ manually."
        echo "  https://nodejs.org/en/download/"
        exit 1
    fi

    if [ "$OS" = "macos" ]; then
        if ! command -v brew &> /dev/null; then
            echo "  Installing Homebrew..."
            /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        fi
        brew install node
    elif [ "$OS" = "linux" ]; then
        echo "  Installing Node.js 22 via NodeSource..."
        curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
        sudo apt-get install -y nodejs
    fi

    echo "  Node.js $(node -v) installed."
}

# --- Check git ---

check_git() {
    echo ""
    echo "[2/6] Checking git..."
    if command -v git &> /dev/null; then
        echo "  git $(git --version | cut -d' ' -f3) — OK"
    else
        echo "  git not found. Please install git first."
        if [ "$OS" = "macos" ]; then
            echo "  Run: xcode-select --install"
        else
            echo "  Run: sudo apt-get install git"
        fi
        exit 1
    fi
}

# --- Install OpenClaw ---

install_openclaw() {
    echo ""
    echo "[3/6] Installing OpenClaw..."
    if command -v openclaw &> /dev/null; then
        echo "  OpenClaw already installed: $(openclaw --version 2>/dev/null || echo 'version unknown')"
        read -p "  Reinstall/update? (y/n): " UPDATE_OC
        if [[ "$UPDATE_OC" == "y" || "$UPDATE_OC" == "Y" ]]; then
            npm install -g openclaw@latest
        fi
    else
        npm install -g openclaw@latest
        echo "  OpenClaw installed."
    fi
}

# --- Run OpenClaw Onboard ---

run_onboard() {
    echo ""
    echo "[4/6] Running OpenClaw onboard..."
    echo ""
    echo "  This is interactive — follow the prompts:"
    echo "  - Enable WhatsApp and choose NATIVE mode"
    echo "  - Scan the QR code with your phone"
    echo "  - Choose any model/provider for now (we'll configure models next)"
    echo ""
    read -p "  Ready to start onboarding? (y/n): " START_ONBOARD
    if [[ "$START_ONBOARD" != "y" && "$START_ONBOARD" != "Y" ]]; then
        echo "  Skipping onboard. Run 'openclaw onboard --install-daemon' manually later."
        echo "  Then re-run this script."
        exit 0
    fi

    openclaw onboard --install-daemon

    if [ ! -d "$HOME/.openclaw" ]; then
        echo ""
        echo "  ERROR: ~/.openclaw was not created. Onboard may have failed."
        echo "  Try running 'openclaw onboard --install-daemon' manually."
        exit 1
    fi
    echo "  Onboard complete."
}

# --- Configure API Keys ---

configure_keys() {
    echo ""
    echo "[5/6] Configuring API keys..."
    echo ""

    AUTH="$HOME/.openclaw/agents/main/agent/auth-profiles.json"

    if [ ! -f "$AUTH" ]; then
        echo "  WARNING: auth-profiles.json not found at $AUTH"
        echo "  Skipping key configuration. Run overlay.sh after fixing."
        return
    fi

    # Anthropic key
    echo "  Anthropic API key (recommended — powers conversations)"
    echo "  Get one at: https://console.anthropic.com/settings/keys"
    echo ""
    read -p "  Paste your Anthropic API key (or press Enter to skip): " ANTHROPIC_KEY

    if [ -n "$ANTHROPIC_KEY" ]; then
        AUTH_PATH="$AUTH" ANTHROPIC_KEY="$ANTHROPIC_KEY" python3 -c '
import json, os
auth_path = os.environ["AUTH_PATH"]
key = os.environ["ANTHROPIC_KEY"]
with open(auth_path, "r") as f:
    auth = json.load(f)
profiles = auth.setdefault("profiles", {})
profiles["anthropic:default"] = {
    "type": "api_key",
    "provider": "anthropic",
    "key": key
}
with open(auth_path, "w") as f:
    json.dump(auth, f, indent=2)
    f.write("\n")
print("  Anthropic key saved.")
' || echo "  WARNING: Failed to save Anthropic key."
    else
        echo "  Skipped. You can add it later in: $AUTH"
    fi

    # Gemini key
    echo ""
    echo "  Gemini API key (optional — free tier for background tasks)"
    echo "  Get one at: https://aistudio.google.com/apikey"
    echo ""
    read -p "  Paste your Gemini API key (or press Enter to skip): " GEMINI_KEY

    if [ -n "$GEMINI_KEY" ]; then
        AUTH_PATH="$AUTH" GEMINI_KEY="$GEMINI_KEY" python3 -c '
import json, os
auth_path = os.environ["AUTH_PATH"]
key = os.environ["GEMINI_KEY"]
with open(auth_path, "r") as f:
    auth = json.load(f)
profiles = auth.setdefault("profiles", {})
profiles["google:default"] = {
    "type": "api_key",
    "provider": "google",
    "key": key
}
with open(auth_path, "w") as f:
    json.dump(auth, f, indent=2)
    f.write("\n")
print("  Gemini key saved.")
' || echo "  WARNING: Failed to save Gemini key."
    else
        echo "  Skipped. You can add it later in: $AUTH"
    fi
}

# --- Run Overlay ---

run_overlay() {
    echo ""
    echo "[6/6] Deploying Cindy's workspace files..."
    echo ""

    SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
    chmod +x "$SCRIPT_DIR/overlay.sh"
    "$SCRIPT_DIR/overlay.sh"
}

# --- Restart Gateway ---

restart_gateway() {
    echo ""
    echo "Restarting OpenClaw gateway..."
    openclaw gateway stop 2>/dev/null || true
    openclaw gateway &
    sleep 2
    echo ""
    echo "=============================================="
    echo "🐾  Setup complete!"
    echo "=============================================="
    echo ""
    echo "Send Cindy a WhatsApp message to get started!"
    echo "Just say \"hi\" — she'll introduce herself and"
    echo "walk you through a quick onboarding to learn"
    echo "about you and your music."
    echo ""
    echo "Useful commands:"
    echo "  openclaw gateway status   — check if running"
    echo "  openclaw gateway stop     — stop the gateway"
    echo "  openclaw gateway          — start the gateway"
    echo ""
}

# --- Main ---

install_node
check_git
install_openclaw

if [ -d "$HOME/.openclaw/workspace" ]; then
    echo ""
    echo "  Found existing ~/.openclaw — skipping onboard."
    echo "  (Delete ~/.openclaw and re-run setup.sh for a fresh install.)"
else
    run_onboard
fi

configure_keys
run_overlay
restart_gateway
