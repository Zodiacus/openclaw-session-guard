cat <<'EOF' > ~/projects/openclaw/openclaw-session-guard/README.md
# OpenClaw Session Guard

Self-healing watchdog for OpenClaw sessions and model configuration.

This tool prevents common issues when running OpenClaw with local LLMs (Ollama) and cloud models together, such as:

- Context window exploding to 200k tokens
- Local fallback persisting into sessions
- Telegram sessions getting stuck on local models
- Legacy sessions (agent:main:main) reappearing
- Unwanted provider/model overrides

---

## Features

- Automatic context cap enforcement (default: 32768)
- Removes all override fields safely
- Detects and cleans local-only sessions
- Deletes problematic legacy sessions
- Backup-first design (no destructive changes)
- Runs automatically via systemd timer
- Idempotent (safe to run repeatedly)

---

## Repository Structure

openclaw-session-guard/
├── openclaw-session-guard
├── install-openclaw-session-guard.sh
├── .gitignore
└── README.md

---

## Installation

chmod +x install-openclaw-session-guard.sh  
sudo ./install-openclaw-session-guard.sh

This will:

- Install script to /usr/local/bin
- Create systemd service + timer
- Run every 10 minutes automatically

---

## Configuration

Configured via environment variables in systemd:

OPENCLAW_USER=atinoco  
OPENCLAW_LOCAL_CONTEXT_CAP=32768  
OPENCLAW_LOCAL_MODELS=gemma4:e4b,qwen3.5:9b,gemma4:26b  
OPENCLAW_RESTART_MODE=none  
OPENCLAW_RESTART_UNIT=openclaw-gateway.service  
OPENCLAW_RESTART_COMMAND=openclaw gateway restart  

---

## Restart Modes

none  
No restart after fixes  

systemd  
Restarts a systemd service  

command  
Runs a custom command  

---

## Usage

Manual run:

sudo openclaw-session-guard  

Check timer:

systemctl status openclaw-session-guard.timer  

View logs:

journalctl -u openclaw-session-guard.service -n 50  

---

## What It Fixes

Context Explosion:

contextTokens: 200000 → 32768  
contextWindow: 200000 → 32768  

Fallback Persistence:

Removes:
- providerOverride
- modelOverride
- fallbackNotice*
- authProfileOverride*

Broken Sessions:

Removes:
agent:main:main  

---

## Safety Design

- Always creates timestamped backups
- Only modifies local model sessions
- Does not touch OpenAI primary model
- JSON validation before saving
- No destructive deletes beyond known bad states

---

## Known Behavior

- Runs every 10 minutes
- Only writes files if changes are needed
- Logs actions to systemd journal

---

## Recommended Settings

For RTX 3090 / similar:

Context cap: 32768  

Reason:

- Prevents VRAM exhaustion
- Keeps latency stable
- Avoids KV cache blowups

---

## Troubleshooting

Script runs but nothing changes:

no repairs needed  

Service not restarting OpenClaw:

Check restart mode  

Timer not running:

systemctl enable --now openclaw-session-guard.timer  

---

## Future Improvements

- Telegram alert integration
- Drift detection reporting
- Metrics output
- Config validation
- Auto-tuning context size

---

## License

MIT

---

## Author

Andres Tinoco / OpenClaw homelab setup
EOF
