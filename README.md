# OpenClaw Security Agent

A comprehensive daily security scanner for OpenClaw installations. Protects against malicious skills from the [ClawHavoc campaign](https://www.koi.ai/blog/clawhavoc-341-malicious-clawedbot-skills-found-by-the-bot-they-were-targeting) and other threats.

## What It Scans

| Check | Description |
|-------|-------------|
| **🔍 Skill Security** | Validates all installed skills against [Clawdex API](https://clawdex.koi.security) |
| **📦 Version Check** | Alerts when OpenClaw updates are available |
| **🧩 Plugin Integrity** | Detects unauthorized marketplaces and local modifications |
| **🦞 Third-Party Skills** | Scans ClawHub-installed skills for malware |
| **🔎 Suspicious Files** | Finds ZIP files, glot.io links, base64 commands |
| **🖥️ System Security** | Checks Tailscale, SSH config, SIP status |
| **🦞 Daemon Health** | Monitors OpenClaw daemon and channel connections |

## Quick Install

```bash
# One-liner install with daily scheduling
curl -fsSL https://raw.githubusercontent.com/ralphcoscob/openclaw-security-agent/main/install.sh | bash
```

## Manual Install

```bash
# Clone
git clone https://github.com/ralphcoscob/openclaw-security-agent.git
cd openclaw-security-agent

# Install
./install.sh

# Or just copy the script
cp security-agent.sh ~/.openclaw/scripts/
chmod +x ~/.openclaw/scripts/security-agent.sh
```

## Usage

```bash
# Full scan (default)
./security-agent.sh

# Quick skills-only scan
./security-agent.sh --skills-only

# JSON output (for automation)
./security-agent.sh -f json

# Markdown report
./security-agent.sh -f markdown -o report.md

# Quiet mode (logs only, no terminal output)
./security-agent.sh -q

# Disable notifications
./security-agent.sh --no-notify
```

## Options

| Flag | Description |
|------|-------------|
| `-h, --help` | Show help |
| `-v, --version` | Show version |
| `-q, --quiet` | Suppress terminal output |
| `-f, --format FORMAT` | Output: `text`, `json`, `markdown` |
| `-o, --output FILE` | Write to file |
| `--no-notify` | Disable macOS notifications |
| `--skills-only` | Only scan skills |

## Scheduled Scanning

The installer sets up a daily scan at 9 AM via launchd:

```bash
# Check if scheduled
launchctl list | grep security-agent

# View logs
cat ~/.openclaw/logs/security-$(date +%Y-%m-%d).log

# Manual trigger
launchctl start ai.openclaw.security-agent
```

## Output Formats

### Text (default)
Human-readable terminal output with emoji indicators.

### JSON
```json
{
  "version": {"current": "2026.2.3", "latest": "2026.2.3", "status": "up-to-date"},
  "skills": {"total": 20, "benign": 20, "malicious": 0, "unknown": 0},
  "summary": {"issues": 0, "start": "2026-02-05T18:00:00", "end": "2026-02-05T18:00:15"}
}
```

### Markdown
Full report suitable for sharing or documentation.

## Clawdex Integration

This agent uses the [Clawdex API](https://clawdex.koi.security) to check skill safety:

| Verdict | Action |
|---------|--------|
| `benign` | ✅ Safe |
| `malicious` | 🚫 Alert + block |
| `unknown` | ⚠️ Warning |

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `OPENCLAW_BIN` | auto-detect | Path to openclaw binary |
| `OPENCLAW_LOG_DIR` | `~/.openclaw/logs` | Log directory |
| `OUTPUT_FORMAT` | `text` | Default output format |

## Indicators of Compromise (IoC)

Based on the ClawHavoc research, the agent detects:

- 🔗 Links to `glot.io` (external script hosting)
- 🔐 Password-protected ZIP files
- 🔣 Base64-encoded shell commands
- 📦 Unauthorized skill marketplaces
- 🔧 Modified official plugins

## Uninstall

```bash
# Remove scheduled task
launchctl unload ~/Library/LaunchAgents/ai.openclaw.security-agent.plist
rm ~/Library/LaunchAgents/ai.openclaw.security-agent.plist

# Remove script
rm -rf ~/.openclaw/scripts/security-agent.sh
```

## License

MIT

## Credits

- [Clawdex](https://clawdex.koi.security) by KOI Security
- [ClawHavoc Research](https://www.koi.ai/blog/clawhavoc-341-malicious-clawedbot-skills-found-by-the-bot-they-were-targeting)
