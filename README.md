# Dev AI Agent Setup (Pi Coding Agent + Deep Wiki)

Quickstart PowerShell bootstrapper for installing and configuring the **Pi Coding Agent**, custom or commercial AI model endpoints, and the **Deep Wiki** documentation skill on Windows.

---

## What This Sets Up

| Component | Purpose |
|---|---|
| **Pi Coding Agent** | Local terminal coding agent that reads repositories, edits code, and executes local developer tools. |
| **Session-Only API Key** | Prompts for your API key and stores it only in memory (`$env:API_KEY`) for the active terminal session—never written to disk. |
| **`models.json` & `settings.json`** | Deploys `template-models.json` and `template-settings.json` (if present) into `$HOME\.pi\agent\`. |
| **Deep Wiki Skill** | Clones the Deep Wiki skill into `$HOME\.pi\agent\skills\deep-wiki` for architecture diagrams, codebase research, and wiki generation. |

---

## Prerequisites

1. **Windows PowerShell 5.1 or PowerShell 7+** with internet access to `pi.dev`, `github.com`, and your AI model provider.
2. **Git** installed and available in `PATH`.
3. **An API Key** for your configured AI gateway or commercial provider.

---

## Configuration Templates (`template-models.json` & `template-settings.json`)

To keep internal endpoints and model lists out of source control, `template-models.json` and `template-settings.json` are gitignored. Before running the setup script, choose one of the following:

### Option A: Team / Custom Gateway Setup
If your team distributed pre-configured `template-models.json` and `template-settings.json` files, drop them directly into the root of this repository before running the script.

### Option B: Customizing From the Examples
Copy the included example files and update them with your provider's `baseUrl` and model IDs:
```powershell
Copy-Item .\example-models.json .\template-models.json
Copy-Item .\example-settings.json .\template-settings.json
```
Edit `template-models.json` and `template-settings.json` to match your endpoint and desired default model.

*(Note: If you are using a standard commercial provider built into Pi, you can also authenticate directly inside Pi using `/login` and select a model with `/model`.)*

---

## Quickstart (First-Time Setup)

1. **Clone this repository:**
   ```powershell
   git clone <THIS_REPO_URL> Dev-AIAgent
   cd Dev-AIAgent
   ```

2. **Place or create your `template-models.json` and `template-settings.json`** in the repo folder (see above).

3. **Run the setup script:**
   ```powershell
   .\Coding-Agent-Setup.ps1
   ```
   > **Execution Policy blocked?** Allow scripts for the current terminal session first, then run the script:
   > ```powershell
   > Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   > .\Coding-Agent-Setup.ps1
   > ```

   The script will:
   - Install Pi Coding Agent (if not already installed) and add `$HOME\.pi\agent\bin` to your session and permanent user `PATH`.
   - Prompt for your API key and load it into `$env:API_KEY` for the current terminal session only (**never written to disk**).
   - Copy `template-models.json` and `template-settings.json` into `$HOME\.pi\agent\` (if present).
   - Prompt for `git config --global user.name` and `user.email` (only if not already set) and enable `core.longpaths true`.
   - Clone the **Deep Wiki** skill into `$HOME\.pi\agent\skills\deep-wiki`.

4. **Move into a repository and launch Pi:**
   ```powershell
   cd <PATH_TO_YOUR_REPO>
   pi
   ```

---

## Daily Startup

- **On a fresh / non-persistent VM:** Re-run `.\Coding-Agent-Setup.ps1`, then `cd` to your repo and run `pi`.
- **In a new PowerShell window on the same machine:** Pi and your config files are already installed, so you only need to set `$env:API_KEY` for the new session (or simply re-run `.\Coding-Agent-Setup.ps1`):
  ```powershell
  $env:API_KEY = (Read-Host "API key" -MaskInput).Trim()
  cd <PATH_TO_YOUR_REPO>
  pi
  ```

---

## Using Pi & Deep Wiki

Once inside Pi:

| Command | Action |
|---|---|
| `/model` | Switch between configured models. |
| `/login` | Authenticate with built-in commercial providers (optional). |
| `/skill:deep-wiki` | Run source-grounded codebase research and documentation generation. |

---

## Repository Contents

```text
Dev-AIAgent/
├─ Coding-Agent-Setup.ps1   # Main setup script
├─ example-models.json      # Example custom provider configuration (copy to template-models.json)
├─ example-settings.json    # Example agent settings (copy to template-settings.json)
├─ prompts/                 # Reusable prompt templates
└─ README.md                # Public setup guide
```

---

## Security Notes

- **API keys are session-only:** `$env:API_KEY` lives only in the current PowerShell process. `models.json` references `"$API_KEY"` and never stores the key on disk.
- **Project trust prompt:** `example-settings.json` sets `"defaultProjectTrust": "ask"` so Pi prompts before trusting new project directories.
