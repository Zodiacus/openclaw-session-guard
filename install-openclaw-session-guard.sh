#!/usr/bin/env bash
set -euo pipefail

SCRIPT_SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/openclaw-session-guard"
SCRIPT_DST="/usr/local/bin/openclaw-session-guard"

SERVICE_DST="/etc/systemd/system/openclaw-session-guard.service"
TIMER_DST="/etc/systemd/system/openclaw-session-guard.timer"

if [[ ! -f "$SCRIPT_SRC" ]]; then
  echo "[INSTALL] Missing script: $SCRIPT_SRC" >&2
  exit 1
fi

install -m 755 "$SCRIPT_SRC" "$SCRIPT_DST"

cat > "$SERVICE_DST" <<'UNIT'
[Unit]
Description=OpenClaw session guard and self-heal
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
Environment=OPENCLAW_USER=atinoco
Environment=OPENCLAW_LOCAL_CONTEXT_CAP=32768
Environment=OPENCLAW_LOCAL_MODELS=gemma4:e4b,qwen3.5:9b,gemma4:26b
Environment=OPENCLAW_RESTART_MODE=none
Environment=OPENCLAW_RESTART_UNIT=openclaw-gateway.service
Environment="OPENCLAW_RESTART_COMMAND=openclaw gateway restart"
ExecStart=/usr/local/bin/openclaw-session-guard
UNIT

cat > "$TIMER_DST" <<'UNIT'
[Unit]
Description=Run OpenClaw session guard every 10 minutes

[Timer]
OnBootSec=2min
OnUnitActiveSec=10min
AccuracySec=1min
Unit=openclaw-session-guard.service
Persistent=true

[Install]
WantedBy=timers.target
UNIT

systemctl daemon-reload
systemctl enable --now openclaw-session-guard.timer
systemctl restart openclaw-session-guard.service

echo
echo "[INSTALL] Installed: $SCRIPT_DST"
echo "[INSTALL] Service:   $SERVICE_DST"
echo "[INSTALL] Timer:     $TIMER_DST"
echo
systemctl status openclaw-session-guard.service --no-pager -l || true
echo
systemctl status openclaw-session-guard.timer --no-pager -l || true
