# Porting this install

This fork adds one-command bootstrap scripts so the whole workspace —
code, dependencies, and the local model — can be recreated on any
machine directly from this repo.

## Prerequisites

- Python 3.11+
- Git
- [Ollama](https://ollama.com/download) — optional; needed only for the
  local model

## Windows

```powershell
git clone git@github.com:Alkhaitbmohd/odysseus.git
cd odysseus
powershell -ExecutionPolicy Bypass -File .\bootstrap.ps1
```

## Linux

```bash
git clone git@github.com:Alkhaitbmohd/odysseus.git
cd odysseus
./bootstrap.sh
```

Both scripts create the venv, install `requirements.txt`, run first-time
setup (prompts for the admin account when run in a terminal), pull
`llama3.1:8b` through Ollama, and start the server at
<http://127.0.0.1:7000>.

macOS: use `./start-macos.sh` for the app, then `ollama pull llama3.1:8b`.

## Why the model is not stored in the repo

GitHub rejects files over 100 MB and the llama3.1:8b blob is a single
4.9 GB file. Ollama models are content-addressed, so `ollama pull`
retrieves a byte-identical copy of the model on any machine — the
bootstrap scripts do this automatically.
