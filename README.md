# pj

An autojump-inspired directory navigator for PowerShell. Navigate your filesystem faster by jumping to frequently and recently visited directories with a single `j` command.

## How It Works

`pj` tracks every directory you visit and scores them using **frecency** — a combination of frequency and recency. The more often and the more recently you've visited a directory, the higher it scores. Type `j` with a partial name and you'll land in the right place.

```powershell
# Navigate around normally — pj learns as you go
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
| `jo [query...]` | Jump match and **open in Explorer** |
| `jco [query...]` | Jump to a matching child and **open in Explorer** |

```powershell
jc src          # jump into a src/ subfolder of where you are now
jo myproject    # open C:\Users\you\Code\myproject in Explorer
jco tests       # open a tests/ subfolder of current dir in Explorer
```

## Installation

### Step 1 — Clone the repo into your modules directory

PowerShell requires the module folder name to match the module name (`pj`), so clone directly into your modules directory:

```powershell
# PowerShell 7+ (pwsh)
git clone https://github.com/lvxiaoxin/pj.git "$HOME\Documents\PowerShell\Modules\pj"

# Windows PowerShell 5.1
git clone https://github.com/lvxiaoxin/pj.git "$HOME\Documents\WindowsPowerShell\Modules\pj"
```

Not sure which modules directory to use? List them all:

```powershell
$env:PSModulePath -split ';'
```

### Step 2 — Auto-load on every session

Add one line to your PowerShell profile so `pj` loads automatically whenever a new terminal opens:

```powershell
# Create profile if it doesn't exist yet
if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force }

# Open it in Notepad
notepad $PROFILE
```

Add this line and save:

```powershell
Import-Module pj
```

Restart your terminal. The `j`, `jc`, `jo`, and `jco` commands will be available immediately.

> **Tip:** this works with any prompt — oh-my-posh, Starship, or the default PS prompt. `pj` captures your existing prompt's `ScriptBlock` at import time and chains into it non-destructively.

### Verify the installation

Restart your terminal, then:

```powershell
Get-Module pj       # should show the module
j                   # should run without errors
```

## Requirements

- PowerShell 5.1 or later
- Windows (uses `$env:APPDATA` for database storage)

## Database

Jump history is stored at `$env:APPDATA\j\db.csv`. Entries older than 90 days are pruned automatically on module load. The file is plain CSV — easy to inspect, edit, or back up.

## Frecency Scoring

| Last visited    | Score multiplier |
|-----------------|-----------------|
| Within 1 hour   | 4×              |
| Within 1 day    | 2×              |
| Within 1 week   | 1×              |
| Within 1 month  | 0.5×            |
| Older           | 0.25×           |

Score = `visit_count × time_multiplier`. Computed at query time, not stored.

## License

[The Unlicense](LICENSE) — public domain.
