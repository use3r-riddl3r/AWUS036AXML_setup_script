#!/bin/bash
# Small script for Alfa AWUS036AXM & AWUS036AXML on Linux
set -e

# Colors
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m' # reset

info()  { echo -e "${CYAN}${BOLD}[➜]${NC} $1"; }
ok()    { echo -e "${GREEN}${BOLD}[✔]${NC} $1"; }
warn()  { echo -e "${YELLOW}${BOLD}[!]${NC} $1"; }

echo -e "${CYAN}${BOLD}"
cat << "EOF"
    ___    __    ______ ___       __  __________  ____  _____
   /   |  / /   / ____//   |     /  |/  /_  __/ / __ \ |__  /
  / /| | / /   / /_   / /| |    / /|_/ / / /   /_/ / /  /_ < 
 / ___ |/ /___/ __/  / ___ |   / /  / / / /   / __ /  ___/ / 
/_/  |_/_____/_/    /_/  |_|  /_/  /_/ /_/   /_/ |_| /____/  
        AWUS036AXM / AXML driver setup (MT7921u)
EOF
echo -e "${NC}"

info "Updating system..."
sudo apt update && sudo apt full-upgrade -y
ok "System updated"

info "Installing prerequisites..."
sudo apt install -y linux-headers-$(uname -r) build-essential dkms git wget
ok "Prerequisites installed"

info "Setting up Mediatek firmware..."
sudo rm -rf /lib/firmware/mediatek/*   #check not nuking other MT firmware
sudo mkdir -p /lib/firmware/mediatek
sudo wget -qO /lib/firmware/mediatek/WIFI_RAM_CODE_MT7961_1.bin \
  https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/mediatek/WIFI_RAM_CODE_MT7961_1.bin
sudo wget -qO /lib/firmware/mediatek/WIFI_MT7961_patch_mcu_1_2_hdr.bin \
  https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/mediatek/WIFI_MT7961_patch_mcu_1_2_hdr.bin
sudo chmod 644 /lib/firmware/mediatek/WIFI_*.bin
ok "Firmware installed"

info "Blacklisting Bluetooth submodules (mt7921u has built-in BT)..."
echo -e "blacklist btmtk\nblacklist btusb\nblacklist btrtl" | sudo tee /etc/modprobe.d/blacklist-mt7921u-bt.conf > /dev/null
ok "Bluetooth modules blacklisted"

ok "Driver installation complete."
warn "A reboot is required."
read -p "$(echo -e "${BOLD}Reboot now? [Y/n]: ${NC}")" REBOOT
if [[ $REBOOT =~ ^([Yy]|)$ ]]; then
  info "Rebooting..."
  sudo reboot
else
  warn "Please reboot manually before using the adapter."
fi