#!/usr/bin/env python3
"""
CyberDeckOS PROFESSIONAL v1.0 — Local-First Agentic AI CLI (Ollama Integration)
Runs 100% locally against http://127.0.0.1:11434 with zero cloud API keys required.
Supports 4GB RAM lightweight models (qwen2.5:1.5b, llama3.2:1b, deepseek-coder:1.3b).
"""

from __future__ import annotations

import json
import sys
import urllib.error
import urllib.request

OLLAMA_BASE = "http://127.0.0.1:11434"
DEFAULT_MODEL = "qwen2.5:1.5b"

RECOMMENDED_MODELS = [
    ("qwen2.5:1.5b", "4 GB RAM", "Fast general + Linux/OSINT assistant (~1.0 GB)"),
    ("llama3.2:1b", "4 GB RAM", "Ultra-lightweight Meta Llama 3.2 (~1.3 GB)"),
    ("deepseek-coder:1.3b", "4 GB RAM", "Lightweight Python/Bash/Go coding specialist (~0.8 GB)"),
    ("qwen2.5:7b", "8+ GB RAM", "Advanced reasoning & security analysis (~4.7 GB)"),
]


def http_json(path: str, payload: dict | None = None, timeout: int = 120) -> dict:
    url = f"{OLLAMA_BASE}{path}"
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    req = urllib.request.Request(
        url,
        data=data,
        headers={"Content-Type": "application/json"} if data else {},
        method="POST" if data is not None else "GET",
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read().decode("utf-8"))


def cmd_status() -> int:
    try:
        tags = http_json("/api/tags", timeout=5)
        models = [m.get("name", "unknown") for m in tags.get("models", [])]
        print("[OK] Local Ollama AI Runtime ONLINE at http://127.0.0.1:11434")
        print(f"     Installed Local Models ({len(models)}): {', '.join(models) if models else 'None yet (run: ollama pull qwen2.5:1.5b)'}")
        return 0
    except Exception:
        print("[STANDBY] Local Ollama runtime is not running on 127.0.0.1:11434.")
        print("          Install/start via: sudo /opt/cyberdeck/ai-local/install-ollama-local.sh")
        print("          Recommended 4GB RAM models:")
        for name, ram, desc in RECOMMENDED_MODELS:
            print(f"            - {name:<20} [{ram}]  {desc}")
        return 1


def cmd_ask(prompt: str, model: str) -> int:
    try:
        res = http_json(
            "/api/generate",
            {
                "model": model,
                "prompt": f"You are CyberDeckOS Local AI (Debian 13 KDE defensive security & developer assistant). Be concise and accurate.\n\nUser: {prompt}",
                "stream": False,
            },
        )
        print(res.get("response", "").strip())
        return 0
    except urllib.error.URLError:
        print("[ERROR] Cannot connect to local Ollama daemon on 127.0.0.1:11434. Run 'cyberdeck-ai status'.")
        return 1


def main(argv: list[str]) -> int:
    if len(argv) < 2 or argv[1] in ("-h", "--help", "help"):
        print("CyberDeckOS Local-First Agentic AI CLI v1.0")
        print("Usage:")
        print("  cyberdeck-ai status                  # Check local Ollama runtime & installed models")
        print("  cyberdeck-ai models                  # Show recommended 4GB & 8GB RAM local LLMs")
        print("  cyberdeck-ai ask <prompt>            # Query local LLM (default: qwen2.5:1.5b)")
        print("  cyberdeck-ai ask --model <m> <text>  # Query a specific local model")
        return 0

    sub = argv[1].lower()
    if sub == "status":
        return cmd_status()
    if sub == "models":
        print("Recommended Local-First Models for CyberDeckOS:")
        for name, ram, desc in RECOMMENDED_MODELS:
            print(f"  {name:<22} | {ram:<10} | {desc}")
        return 0
    if sub == "ask":
        model = DEFAULT_MODEL
        args = argv[2:]
        if len(args) >= 2 and args[0] == "--model":
            model = args[1]
            args = args[2:]
        prompt = " ".join(args).strip()
        if not prompt:
            print("[ERROR] Please supply a prompt: cyberdeck-ai ask 'explain ufw status'")
            return 1
        return cmd_ask(prompt, model)

    print(f"[ERROR] Unknown subcommand '{sub}'. Run 'cyberdeck-ai help'.")
    return 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
