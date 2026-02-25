#!/usr/bin/env bash
set -euo pipefail

WAYBAR_CONFIG="$HOME/.config/waybar/config.jsonc"
WAYBAR_STYLE="$HOME/.config/waybar/style.css"
SCRIPT="$HOME/.config/waybar/scripts/next-meeting.sh"

# Remove script
rm -f "$SCRIPT"
echo "Removed $SCRIPT"

# Remove module definition from config
sed -i '/"custom\/meeting": {/,/^  },/d' "$WAYBAR_CONFIG"
echo "Removed module definition from config"

# Remove from modules-right
sed -i '/"custom\/meeting",/d' "$WAYBAR_CONFIG"
echo "Removed from modules-right"

# Remove styling
sed -i '/#custom-meeting {/,/^}/d; /#custom-meeting\.soon {/,/^}/d' "$WAYBAR_STYLE"
echo "Removed styling"

# Restart waybar
if command -v omarchy-restart-waybar &>/dev/null; then
  omarchy-restart-waybar
else
  killall -SIGUSR2 waybar 2>/dev/null || true
fi

echo "Done. Waybar restarted."
