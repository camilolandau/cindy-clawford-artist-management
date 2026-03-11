#!/bin/bash
# overlay.sh — Deploy Cindy Clawford workspace files to OpenClaw.
#
# Run this AFTER 'openclaw onboard' to replace default workspace files
# with Cindy's custom files. This is the generic version — no artist-specific
# content. The artist's info is collected during Cindy's onboarding conversation.
#
# This script ONLY touches:
#   1. Workspace files (SOUL.md, IDENTITY.md, etc.)
#   2. models.json (agent model definitions)
#   3. auth-profiles.json (adds anthropic/google profiles if missing)
#   4. BOOTSTRAP.md (copied from ONBOARDING.md to trigger first-run onboarding)
#
# It does NOT touch openclaw.json.
#
# Usage:
#   cd ~/cindy-clawford-artist-management
#   ./overlay.sh                              # auto-detect ~/.openclaw
#   ./overlay.sh /path/to/.openclaw           # specify openclaw root

set -e

# Auto-detect openclaw root
if [ -n "$1" ]; then
    OPENCLAW_ROOT="$1"
elif [ -d "$HOME/.openclaw" ]; then
    OPENCLAW_ROOT="$HOME/.openclaw"
else
    echo "ERROR: Could not find ~/.openclaw directory."
    echo "Usage: ./overlay.sh [/path/to/.openclaw]"
    exit 1
fi

WORKSPACE="$OPENCLAW_ROOT/workspace"
AGENT_DIR="$OPENCLAW_ROOT/agents/main/agent"
AUTH="$AGENT_DIR/auth-profiles.json"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if [ ! -d "$WORKSPACE" ]; then
    echo "ERROR: Workspace not found at: $WORKSPACE"
    echo "Did you run 'openclaw onboard' first?"
    exit 1
fi

echo "=== Cindy Clawford Workspace Overlay ==="
echo "OpenClaw root: $OPENCLAW_ROOT"
echo "Workspace:     $WORKSPACE"
echo ""

# --- Core Agent Files (overwrite OpenClaw defaults) ---

echo "[1/6] Overwriting core agent files..."
for f in SOUL.md IDENTITY.md USER.md AGENTS.md TOOLS.md HEARTBEAT.md; do
    if [ -f "$SCRIPT_DIR/workspace/$f" ]; then
        cp "$SCRIPT_DIR/workspace/$f" "$WORKSPACE/$f"
        echo "  -> $f"
    fi
done

# --- BOOTSTRAP.md (triggers first-run onboarding) ---

echo "[2/6] Setting up onboarding trigger..."
if [ -f "$SCRIPT_DIR/workspace/ONBOARDING.md" ]; then
    cp "$SCRIPT_DIR/workspace/ONBOARDING.md" "$WORKSPACE/BOOTSTRAP.md"
    echo "  -> BOOTSTRAP.md (copied from ONBOARDING.md)"
    echo "     Cindy will start onboarding on the artist's first message."
else
    echo "  -> WARNING: ONBOARDING.md not found. Onboarding won't trigger."
fi

# --- Model Configuration ---

echo "[3/6] Updating model configuration..."
if [ -d "$AGENT_DIR" ] && [ -f "$SCRIPT_DIR/agent/models.json" ]; then
    cp "$SCRIPT_DIR/agent/models.json" "$AGENT_DIR/models.json"
    echo "  -> models.json (Claude + Gemini providers)"
else
    echo "  -> SKIPPED: Agent directory not found at $AGENT_DIR"
fi

# --- Patch auth-profiles.json (add anthropic/google if missing) ---

echo "[4/6] Checking auth-profiles.json..."
if [ -f "$AUTH" ] && command -v python3 &> /dev/null; then
    AUTH_PATH="$AUTH" python3 -c '
import json, os, sys

auth_path = os.environ["AUTH_PATH"]
try:
    with open(auth_path, "r") as f:
        auth = json.load(f)
except json.JSONDecodeError as e:
    print(f"  -> ERROR: auth-profiles.json has invalid JSON: {e}")
    print(f"     Path: {auth_path}")
    sys.exit(0)

profiles = auth.setdefault("profiles", {})
changed = False

if "anthropic:default" not in profiles:
    profiles["anthropic:default"] = {
        "type": "api_key",
        "provider": "anthropic",
        "key": "PASTE_YOUR_ANTHROPIC_API_KEY_HERE"
    }
    changed = True
    print("  -> Added anthropic:default profile (needs API key)")
else:
    key = profiles["anthropic:default"].get("key", "")
    if not key or "PASTE_" in key or "YOUR_" in key:
        print("  -> anthropic:default exists but needs a real API key")
        print("     Edit: " + auth_path)
    else:
        print("  -> anthropic:default OK (key present)")

if "google:default" not in profiles:
    profiles["google:default"] = {
        "type": "api_key",
        "provider": "google",
        "key": "PASTE_YOUR_GEMINI_API_KEY_HERE"
    }
    changed = True
    print("  -> Added google:default profile (needs API key)")
else:
    print("  -> google:default OK")

if changed:
    with open(auth_path, "w") as f:
        json.dump(auth, f, indent=2)
        f.write("\n")
' || echo "  -> WARNING: Python patch failed, auth unchanged"
elif [ ! -f "$AUTH" ]; then
    echo "  -> SKIPPED: auth-profiles.json not found"
else
    echo "  -> SKIPPED: python3 not found"
fi

# --- Templates & Reference ---

echo "[5/6] Copying templates and reference files..."
mkdir -p "$WORKSPACE/04_TEMPLATES"
for f in weekly_report.md release_checklist.md show_checklist.md; do
    if [ -f "$SCRIPT_DIR/workspace/04_TEMPLATES/$f" ]; then
        cp "$SCRIPT_DIR/workspace/04_TEMPLATES/$f" "$WORKSPACE/04_TEMPLATES/$f"
        echo "  -> 04_TEMPLATES/$f"
    fi
done

mkdir -p "$WORKSPACE/02_REFERENCE"
if [ -f "$SCRIPT_DIR/workspace/02_REFERENCE/credentials-template.md" ]; then
    cp "$SCRIPT_DIR/workspace/02_REFERENCE/credentials-template.md" "$WORKSPACE/02_REFERENCE/credentials-template.md"
    echo "  -> 02_REFERENCE/credentials-template.md"
fi

mkdir -p "$WORKSPACE/03_MEMORY/daily"
if [ -f "$SCRIPT_DIR/workspace/03_MEMORY/MEMORY.md" ]; then
    cp "$SCRIPT_DIR/workspace/03_MEMORY/MEMORY.md" "$WORKSPACE/03_MEMORY/MEMORY.md"
    echo "  -> 03_MEMORY/MEMORY.md"
fi

# --- Create Empty Directories ---

echo "[6/6] Ensuring directory structure..."
mkdir -p "$WORKSPACE/00_INBOX"
mkdir -p "$WORKSPACE/01_PROJECTS"
mkdir -p "$WORKSPACE/state"
echo "  -> 00_INBOX/, 01_PROJECTS/, state/"

# --- Verify ---

echo ""
MISSING=""
for f in SOUL.md IDENTITY.md USER.md AGENTS.md TOOLS.md HEARTBEAT.md BOOTSTRAP.md; do
    if [ ! -f "$WORKSPACE/$f" ]; then
        MISSING="$MISSING $f"
    fi
done

if [ -n "$MISSING" ]; then
    echo "WARNING: Missing workspace files:$MISSING"
else
    echo "All core files present (including BOOTSTRAP.md for onboarding)."
fi

echo ""
echo "=== Overlay complete! ==="
echo ""
echo "NOTE: This script does NOT modify openclaw.json."
echo "To set the default model, edit openclaw.json manually:"
echo "  nano $OPENCLAW_ROOT/openclaw.json"
echo ""

# Check if API keys still need to be set
if [ -f "$AUTH" ] && command -v python3 &> /dev/null; then
    AUTH_PATH="$AUTH" python3 -c '
import json, os
auth_path = os.environ["AUTH_PATH"]
with open(auth_path) as f:
    d = json.load(f)
key = d.get("profiles",{}).get("anthropic:default",{}).get("key","")
if not key or "PASTE_" in key or "YOUR_" in key:
    print("ACTION REQUIRED: Paste your Anthropic API key:")
    print("  nano " + auth_path)
    print("  Replace PASTE_YOUR_ANTHROPIC_API_KEY_HERE with your real key")
    print("  Get one at: https://console.anthropic.com/settings/keys")
    print()
' 2>/dev/null
fi

echo "Then restart:"
echo "  openclaw gateway stop && openclaw gateway"
