#!/bin/bash

# Get the absolute path of the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

. "$SCRIPT_DIR/functions.sh"

HDMI_SCRIPT="$SCRIPT_DIR/start_hdmi.sh"
DP_SCRIPT="$SCRIPT_DIR/start_displayport.sh"

# 2. Check if HDMI is currently enabled
# We look for an HDMI output that reports "enabled: true"
HDMI_ACTIVE=$(is_hdmi_enabled)

if [ "$HDMI_ACTIVE" == "true" ]; then
    echo "HDMI is currently ON. Running DisplayPort script..."
    bash "$DP_SCRIPT"
else
    echo "HDMI is currently OFF. Running HDMI script..."
    bash "$HDMI_SCRIPT"
fi