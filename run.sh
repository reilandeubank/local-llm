#!/usr/bin/env bash
# Launch the local model. Usage:
#   ./run.sh            -> OpenAI-compatible server + web UI on http://127.0.0.1:8080
#   ./run.sh cli        -> interactive chat in the terminal
# Env overrides: MODEL=<path to first .gguf shard>, NCPUMOE=<n>, CTX=<n>
set -euo pipefail
cd "$(dirname "$0")"

MODEL="${MODEL:-models/Qwen4-35B-A3B/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf}"
# Number of layers whose MoE expert weights stay in system RAM (the rest go to VRAM).
# Lower = faster but more VRAM. Tune down until llama.cpp fails to allocate, then back off by 1-2.
NCPUMOE="${NCPUMOE:-14}"
CTX="${CTX:-65536}"

args=(-m "$MODEL" -ngl 999 --n-cpu-moe "$NCPUMOE" -c "$CTX"
      -fa on -ctk q8_0 -ctv q8_0 --jinja -t 8)

# Use tools from PATH when the dev shell is already active (direnv / nix develop); otherwise enter it.
wrap=(); command -v llama-server >/dev/null || wrap=(nix develop --command)

if [[ "${1:-}" == "cli" ]]; then
  exec "${wrap[@]}" llama-cli "${args[@]}"
else
  exec "${wrap[@]}" llama-server "${args[@]}" --host 127.0.0.1 --port 8080
fi
