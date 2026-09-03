#!/bin/bash

# Get the absolute path of the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

. "$SCRIPT_DIR/functions.sh"

DP_OUTPUTS=$(get_dp_inputs)
HDMI_OUTPUTS=$(get_hdmi_inputs)

# 2. Add HDMI devices to the 'Disable' list
if [ -n "$HDMI_OUTPUTS" ]; then
    for hdmi in $(echo "$HDMI_OUTPUTS" | jq -r '.[] | select(.enabled == false) | .name'); do
        echo "Executing: kscreen-doctor output.$hdmi.enable"
        kscreen-doctor output.$hdmi.enable
    done
else
    echo "No HDMI devices detected."
fi

# 3. Add DisplayPort monitors to the 'Enable' list
if [ -n "$DP_OUTPUTS" ]; then
    for dp in $(echo "$DP_OUTPUTS" | jq -r '.[] | select(.enabled == true) | .name'); do
        echo "Executing: kscreen-doctor output.$dp.disable"
        kscreen-doctor output.$dp.disable
    done
else
    echo "No DisplayPort devices detected."
fi