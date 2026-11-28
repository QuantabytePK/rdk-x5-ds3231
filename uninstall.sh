#!/bin/sh
sudo systemctl disable --now rdk-x5-ds3231-save.timer rdk-x5-ds3231.service 2>/dev/null || true
sudo rm -f /usr/local/sbin/rdk-x5-ds3231 /etc/systemd/system/rdk-x5-ds3231.service /etc/systemd/system/rdk-x5-ds3231-save.service /etc/systemd/system/rdk-x5-ds3231-save.timer
sudo systemctl daemon-reload
echo "Removed."
