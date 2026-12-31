# FreeLLMAPI Connect — English Guide

[⬆ Back to top](../README.md) · [Español](README.es.md) · [Русский](README.ru.md)

<div align="center">

# FreeLLMAPI Connect

**One-click installer that wires [FreeLLMAPI](https://github.com/tashfeenahmed/freellmapi) into [OpenCode](https://opencode.ai) and [DeepSeek Harness](https://github.com/deepseek-ai/DeepSeek-Harness).**

</div>

---

## What this is

FreeLLMAPI is a local router that puts many free LLM providers behind one OpenAI-compatible
endpoint (`http://127.0.0.1:31415/v1`). OpenCode and DeepSeek Harness both speak OpenAI's
protocol, so they can use it — **if someone wires the provider in for them.**

That is exactly what this tool does. It is a small Windows installer that:

- **finds** what you already have and **installs** what is missing, without asking;
- **starts** the local FreeLLMAPI server;
- **registers** the `freellmapi` provider inside OpenCode and DeepSeek Harness;
- **verifies** that a real request goes through.

It contains **no personal data**: no usernames, no machine paths, no API keys.

## What gets checked and installed

| # | Dependency | Why | How it is installed if missing | Source |
|---|---|---|---|---|
| 1 | **Node.js** | Runs the FreeLLMAPI server and pnpm | `winget install OpenJS.NodeJS.LTS` | https://nodejs.org |
| 2 | **pnpm** | Installs OpenCode and builds the server | `corepack enable` (ships with Node.js) | https://pnpm.io |
| 3 | **Git** | Clones the FreeLLMAPI repository when needed | `winget install Git.Git` | https://git-scm.com |
| 4 | **OpenCode** | AI coding agent that will use the provider | `pnpm install -g opencode-ai` | https://opencode.ai |
| 5 | **DeepSeek Harness** | Agent harness that will use the provider | winget, then the official installer | https://github.com/deepseek-ai/DeepSeek-Harness |
| 6 | **FreeLLMAPI** | The model router itself | winget, then the GitHub release ZIP, then the repo | https://github.com/tashfeenahmed/freellmapi |

If a tool is already installed, it is left untouched (only checked). The whole run is
idempotent: you can double-click again as often as you like.

## Language

The first line printed shows the detected system language:

- `Idioma del sistema: español` → the whole run speaks Spanish;
- `Язык системы: русский` → the whole run speaks Russian;
- `System language: English` → the whole run speaks English.

Detection uses the Windows UI culture (`Get-UICulture`). Windows "formats and regional
settings" decides what that returns.

## Step by step

1. Download the ZIP from the **Releases** page and unzip it anywhere.
2. Double-click **`Arrancar-FreeLLMAPI.cmd`**.
3. The window shows, section by section:

   ```
   FreeLLMAPI Connect
     System language: English

   == Node.js            [OK] Node.js v22.x
   == pnpm               [OK] pnpm en ...
   == Git                [OK] Git en ...
   == OpenCode           [OK] OpenCode en ...
   == DeepSeek Harness   [OK] DeepSeek Harness en ...
   == FreeLLMAPI         [OK] FreeLLMAPI en ...
   == Port: 31415        [OK] API en http://127.0.0.1:31415/v1
   == Unified key        [OK] Unified key found (...)
   == OpenCode: freellmapi provider      [OK] Provider written to ...
   == DeepSeek Harness: freellmapi route [OK] Route written to ...
   == API test           [OK] API responds: <model> -> 'listo'
   ```

4. When the summary says **FreeLLMAPI is LIVE at http://127.0.0.1:31415/v1**, open your tool:

   - **OpenCode:** pick provider **FreeLLMAPI (gratis)** → model **auto**.
   - **DeepSeek Harness:** pick provider **FreeLLMAPI (gratis)** → model **FreeLLMAPI Auto (rota solo)**.

5. The router panel is at **http://127.0.0.1:31415** (browser).

## Manual controls

| Task | Command |
|---|---|
| Run from a terminal | `powershell -NoProfile -ExecutionPolicy Bypass -File FreeLLMAPI-Connect.ps1` |
| Run without waiting for a key | `powershell -NoProfile -ExecutionPolicy Bypass -File FreeLLMAPI-Connect.ps1 -SinEspera` |
| Auto-start at login | Copy `Start-FreeLLMAPI.vbs` to `Win+R` → `shell:startup` |
| Test the API by hand | `Probar-FreeLLMAPI.mjs` (in the ZIP) or `curl http://127.0.0.1:31415/api/health` |

## Configuration files it touches

| What | Where (on the current user's profile) |
|---|---|
| OpenCode provider `freellmapi` | `%USERPROFILE%\.config\opencode\opencode.json` |
| DeepSeek Harness route `freellmapi` | `%USERPROFILE%\.dsh\profiles\desktop\cordis.patch.yml` |
| DeepSeek Harness credential ref | `%USERPROFILE%\.dsh\.credentials.yaml` → `FREELLMAPI_API_KEY` |

Every file is backed up first as `<file>.bak-freellmapi-<timestamp>`.

The API key is never written by this repository. It is read at run time from the local
FreeLLMAPI database: `%APPDATA%\FreeLLMAPI\freeapi.db`, table `settings`, key `unified_api_key`.

## Frequently asked questions

**I powered off the PC and turned it back on. What do I do?**
The provider settings stay saved. You only need the FreeLLMAPI server running again:
double-click `Arrancar-FreeLLMAPI.cmd`, or let `Start-FreeLLMAPI.vbs` in the Startup folder do it
automatically at login.

**Does it need an OpenAI key?**
No. FreeLLMAPI answers anonymously from the start with a few keyless providers. For real
volume and speed, register free accounts (Google AI Studio, Groq, Cerebras, OpenRouter…) and
paste their keys into the FreeLLMAPI panel → Keys page.

**What does "auto" do?**
It is FreeLLMAPI's router model. It picks an available model/providerey and fails over to the
next one when one is rate-limited or down — that is the automatic rotation.

**Is the "10.1 billion tokens per month" number real?**
That is FreeLLMAPI's own marketing claim, not verified by this project. It is only reached by
stacking all 87 free provider accounts.

**Why is the desktop `.exe` not used?**
It is an Electron tray app and may not leave a headless server process running. This tool
starts the compiled server (`server/dist/index.js`) or clones and builds the repository when
needed, which is what actually serves `/v1`.

## Credits

All third-party work belongs to its authors. See the credits table in the
[top-level README](../README.md#credits-and-third-party-software) and each project's own
license. This repository is MIT-licensed.

## License

MIT — see [LICENSE](../LICENSE).
