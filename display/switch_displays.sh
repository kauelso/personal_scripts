#!/bin/bash

. "$HOME/scripts/display/functions.sh"

HDMI_SCRIPT="$HOME/scripts/display/start_hdmi.sh"
DP_SCRIPT="$HOME/scripts/display/start_displayport.sh"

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