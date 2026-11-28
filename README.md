# DS3231 real-time clock on the RDK X5

![DS3231 clock on the RDK X5, made by QuantaByte](docs/og.png)

**Keep the right time on the D-Robotics RDK X5 without internet.** The X5's built-in clock has no battery, so with no network it boots in the year 2000: logs, file dates and TLS certificates all go wrong. A small DS3231 battery clock module fixes that. This repository sets it up as a service (also searched as "RDK X5 RTC", "RDK X5 DS3231", "RDK X5 wrong time").

## What it does

| When | Action |
|---|---|
| Boot, network time not known yet | Sets the system clock from the DS3231 |
| Boot, network time already known | Writes it to the DS3231 |
| Every 6 hours | Saves the network time to the DS3231 |
| Shutdown | Saves the time to the DS3231 |

It finds the chip by its I2C address, so it keeps working when Linux renumbers the clocks (`rtc0` and `rtc1` can swap between boots).

## Wiring

Use a DS3231 module made for the Raspberry Pi: it sits on **header pins 1, 3, 5, 7 and 9**, the same layout as on a Pi.

| DS3231 | RDK X5 pin |
|---|---|
| VCC (3.3 V) | 1 |
| SDA | 3 |
| SCL | 5 |
| (unused) | 7 |
| GND | 9 |

Never put VCC on pin 2 or 4: those are 5 V.

## Install

On the board:

```bash
git clone https://github.com/QuantabytePK/rdk-x5-ds3231.git
cd rdk-x5-ds3231
./install.sh
```

The installer runs a check first and then enables the service.

## Troubleshooting

Run `sudo rdk-x5-ds3231 check`. It looks for the chip and for the most common problem:

**`i2cdetect` hangs, or "controller timed out" in dmesg.** Pin 5 (the clock line) is also a GPIO. If a program has claimed it (a button script, `Hobot.GPIO`, an old project), the I2C bus jams. The check names the GPIO and how to free it; then move that program to another pin.

**The module feels warm.** A DS3231 draws almost nothing. Warm header pins are usually the X5's own heat; a hot module means wrong wiring, so unplug it and check that VCC is on pin 1.

## Tested on

RDK X5 (8 GB), RDK OS 3.5.0 (Ubuntu 22.04, kernel 6.1.83), a Raspberry Pi DS3231 module (5-pin, pins 1 to 9).

## Related

- [rdk-x5-imx708](https://github.com/QuantabytePK/rdk-x5-imx708): Raspberry Pi Camera Module 3 on the RDK X5.
- [rdk-x5-wifi-watchdog](https://github.com/QuantabytePK/rdk-x5-wifi-watchdog): automatic recovery from RDK X5 Wi-Fi hangs.
- [rdk-x5-inmp441](https://github.com/QuantabytePK/rdk-x5-inmp441): an I2S microphone on the RDK X5.

## Author and contact

| | |
|---|---|
| Company | QuantaByte Private Limited ([quantabyte.org](https://quantabyte.org), [github.com/QuantabytePK](https://github.com/QuantabytePK)) |
| Author | Malik Zohaib Mustafa ([@zohaibcodes9642](https://github.com/zohaibcodes9642), [LinkedIn](https://www.linkedin.com/in/malikzohaibmustafa)) |
| Email | ceo@quantabyte.org |

For bugs and questions, please open an issue so that others can find the answer.

## Licence

Copyright (C) 2026 QuantaByte Private Limited. Released under GPL-2.0-only: see [LICENSE](LICENSE). Keep the copyright notice and author credit in every copy, and publish your changes if you distribute a changed version. Credit it as: "DS3231 clock support for the RDK X5 by QuantaByte Private Limited, https://github.com/QuantabytePK/rdk-x5-ds3231".

This is an independent project, not affiliated with or endorsed by D-Robotics or Analog Devices. No warranty: see the licence.
