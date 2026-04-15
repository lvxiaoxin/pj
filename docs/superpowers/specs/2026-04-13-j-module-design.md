# j — PowerShell Autojump Module Design

**Date:** 2026-04-13

## Overview

A PowerShell module providing `j <query>` for fast directory jumping based on frecency (frequency + recency). Inspired by autojump, with `j` as the primary command. Targets Windows PowerShell / PowerShell 5.1+.

## Module Structure

```
j/
├── j.psd1                  # Module manifest
├── j.psm1                  # Entry point — imports files, installs prompt hook
├── Private/
│   ├── Database.ps1        # Read/write $env:APPDATA\j\db.csv
│   └── Scoring.ps1         # Frecency algorithm
└── Public/
    ├── Invoke-J.ps1        # The `j` command (aliased to `j`)
    └── Add-JLocation.ps1   # Records current directory (called by hook)
```

## Database

- **Location:** `$env:APPDATA\j\db.csv`
- **Format:** CSV with columns `Path`, `Count`, `LastAccessed` (Unix timestamp)
- **Pruning:** entries older than 90 days removed on module load; max 1000 entries

## Frecency Scoring

Score computed at query time: `score = Count * time_weight(LastAccessed)`

| Last accessed   | Multiplier |
|-----------------|------------|
| Within 1 hour   | 4×         |
| Within 1 day    | 2×         |
| Within 1 week   | 1×         |
| Within 1 month  | 0.5×       |
| Older           | 0.25×      |

## Matching

- Case-insensitive substring match on full path
- Multiple words ANDed: `j user code` matches paths containing both "user" and "code"
- Tie-break: higher Count, then more recent LastAccessed
- If best match is current directory, jump to second-best

## Commands (v1)

- **`j`** — jump to highest-scored directory overall
- **`j <query...>`** — jump to best frecency match for query

## Planned (v2+)

- `jc` — jump to child of current directory
- `jo` — jump and open in Explorer
- `jco` — child + open

## Prompt Hook

Wraps the existing `prompt` function on module import. Tracks `$PWD` changes and calls `Add-JLocation` silently. Compatible with oh-my-posh, Starship, plain PS prompt.

## Installation

Add to `$PROFILE`:
```powershell
Import-Module j
```
