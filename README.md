<div align="center">

# FreeLLMAPI Connect

**One-click installer that wires [FreeLLMAPI](https://github.com/tashfeenahmed/freellmapi) into [OpenCode](https://opencode.ai) and [DeepSeek Harness](https://github.com/deepseek-ai/DeepSeek-Harness).**

Detects your system language · installs what is missing · no personal data · Windows 10/11

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Windows%2010%2F11-0078D6)](#requirements)

**🌐 Read this guide in your language / Lee esta guía en tu idioma / Читайте руководство на своём языке:**

[![English](https://img.shields.io/badge/English-README.md-blue)](docs/README.en.md)
[![Español](https://img.shields.io/badge/Espa%C3%B1ol-README.es.md-yellow)](docs/README.es.md)
[![Русский](https://img.shields.io/badge/%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9-README.ru.md-red)](docs/README.ru.md)

</div>

---

## What it does

Run `Arrancar-FreeLLMAPI.cmd` (double-click). In about a minute it:

1. **Detects the system language** — Spanish, Russian, or English — and switches the whole interface to it.
2. **Checks and installs, without asking, whatever is missing:** Node.js, pnpm, Git, OpenCode, DeepSeek Harness and the FreeLLMAPI app.
3. **Starts the local FreeLLMAPI server** on `http://127.0.0.1:31415`.
4. **Registers the `freellmapi` provider** in OpenCode and DeepSeek Harness, reading the unified API key from the local FreeLLMAPI database (your key, not anyone else's).
5. **Runs a real request** and tells you whether it worked.

Then pick it in your tools:

| Tool | Provider | Model |
|---|---|---|
| OpenCode | `FreeLLMAPI (gratis)` | `auto` |
| DeepSeek Harness | `FreeLLMAPI (gratis)` | `FreeLLMAPI Auto (rota solo)` |

The router panel lives at **http://127.0.0.1:31415**.

## Requirements

- Windows 10 or 11 (x64)
- Internet connection
- Nothing else — the installer brings Node.js, pnpm, Git, OpenCode, DeepSeek Harness and FreeLLMAPI if they are not already there.

## Quick start

```
1. Download the ZIP from the Releases page, or clone this repository.
2. Unzip it anywhere.
3. Double-click  Arrancar-FreeLLMAPI.cmd
4. Read the summary. Open OpenCode (or DeepSeek Harness) and pick the FreeLLMAPI model.
```

Optional: copy `Start-FreeLLMAPI.vbs` into your Startup folder (`Win+R` → `shell:startup`) so the server comes up by itself when you log in.

## Files

| File | Purpose |
|---|---|
| `Arrancar-FreeLLMAPI.cmd` | **Double-click this.** Launcher (ASCII, sets UTF-8 console). |
| `FreeLLMAPI-Connect.ps1` | The brain: language detection, dependency check, install, wiring, test. |
| `Start-FreeLLMAPI.vbs` | Hidden startup launcher (for `shell:startup`). |
| `LEEME.txt` | Short read-me in ES / RU / EN. |
| `docs/` | Full documentation in English, Spanish and Russian. |

## Documentation

- **English:** [docs/README.en.md](docs/README.en.md)
- **Español:** [docs/README.es.md](docs/README.es.md)
- **Русский:** [docs/README.ru.md](docs/README.ru.md)

## Privacy

This repository contains **no personal data**: no usernames, no machine paths, no API keys. Every path and every key is detected on the machine where the installer runs. The unified key written to OpenCode and DeepSeek Harness is read from *your own* local FreeLLMAPI database.

## Credits and third-party software

FreeLLMAPI Connect only orchestrates other people's work. All credit goes to them:

| Project | What it is | Home / source |
|---|---|---|
| **FreeLLMAPI** | The free model router this tool connects (MIT) | https://github.com/tashfeenahmed/freellmapi |
| **OpenCode** | AI coding agent CLI (SST) | https://opencode.ai · https://github.com/sst/opencode |
| **DeepSeek Harness** | DeepSeek's agent harness (DSH) | https://github.com/deepseek-ai/DeepSeek-Harness |
| **Node.js** | JavaScript runtime | https://nodejs.org · https://github.com/nodejs/node |
| **pnpm** | Fast, disk-space efficient package manager | https://pnpm.io · https://github.com/pnpm/pnpm |
| **Git** | Version control | https://git-scm.com · https://github.com/git/git |
| **Winget** | Windows Package Manager (used to install if present) | https://github.com/microsoft/winget-cli |
| **PowerShell** | Windows shell the installer is written in | https://github.com/PowerShell/PowerShell |

Trademarks and licenses remain with their owners. FreeLLMAPI is MIT-licensed; each tool above has its own license that applies to its use.

## License

MIT — see [LICENSE](LICENSE).
