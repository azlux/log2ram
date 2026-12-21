#!/usr/bin/env bash

set -euo pipefail

if [[ "$(id -u)" -ne 0 ]]; then
    echo "You need to be ROOT (sudo can be used)"
    exit 1
fi

if dpkg -l log2ram 2>/dev/null; then
    echo "Please run: apt remove log2ram"
    exit 1
fi

echo "Not apt installed. Remove will continue with this script..."

systemctl stop log2ram.service log2ram-daily.timer || true

# This gets removed below. While mounted it holds the logs on the disk.
if findmnt --mountpoint /var/hdd.log >/dev/null; then
    echo "ERROR: /var/hdd.log is still mounted, log2ram did not stop. Nothing was removed."
    exit 1
fi

systemctl disable log2ram.service log2ram-daily.timer || true

rm -rf /etc/systemd/system/log2ram*
rm -f /usr/local/bin/log2ram
rm -f /etc/log2ram.conf
rm -f /etc/logrotate.d/log2ram

if [[ -d /var/hdd.log ]]; then
    rm -rf /var/hdd.log
fi

echo "Log2Ram is uninstalled, removing the uninstaller in progress"
rm -f /usr/local/bin/uninstall-log2ram.sh
echo "##### Reboot isn't needed #####"
