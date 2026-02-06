#!/bin/bash
# OpenClaw Security Agent Installer

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/.openclaw/scripts"
PLIST_DIR="$HOME/Library/LaunchAgents"
PLIST_NAME="ai.openclaw.security-agent.plist"

echo "🔒 OpenClaw Security Agent Installer"
echo "======================================"
echo ""

# Create directories
mkdir -p "$INSTALL_DIR"
mkdir -p "$HOME/.openclaw/logs"

# Copy script
if [[ -f "$SCRIPT_DIR/security-agent.sh" ]]; then
    cp "$SCRIPT_DIR/security-agent.sh" "$INSTALL_DIR/security-agent.sh"
else
    # Download from GitHub if running via curl
    echo "📥 Downloading security-agent.sh..."
    curl -fsSL "https://raw.githubusercontent.com/ralphcoscob/openclaw-security-agent/main/security-agent.sh" \
        -o "$INSTALL_DIR/security-agent.sh"
fi

chmod +x "$INSTALL_DIR/security-agent.sh"
echo "✅ Installed to $INSTALL_DIR/security-agent.sh"

# Create LaunchAgent for daily scheduling (macOS)
if [[ "$(uname)" == "Darwin" ]]; then
    mkdir -p "$PLIST_DIR"

    cat > "$PLIST_DIR/$PLIST_NAME" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>ai.openclaw.security-agent</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>$INSTALL_DIR/security-agent.sh</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>9</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>$HOME/.openclaw/logs/security-agent-stdout.log</string>
    <key>StandardErrorPath</key>
    <string>$HOME/.openclaw/logs/security-agent-stderr.log</string>
    <key>EnvironmentVariables</key>
    <dict>
        <key>PATH</key>
        <string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string>
    </dict>
</dict>
</plist>
EOF

    # Load the agent
    launchctl unload "$PLIST_DIR/$PLIST_NAME" 2>/dev/null || true
    launchctl load "$PLIST_DIR/$PLIST_NAME"

    echo "✅ Scheduled daily scan at 9:00 AM"
    echo "   LaunchAgent: $PLIST_DIR/$PLIST_NAME"
fi

# Create cron job for Linux
if [[ "$(uname)" == "Linux" ]]; then
    CRON_LINE="0 9 * * * $INSTALL_DIR/security-agent.sh >> $HOME/.openclaw/logs/security-cron.log 2>&1"

    # Add to crontab if not already present
    if ! crontab -l 2>/dev/null | grep -q "security-agent.sh"; then
        (crontab -l 2>/dev/null; echo "$CRON_LINE") | crontab -
        echo "✅ Scheduled daily scan at 9:00 AM via cron"
    else
        echo "ℹ️  Cron job already exists"
    fi
fi

echo ""
echo "🎉 Installation complete!"
echo ""
echo "Commands:"
echo "  Run now:     $INSTALL_DIR/security-agent.sh"
echo "  View logs:   cat ~/.openclaw/logs/security-\$(date +%Y-%m-%d).log"
echo "  JSON output: $INSTALL_DIR/security-agent.sh -f json"
echo ""
