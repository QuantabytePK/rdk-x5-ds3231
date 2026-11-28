#!/bin/sh
# Install the DS3231 clock service on the RDK X5.
set -e
cd "$(dirname "$0")"
command -v i2cget >/dev/null || sudo apt-get install -y i2c-tools
sudo install -m 755 rdk-x5-ds3231.sh /usr/local/sbin/rdk-x5-ds3231
sudo install -m 644 rdk-x5-ds3231.service rdk-x5-ds3231-save.service rdk-x5-ds3231-save.timer /etc/systemd/system/
sudo systemctl daemon-reload
sudo /usr/local/sbin/rdk-x5-ds3231 check
sudo systemctl enable --now rdk-x5-ds3231.service rdk-x5-ds3231-save.timer
echo "Installed. The clock now reads: $(sudo hwclock -f /dev/$(ls /sys/bus/i2c/devices/5-0068/rtc) -r 2>/dev/null)"
