#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "Checking system requirements..."
DBX_CONTAINER_MANAGER="podman"

# Check for NVIDIA GPU
# Check if the nvidia kernel driver is loaded and active
if lspci -k | grep -E "VGA|3D" -A 3 | grep -qi "driver in use: nvidia"; then
    USING_NVIDIA="true"
    echo "NVIDIA GPU detected"
else
    USING_NVIDIA="false"
    echo "AMD/INTEL GPU detected"
fi

PACKAGES_TO_INSTALL="podman podman-compose distrobox"

# If we reached here, we need to install something. Detect OS.
if [ ! -f /etc/os-release ]; then
    echo "Error: Cannot detect the operating system. /etc/os-release is missing."
    exit 1
fi

. /etc/os-release
OS=$ID

echo "Detected OS: $OS"
echo "Preparing to install: $PACKAGES_TO_INSTALL"

# Install missing packages using the native package managers
case $OS in
    fedora)
        sudo dnf update -y -q
        sudo dnf install -y -q $PACKAGES_TO_INSTALL
        ;;
    ubuntu|debian)
        sudo apt-get update -y -qq
        sudo apt-get install -y -qq $PACKAGES_TO_INSTALL
        ;;
    arch)
        sudo pacman -Sy --noconfirm $PACKAGES_TO_INSTALL > /dev/null
        ;;
    *)
        echo "Error: Unsupported operating system ($OS)."
        echo "This script only supports Fedora, Debian, Ubuntu, and Arch."
        exit 1
        ;;
esac

echo "---"
echo "Installation complete! Verifying versions:"


podman --version
distrobox --version

# Step 3: Create docker-compose file

if [ ! -f "$HOME/protonvpn.conf"]; then
    echo "Error: VPN .conf file not found. protonvpn.conf is missing on home."
    exit 1
fi

if podman container exists protonvpn; then
    echo "protonvpn already exists, skipping."
else
    echo "Creating pod;"
    podman run -d \
        --name protonvpn \
        --cap-add NET_ADMIN \
        --device /dev/net/tun:/dev/net/tun \
        -e VPN_SERVICE_PROVIDER=custom \
        -e VPN_TYPE=wireguard \
        -v ~/protonvpn.conf:/gluetun/wireguard/wg0.conf:Z \
        --restart unless-stopped \
        docker.io/qmcgaw/gluetun:latest
fi


# Step 4: Enabling discord
CHECK_BOX=$(distrobox list --no-color | awk '{print $3}' | grep -qx "discord-vpn" && echo "true" || echo "false")

if [ "$CHECK_BOX" == "true"]; then
    echo "Discord box already created."
else
    echo "Create discord box."
    if [ "$USING_NVIDIA" == "true" ]; then
        distrobox create --name discord-vpn --nvidia --image fedora --unshare-netns --additional-flags "--network=container:protonvpn"
    else
        distrobox create --name discord-vpn --image fedora --unshare-netns --additional-flags "--network=container:protonvpn"
    fi
fi


distrobox enter discord-vpn -- sudo dnf update -y -q
if [ ! -f discord.rpm ]; then
    distrobox enter discord-vpn -- wget -O discord.rpm "https://discord.com/api/download?platform=linux&format=rpm"
else
    echo "discord.rpm already downloaded, skipping."
fi
if ! distrobox enter discord-vpn -- rpm -q discord &>/dev/null; then
    distrobox enter discord-vpn -- sudo dnf install discord.rpm -y -q
else
    echo "Discord already installed, skipping."
fi

if [ ! -f "$HOME/.local/share/applications/discord-vpn-discord.desktop" ]; then
    distrobox enter discord-vpn -- distrobox-export --app discord
else
    echo "Discord already exported, skipping."
fi
echo "Setup finished; Discord installed as Discord(on discord-vpn);"