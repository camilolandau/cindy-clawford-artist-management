# Cindy Clawford — AI Artist Manager

An AI artist manager that actually manages your career.

Cindy Clawford is a free, open-source AI manager for independent musicians. She runs on your computer, talks to you over WhatsApp, and handles the stuff you hate doing — tracking shows, planning releases, managing social media, building press kits, doing research, and keeping your career organized.

She's not a chatbot. She's proactive, opinionated, and persistent. She remembers what you told her last week, checks her email, and sends you a nudge when your show is in 3 days and you haven't confirmed the setlist.

## What Cindy Does

- **Career strategy** — Builds and maintains a career plan based on your goals
- **Show management** — Tracks gigs, deadlines, logistics, and sends reminders
- **Release planning** — Manages release checklists, distributor timelines, playlist pitching
- **Social media** — Creates content calendars, drafts posts, keeps you consistent
- **Press & PR** — Maintains your EPK, tracks media contacts, drafts press outreach
- **Email** — Checks your manager inbox and flags what matters
- **Research** — Finds gig opportunities, open calls, grants, playlist curators
- **Weekly reports** — Summarizes what happened and what's next

## Quick Start

```bash
git clone https://github.com/YOUR_USERNAME/cindy-clawford-artist-management.git
cd cindy-clawford-artist-management
./setup.sh
```

The setup script will:
1. Install [OpenClaw](https://openclaw.com) (the AI agent platform Cindy runs on)
2. Connect your WhatsApp
3. Ask for your API keys
4. Deploy Cindy's workspace files

## What Happens Next

After setup, send Cindy a WhatsApp message — just say "hi."

She'll introduce herself and ask you about 20 questions about your music, your goals, your online presence, and how you work. Answer as much or as little as you want.

Then she silently builds your entire workspace:
- A career plan tailored to your goals
- Social media strategy for your platforms
- Content calendar starting this week
- Show tracker, release tracker, press hub
- Your bio (short and long versions)
- Contact directory and platform accounts list

From that point on, she's your manager. She checks in on heartbeats (every hour), runs background tasks, and messages you when something needs attention.

## Requirements

- macOS or Linux
- Node.js 22+
- An Anthropic API key ([get one here](https://console.anthropic.com/settings/keys))
- A Gemini API key (optional, free — for background tasks) ([get one here](https://aistudio.google.com/apikey))
- A phone with WhatsApp

## Cost

Cindy uses AI models that cost money per use. Here's what to expect:

| Setup | Monthly Cost | Best For |
|-------|-------------|----------|
| Claude Haiku + Gemini Flash | ~$10-20/mo | Budget-friendly, most artists |
| Claude Sonnet + Gemini Flash | ~$50-100/mo | Better reasoning, complex tasks |
| Claude Sonnet for everything | ~$150-250/mo | Maximum capability |

The free Gemini tier handles heartbeats and background tasks. You only pay for Claude when Cindy is actively thinking or talking to you.

## Manual Setup

If you prefer to set things up step by step (or if setup.sh doesn't work on your system), see [SETUP.md](SETUP.md).

## How It Works

Cindy runs on [OpenClaw](https://openclaw.com), an open-source AI agent platform. OpenClaw provides:
- WhatsApp integration (native, on your phone)
- Scheduled heartbeats (background task cycles)
- File-based workspace (Cindy's memory and project files)
- Multi-model support (Claude for conversations, Gemini for background tasks)

This repo contains Cindy's personality, instructions, and workspace templates. The `overlay.sh` script deploys them into OpenClaw's workspace directory.

## Project Structure

```
cindy-clawford-artist-management/
├── README.md              <- You are here
├── SETUP.md               <- Manual install guide
├── setup.sh               <- One-command installer
├── overlay.sh             <- Deploys files to OpenClaw
├── agent/
│   └── models.json        <- LLM model configuration
└── workspace/
    ├── SOUL.md            <- Cindy's personality and values
    ├── IDENTITY.md        <- Agent charter + file lookup rules
    ├── USER.md            <- About the artist (filled during onboarding)
    ├── AGENTS.md          <- Session workflow, memory, heartbeat behavior
    ├── TOOLS.md           <- Environment-specific notes
    ├── HEARTBEAT.md       <- Scheduled task checklist
    ├── ONBOARDING.md      <- First-run artist intake flow
    ├── 00_INBOX/          <- Incoming tasks and ideas
    ├── 01_PROJECTS/       <- Project files (created during onboarding)
    ├── 02_REFERENCE/      <- Credentials template
    ├── 03_MEMORY/         <- Long-term memory + daily logs
    └── 04_TEMPLATES/      <- Report and checklist templates
```

## Updating

When you pull updates from this repo:

```bash
cd cindy-clawford-artist-management
git pull
./overlay.sh
openclaw gateway stop && openclaw gateway
```

Note: `overlay.sh` overwrites core agent files but will NOT overwrite your artist-specific project files (those live in `01_PROJECTS/` inside `~/.openclaw/workspace/` and are created by Cindy during onboarding).

## Credits

- Built on [OpenClaw](https://openclaw.com) by the OpenClaw team
- Powered by [Claude](https://anthropic.com) (Anthropic) and [Gemini](https://ai.google.dev/) (Google)
- Created by [Camilo Landau](https://github.com/camilolandau)

## License

MIT — see [LICENSE](LICENSE)
