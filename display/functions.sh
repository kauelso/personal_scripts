get_hdmi_inputs (){
    echo $(kscreen-doctor --json | jq '[.outputs[] | select(.name | startswith("HDMI")) | {name: .name, enabled: .enabled}]')
}

get_dp_inputs (){
    echo $(kscreen-doctor --json | jq '[.outputs[] | select(.name | startswith("DP")) | {name: .name, enabled: .enabled}]')
}

is_hdmi_enabled (){
    local is_enabled
    local devices

    is_enabled=false
    devices=$(get_hdmi_inputs)

    if echo "$devices" | grep -q -E "\"enabled\":( )*true"; then
        is_enabled=true
    fi

    echo "$is_enabled"
}

is_dp_enabled (){
    local is_enabled
    local devices

    is_enabled=false
    devices=$(get_dp_inputs)

    if echo "$devices" | grep -q -E "\"enabled\":( )*true"; then
        is_enabled=true
    fi

    echo "$is_enabled"
}

get_dp_inputs