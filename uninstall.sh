#!/bin/bash
# Remove everything install.sh added (build packages are left installed).
set -eu
rm -f ~/.config/systemd/user/{wireplumber,pipewire}.service.d/libcamera-imx208.conf
sudo rm -rf /opt/libcamera-imx208
systemctl --user daemon-reload
systemctl --user restart pipewire wireplumber
echo "Removed."
