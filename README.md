# pj

An autojump-inspired directory navigator for PowerShell. Navigate your filesystem faster by jumping to frequently and recently visited directories with a single `j` command.

## How It Works

`pj` tracks every directory you visit and scores them using **frecency** — a combination of frequency and recency. The more often and the more recently you've visited a directory, the higher it scores. Type `j` with a partial name and you'll land in the right place.

```powershell
# Navigate around normally...
cd C:\Users\you\Code\myproject
cd C:\Users\you\Documents
cd C:\Windows\System32

# Now jump by partial name
j myproject     # → C:\Users\you\Code\myproject
j doc           # → C:\Users\you\Documents
j sys           # → C:\Windows\System32

# Multiple words narrow the match
j code my       # → C:\Users\you\Code\myproject

# No argument = jump to your highest-scored directory
j
```

## Installation

### From PowerShell Gallery (recommended)

```powershell
Install-Module pj -Scope CurrentUser
```

### Manual

1. Copy the `j/` folder to a PowerShell module directory:
   ```
   $env:USERPROFILE\Documents\PowerShell\Modules\j\
   ```
2. Add to your `$PROFILE`:
   ```powershell
   Import-Module j
   ```

## Requirements

- PowerShell 5.1 or later
- Windows (uses `$env:APPDATA` for database storage)

## Database

Jump history is stored at `$env:APPDATA\j\db.csv`. Entries older than 90 days are pruned automatically. The database is plain CSV — easy to inspect or edit manually.

## Frecency Scoring

| Last visited    | Score multiplier |
|-----------------|-----------------|
| Within 1 hour   | 4×              |
| Within 1 day    | 2×              |
| Within 1 week   | 1×              |
| Within 1 month  | 0.5×            |
| Older           | 0.25×           |

## Roadmap

- [x] `j <query>` — jump to best frecency match
- [ ] `jc <query>` — jump to a child of the current directory
- [ ] `jo <query>` — jump and open in Explorer
- [ ] `jco <query>` — jump to child and open in Explorer

## License

[The Unlicense](LICENSE) — public domain.
