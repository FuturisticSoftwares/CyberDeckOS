#!/usr/bin/env bash
# CyberDeckOS v1.0 — On-Demand Local-First Ollama Installer (Loopback 127.0.0.1 Only)
set -euo pipefail

echo "================================================================"
echo "  CYBERDECK OS // LOCAL-FIRST LLM ENGINE INSTALLER (OLLAMA)"
echo "================================================================"
if command -v ollama >/dev/null 2>&1; then
  echo "[OK] Ollama is already installed: $(ollama --version)"
else
  echo "[INFO] Downloading official Ollama Linux installer..."
  curl -fsSL https://ollama.com/install.sh | sh
fi

echo "[INFO] Ensuring Ollama binds strictly to localhost (127.0.0.1:11434)..."
sudo mkdir -p /etc/systemd/system/ollama.service.d
cat <<'EOF' | sudo tee /etc/systemd/system/ollama.service.d/cyberdeck-localhost.conf >/dev/null
[Service]
Environment="OLLAMA_HOST=127.0.0.1:11434"
EOF
sudo systemctl daemon-reload || true
sudo systemctl enable --now ollama || true

echo "[DONE] Local AI ready! Pull a 4GB-RAM friendly model with:"
echo "       ollama pull qwen2.5:1.5b"
echo "       cyberdeck-ai ask 'List basic Debian 13 ufw firewall commands'"
