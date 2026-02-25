#!/usr/bin/env bash
set -euo pipefail

WAYBAR_CONFIG="$HOME/.config/waybar/config.jsonc"
WAYBAR_STYLE="$HOME/.config/waybar/style.css"
SCRIPTS_DIR="$HOME/.config/waybar/scripts"
SCRIPT_SRC="$(cd "$(dirname "$0")" && pwd)/next-meeting.sh"

# Check dependencies
if ! command -v gcalcli &>/dev/null; then
  echo "gcalcli not found. Installing..."
  if command -v yay &>/dev/null; then
    yay -S --noconfirm gcalcli
  elif command -v pacman &>/dev/null; then
    sudo pacman -S --noconfirm gcalcli
  elif command -v pip &>/dev/null; then
    pip install gcalcli
  else
    echo "Error: cannot install gcalcli. Install it manually and re-run."
    exit 1
  fi
fi

# Install script
mkdir -p "$SCRIPTS_DIR"
cp "$SCRIPT_SRC" "$SCRIPTS_DIR/next-meeting.sh"
chmod +x "$SCRIPTS_DIR/next-meeting.sh"
echo "Installed next-meeting.sh to $SCRIPTS_DIR"

# Add waybar module definition if not present
if ! grep -q '"custom/meeting"' "$WAYBAR_CONFIG" 2>/dev/null; then
  # Insert module definition before "cpu" block
  sed -i '/"cpu": {/i\
  "custom/meeting": {\
    "format": "{}",\
    "exec": "~/.config/waybar/scripts/next-meeting.sh",\
    "interval": 60,\
    "return-type": "json",\
    "tooltip": true\
  },\
' "$WAYBAR_CONFIG"
  echo "Added custom/meeting module definition"
else
  echo "custom/meeting module definition already exists, skipping"
fi

# Add to modules-right if not present
if ! grep -q '"custom/meeting"' <(grep 'modules-right\|modules-center\|modules-left' "$WAYBAR_CONFIG"); then
  sed -i 's/"modules-right": \[/"modules-right": [\n    "custom\/meeting",/' "$WAYBAR_CONFIG"
  echo "Added custom/meeting to modules-right"
else
  echo "custom/meeting already in module bar, skipping"
fi

# Add styling if not present
if ! grep -q '#custom-meeting' "$WAYBAR_STYLE" 2>/dev/null; then
  cat >> "$WAYBAR_STYLE" <<'CSS'

#custom-meeting {
  margin-left: 8px;
  margin-right: 16px;
}

#custom-meeting.soon {
  color: @color1;
}
CSS
  echo "Added styling to $WAYBAR_STYLE"
else
  echo "Styling already exists, skipping"
fi

# Restart waybar
if command -v omarchy-restart-waybar &>/dev/null; then
  omarchy-restart-waybar
  echo "Waybar restarted"
else
  killall -SIGUSR2 waybar 2>/dev/null || true
  echo "Sent reload signal to waybar"
fi

echo ""
echo "Done! Run 'gcalcli' once to authenticate if you haven't already."
