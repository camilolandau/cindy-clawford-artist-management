# Cindy Clawford — Manual Setup Guide

Step-by-step setup for the Cindy Clawford AI artist manager. Use this if `setup.sh` doesn't work on your system, or if you prefer to understand each step.

## Model Strategy

- **Claude Sonnet 4** — Default for conversations and reasoning (WhatsApp chats, complex tasks)
- **Claude Haiku 4.5** — Cheaper option for simpler conversation tasks
- **Gemini 2.5 Flash** — Free tier for heartbeat checks, routine file reads, background tasks

This keeps costs low while giving Cindy the reasoning ability she needs for real conversations.

---

## Key Concept: Order of Operations

OpenClaw's onboard wizard creates default template files. The overlay script replaces them with Cindy's custom files.

**The correct order is:**
1. Install OpenClaw and run onboard (let it create defaults)
2. Clone this repo
3. Run `overlay.sh` to replace defaults with Cindy's files

---

## Prerequisites

- macOS or Linux
- Node.js 22+
- Git
- Anthropic API key (https://console.anthropic.com/settings/keys)
- Gemini API key — optional (https://aistudio.google.com/apikey)

## Step 1: Install System Dependencies

### macOS
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew install node git
```

### Linux (Ubuntu/Debian)
```bash
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt-get install -y nodejs git
```

## Step 2: Install OpenClaw

```bash
npm install -g openclaw@latest
openclaw --version
```

## Step 3: Run Onboard

```bash
openclaw onboard --install-daemon
```

This creates `~/.openclaw/` with:
```
~/.openclaw/
├── openclaw.json              <- Main config
├── agents/main/agent/
│   ├── auth-profiles.json     <- API keys
│   ├── models.json            <- LLM model definitions
│   └── sessions/
├── credentials/whatsapp/default/
├── cron/jobs.json
└── workspace/
    ├── SOUL.md, IDENTITY.md, USER.md, AGENTS.md, TOOLS.md, BOOTSTRAP.md
    └── (default templates — we'll overwrite these)
```

**During onboard:**
- When asked about WhatsApp: enable it, choose **native** mode
- When asked about a model/provider: choose Gemini for now (we'll configure models after overlay)
- Scan the QR code to connect WhatsApp

## Step 4: Set Up API Keys

Edit auth-profiles.json to include both Anthropic and Google keys:

```bash
nano ~/.openclaw/agents/main/agent/auth-profiles.json
```

It should look like:
```json
{
  "version": 1,
  "profiles": {
    "anthropic:default": {
      "type": "api_key",
      "provider": "anthropic",
      "key": "sk-ant-YOUR_ANTHROPIC_API_KEY"
    },
    "google:default": {
      "type": "api_key",
      "provider": "google",
      "key": "YOUR_GEMINI_API_KEY"
    }
  }
}
```

**Where to get keys:**
| Key | URL | Cost |
|-----|-----|------|
| Anthropic API | https://console.anthropic.com/settings/keys | Pay-per-use (~$3/M input, ~$15/M output for Sonnet) |
| Gemini API | https://aistudio.google.com/apikey | Free tier |

## Step 5: Clone This Repo

```bash
cd ~
git clone https://github.com/YOUR_USERNAME/cindy-clawford-artist-management.git
```

## Step 6: Run the Overlay

```bash
cd ~/cindy-clawford-artist-management
chmod +x overlay.sh
./overlay.sh
```

The script copies Cindy's custom workspace files into `~/.openclaw/workspace/` and sets up the onboarding trigger (BOOTSTRAP.md).

## Step 7: Set Up Credentials (Optional)

If you want Cindy to manage platform accounts:

```bash
cd ~/.openclaw/workspace/02_REFERENCE
cp credentials-template.md credentials.md
# Edit credentials.md with real passwords
```

## Step 8: Set the Default Model

Edit openclaw.json to set Claude as the default model:

```bash
nano ~/.openclaw/openclaw.json
```

Find the `agents.defaults.model` field and set it to `claude-sonnet-4-20250514`.

Verify:
```bash
python3 -c "import json; d=json.load(open('$HOME/.openclaw/openclaw.json')); print('model:', d['agents']['defaults']['model'])"
```

## Step 9: Restart and Test

```bash
openclaw gateway stop && openclaw gateway
```

Send a WhatsApp message: **"hi"**

Cindy will introduce herself and start the onboarding process — asking you about your music, goals, and online presence. She'll then build your entire workspace automatically.

---

## Cost Management

**Estimated monthly cost with Claude Sonnet 4:**
- ~10 WhatsApp conversations/day, ~2K tokens each = ~600K tokens/day
- ~24 heartbeats/day (if using Claude for these too) = ~1.2M tokens/day
- Monthly: ~54M tokens input, ~5M tokens output ~ **$160-240/mo at full Sonnet rates**

**To keep costs under ~$30-50/mo:**
- Use **Haiku 4.5** instead of Sonnet for most conversations (~4x cheaper)
- Use **Gemini Flash** (free) for heartbeats by configuring heartbeat-specific model in cron jobs
- Keep conversations concise — the agent files already instruct Cindy to be brief
- Set `summarize_message_threshold` low (e.g., 10-15) to compress context earlier

**Cheapest viable setup:** Haiku 4.5 for conversations + Gemini Flash for heartbeats ~ **$10-20/mo**

---

## Updating After Changes

When you pull updates from this repo:

```bash
cd ~/cindy-clawford-artist-management
git pull
./overlay.sh
openclaw gateway stop && openclaw gateway
```

Note: `overlay.sh` will NOT overwrite project files that Cindy created during onboarding (those live in `01_PROJECTS/` inside `~/.openclaw/workspace/`).

## Maintenance

### Check status
```bash
openclaw gateway status
```

### Restart
```bash
openclaw gateway stop && openclaw gateway
```

### Update OpenClaw
```bash
npm update -g openclaw@latest
# Re-run overlay after updating in case onboard resets files:
cd ~/cindy-clawford-artist-management && ./overlay.sh
```

### Re-connect WhatsApp
```bash
openclaw onboard
# Scan QR code again, then re-run overlay:
cd ~/cindy-clawford-artist-management && ./overlay.sh
```

---

## Troubleshooting

### Cindy says "I don't have that file"
OpenClaw overwrote Cindy's files with defaults. Fix:
```bash
cd ~/cindy-clawford-artist-management && ./overlay.sh && openclaw gateway stop && openclaw gateway
```

### LLM error: API key not valid
Check `~/.openclaw/agents/main/agent/auth-profiles.json` for your keys.

### Models not working
Verify models.json has the right providers:
```bash
cat ~/.openclaw/agents/main/agent/models.json | python3 -m json.tool | head -30
```
Should show `anthropic` and `gemini` providers.

### WhatsApp disconnected
Sessions can expire. Run `openclaw onboard` to re-scan QR code.
**After re-onboarding, always re-run `overlay.sh`** to restore custom files.

### Heartbeat is always silent
Check that HEARTBEAT.md has tasks (not the blank default). If overwritten, re-run `overlay.sh`.

### Onboarding didn't trigger
Check that BOOTSTRAP.md exists in `~/.openclaw/workspace/`. If not:
```bash
cd ~/cindy-clawford-artist-management && ./overlay.sh
```
