# Alfa AWUS036AXM / AWUS036AXML Linux Driver Setup

A small Bash script that sets up the **MediaTek MT7921AU (mt7921u)** driver and firmware for the **Alfa AWUS036AXM** and **AWUS036AXML** Wi-Fi 6E USB adapters on Debian-based Linux distributions (Debian, Ubuntu, Kali, etc.).

## What it does

1. Updates the system and installs build prerequisites (kernel headers, `dkms`, `build-essential`, etc.)
2. Downloads the latest **MT7961 firmware** blobs directly from the official [linux-firmware](https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git) repository:
   - `WIFI_RAM_CODE_MT7961_1.bin`
   - `WIFI_MT7961_patch_mcu_1_2_hdr.bin`
3. Blacklists the adapter's Bluetooth submodules to prevent conflicts with the Wi-Fi function
4. Prompts for a reboot to load the new firmware

## Requirements

- Debian-based distro with a reasonably recent kernel (**5.18+** recommended — the `mt7921u` driver is in mainline)
- `sudo` privileges
- Internet connection (firmware is fetched from kernel.org)

## Usage

```bash
git clone https://github.com/use3r-riddl3r/AWUS036AXML_setup_script.git
cd AWUS036AXML_setup_script
chmod +x AWUS036AXML_setup_script.sh
./AWUS036AXML_setup_script.sh
```

Reboot when prompted, then plug in the adapter and verify:

```bash
lsusb            # should show the MediaTek MT7921AU device
ip a             # new wlan interface should appear
dmesg | grep mt7921u
```

##  Warnings ; read before running

- **Bluetooth blacklisting:** the script blacklists `btmtk`, `btusb`, and `btrtl`. `btusb` is the *generic* Bluetooth USB driver, so this will disable **all** USB Bluetooth devices on your system. If you need Bluetooth, edit `/etc/modprobe.d/blacklist-mt7921u-bt.conf` after installation and remove the lines you don't want.
- The script performs a full system upgrade as part of setup.
- A **reboot is required** before the adapter will work.

## Troubleshooting

- **Adapter not detected after reboot:** check `dmesg | grep -i mt79` for firmware load errors.
- **Firmware errors:** verify the two `.bin` files exist in `/lib/firmware/mediatek/` and are non-empty.
- **Old kernel:** if your kernel is older than 5.18, upgrade it — the in-kernel `mt7921u` driver may be missing or buggy.

## Undo / Uninstall

```bash
sudo rm /etc/modprobe.d/blacklist-mt7921u-bt.conf   # restore Bluetooth modules
sudo reboot
```

Firmware files in `/lib/firmware/mediatek/` can be left in place or restored by reinstalling the `linux-firmware` package:

```bash
sudo apt install --reinstall linux-firmware
```

## License

MIT — do whatever you want :))
