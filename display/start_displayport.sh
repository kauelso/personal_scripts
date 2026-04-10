#!/bin/bash

. . "$HOME/scripts/display/functions.sh"

DP_OUTPUTS=$(get_dp_inputs)
HDMI_OUTPUTS=$(get_hdmi_inputs)

# 2. Add DisplayPort monitors to the 'Enable' list
if [ -n "$DP_OUTPUTS" ]; then
    for dp in $DP_OUTPUTS; do
        echo "Executing: kscreen-doctor output.$dp.enable"
        kscreen-doctor output.$dp.enable
    done
else
    echo "No DisplayPort devices detected."
fi

# 3. Add HDMI devices to the 'Disable' list
if [ -n "$HDMI_OUTPUTS" ]; then
    for hdmi in $HDMI_OUTPUTS; do
        echo "Executing: kscreen-doctor output.$hdmi.disable"
        kscreen-doctor output.$hdmi.disable
    done
else
    echo "No HDMI devices detected."
fi
