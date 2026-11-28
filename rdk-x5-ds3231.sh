#!/bin/sh
# rdk-x5-ds3231: DS3231 battery-backed real-time clock on the D-Robotics RDK X5.
# Copyright (C) 2026 QuantaByte Private Limited. GPL-2.0-only.
# https://github.com/QuantabytePK/rdk-x5-ds3231
#
# The RDK X5's own clock has no battery: with no network it boots in the year 2000.
# A DS3231 module on header pins 1 to 9 (the Raspberry Pi RTC layout: I2C5, address 0x68)
# keeps the time. This script registers the chip and moves time between it and the system.
#
#   rdk-x5-ds3231 start   at boot: network time known -> write it to the chip, else set the system from the chip
#   rdk-x5-ds3231 save    write the system time to the chip (timer and shutdown)
#   rdk-x5-ds3231 check   look for the chip and for a pin claimed by other software
BUS=${RTC_BUS:-5}
ADDR=${RTC_ADDR:-0x68}
NODE=/sys/bus/i2c/devices/$BUS-00${ADDR#0x}

check() {
  echo "I2C bus $BUS, address $ADDR"
  # Pin 5 (SCL) is also a GPIO. If a program exported it (a button script, Hobot.GPIO), the bus hangs.
  ctl=$(basename "$(readlink -f /sys/bus/i2c/devices/i2c-$BUS/..)")   # e.g. 341c0000.i2c
  grep -h "$ctl" /sys/kernel/debug/pinctrl/*/pinmux-pins 2>/dev/null | grep -o "gpio:[0-9]*" | while read -r g; do
    echo "PROBLEM: GPIO ${g#gpio:} is claimed on a pin of I2C bus $BUS. Free it: echo ${g#gpio:} | sudo tee /sys/class/gpio/unexport (and stop the program using it)"
  done
  if [ -e "$NODE" ]; then echo "chip registered: $NODE"; fi
  if timeout -s KILL 8 i2cget -y "$BUS" "$ADDR" 0x00 >/dev/null 2>&1 || [ -e "$NODE/rtc" ]; then
    echo "DS3231 answers"
  else
    echo "PROBLEM: no answer at $ADDR on bus $BUS. Check the module sits on pins 1 to 9 (3.3 V on pin 1, never 2 or 4)."
    exit 1
  fi
}

register() {
  modprobe rtc-ds1307
  [ -e "$NODE" ] || echo ds3231 "$ADDR" > /sys/bus/i2c/devices/i2c-$BUS/new_device
  i=0
  while [ $i -lt 20 ]; do
    DEV=$(ls "$NODE/rtc" 2>/dev/null | head -1)
    [ -n "$DEV" ] && return 0
    sleep 0.2; i=$((i + 1))
  done
  echo "no DS3231 at $ADDR on bus $BUS (run: rdk-x5-ds3231 check)" >&2
  exit 1
}

case "$1" in
  check) check ;;
  save) register; hwclock -f /dev/$DEV -w -u ;;
  start|"") register
     if [ "$(timedatectl show -p NTPSynchronized --value 2>/dev/null)" = yes ]; then
       hwclock -f /dev/$DEV -w -u
     else
       hwclock -f /dev/$DEV -s -u && echo "system time set from the DS3231: $(date)"
     fi ;;
  *) echo "usage: rdk-x5-ds3231 [start|save|check]"; exit 2 ;;
esac
