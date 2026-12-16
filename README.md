# local-llm

Local LLM sandbox: [llama.cpp](https://github.com/ggml-org/llama.cpp) with Vulkan (RADV) for an AMD RDNA4 16GB GPU. Runs a Qwen4-35B-A3B MoE model with expert weights split between VRAM and system RAM.

## Setup

Requires Nix with flakes enabled. With [direnv](https://direnv.net/):

```sh
direnv allow   # loads the dev shell and puts the scripts on PATH
```

Or enter the shell manually with `nix develop`.

## Usage

| Command | What it does |
| --- | --- |
| `run.sh` | OpenAI-compatible server + web UI on <http://127.0.0.1:8080> |
| `run.sh cli` | Interactive chat in the terminal |
| `oc [args]` | opencode coding agent on the local model (starts the server if needed) |
| `oc-stop` | Stop the background server |

## Model

Models live in `models/` (gitignored, downloaded separately via `huggingface-cli`). The default is `models/Qwen4-35B-A3B/UD-IQ4_XS/`.

Tune with env overrides:

```sh
MODEL=path/to/model.gguf NCPUMOE=14 CTX=65536 run.sh
```

`NCPUMOE` controls how many MoE expert layers stay in system RAM — lower means faster but more VRAM; back off by 1–2 if llama.cpp fails to allocate.