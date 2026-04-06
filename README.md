# Claude Code Usage Status Line (PowerShell)

A PowerShell script to format the Claude CLI status line with progress bars for session (5h) and weekly (7d) usage limits.

![Example Status Line](https://via.placeholder.com/600x40/222/eee?text=5h+[████░░░░░░]+42%+(3h15m)++|++7d+[██░░░░░░░░]+21%+(4d12h))

## Features

- **5h Progress Bar:** Shows current 5-hour window usage and time until reset.
- **7d Progress Bar:** Shows weekly usage and time until reset.
- **Fallback:** Shows context window usage if rate limit data is unavailable.
- **Clean Output:** Uses Unicode block characters for smooth progress bars.

## Installation

### 1. Save the script
Save `usage-status-line.ps1` to your Claude configuration directory for easy access:
`C:\Users\<YourUsername>\.claude\usage-status-line.ps1`

### 2. Configure via settings.json (Recommended)
Open your Claude settings file located at `%USERPROFILE%\.claude\settings.json` and add the following configuration:

```json
{
  "statusLine": {
    "type": "command",
    "command": "powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File C:/Users/<YourUsername>/.claude/usage-status-line.ps1"
  }
}
```
*Note: Ensure you replace `<YourUsername>` with your actual Windows username and use forward slashes `/` in the path.*

### 3. Alternative: Environment Variable
If you prefer not to edit the JSON file, you can set the `CLAUDE_STATUS_LINE_COMMAND` environment variable:

```powershell
[System.Environment]::SetEnvironmentVariable('CLAUDE_STATUS_LINE_COMMAND', "powershell -NoProfile -ExecutionPolicy Bypass -File 'C:\Users\<YourUsername>\.claude\usage-status-line.ps1'", 'User')
```

## How it Works
Claude CLI automatically pipes a JSON payload containing usage statistics to the command specified. This script parses that JSON and prints a formatted string that Claude displays at the bottom of the terminal.
