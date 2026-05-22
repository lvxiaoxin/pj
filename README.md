# PowerShell-AutoJump

[![PowerShell 5.1+](https://img.shields.io/badge/PowerShell-5.1%2B-blue.svg)](https://github.com/PowerShell/PowerShell)
[![License: Unlicense](https://img.shields.io/badge/License-Unlicense-lightgrey.svg)](LICENSE)

> A fast, frecency-based directory navigator for PowerShell — inspired by [autojump](https://github.com/wting/autojump).

Jump to frequently and recently visited directories with a single `j` command. No configuration needed — it learns as you go.

## How It Works

PowerShell-AutoJump tracks every directory you visit and scores them using **frecency** (frequency + recency). The more often and the more recently you visit a directory, the higher it ranks.

```powershell
# Navigate around normally — PowerShell-AutoJump learns as you go
cd C:\Users\you\Code\myproject
cd C:\Users\you\Documents
cd C:\Windows\System32

# Jump by partial name from anywhere
j myproject     # → C:\Users\you\Code\myproject
j doc           # → C:\Users\you\Documents
j sys           # → C:\Windows\System32

# Multiple words narrow the match
j code my       # → C:\Users\you\Code\myproject

# No argument = jump to your highest-scored directory overall
j
```

## Commands

| Command | Description |
|---------|-------------|
| `j [query...]` | Jump to the best frecency match across all history |
| `jc [query...]` | Jump to a matching child of the **current** directory |
| `jo [query...]` | Jump and **open in Explorer** |
| `jco [query...]` | Jump to a matching child and **open in Explorer** |

```powershell
jc src          # jump into a src/ subfolder of where you are now
jo myproject    # open C:\Users\you\Code\myproject in Explorer
jco tests       # open a tests/ subfolder of current dir in Explorer
```

## Installation

Install with one PowerShell command:

```powershell
irm https://raw.githubusercontent.com/lvxiaoxin/PowerShell-AutoJump/main/install.ps1 | iex
```

The installer downloads the module from GitHub, installs it into your current user's PowerShell module directory, adds `Import-Module pj` to your PowerShell profile, and imports it for the current session.

Run the command from the PowerShell you normally use. Windows PowerShell 5.1 and PowerShell 7 use different module and profile directories.

It does **not** add anything to Windows `PATH`. PowerShell modules are discovered through `PSModulePath`, and commands like `j`, `jc`, `jo`, and `jco` become available after the module is imported.

### All users

To install for all Windows users, run PowerShell as Administrator and use:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/lvxiaoxin/PowerShell-AutoJump/main/install.ps1))) -Scope AllUsers
```

### Manual install

Clone the repo into your PowerShell modules directory. The folder name must match the module name (`pj`):

```powershell
# PowerShell 7+ (pwsh)
git clone https://github.com/lvxiaoxin/PowerShell-AutoJump.git "$HOME\Documents\PowerShell\Modules\pj"

# Windows PowerShell 5.1
git clone https://github.com/lvxiaoxin/PowerShell-AutoJump.git "$HOME\Documents\WindowsPowerShell\Modules\pj"
```

> **Tip:** Not sure which modules directory to use? Run `$env:PSModulePath -split ';'` to list them all.

Then add the following line to your PowerShell profile so the module loads automatically on every session:


```powershell
Import-Module pj
```

To open your profile for editing:

```powershell
if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force }
notepad $PROFILE
```

### Verify

Restart your terminal and confirm everything is working:

```powershell
Get-Module pj       # should list the module
j                   # should run without errors
```

> **Note:** PowerShell-AutoJump works with any prompt — oh-my-posh, Starship, or the default PS prompt. It captures your existing prompt's `ScriptBlock` at import time and chains into it non-destructively.

## Frecency Scoring

Scores are computed at query time using visit count weighted by recency:

| Last Visited | Multiplier |
|---|---|
| < 1 hour | ×4 |
| < 1 day | ×2 |
| < 1 week | ×1 |
| < 1 month | ×0.5 |
| Older | ×0.25 |

**Score** = `visit_count × time_multiplier`

## Data Storage

Jump history is stored at `$env:APPDATA\j\db.csv`. Entries older than 90 days are pruned automatically on module load. The file is plain CSV — easy to inspect, edit, or back up.

## Requirements

- **PowerShell** 5.1 or later
- **Windows** (uses `$env:APPDATA` for database storage)

## License

[The Unlicense](LICENSE) — public domain.
