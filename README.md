# lxs (Linux System)

Universal Linux hardware and system control CLI (`bash`), built to manage battery charge limits, fan curves with automatic thermal safety protection, power profiles, display brightness, audio volume, wireless radios, and system diagnostics from the terminal.

## Installation

```bash
git clone https://github.com/PhoenixAze/mypc.git lxs
cd lxs
chmod +x lxs install.sh
./install.sh
```

Or install only for the current user (no root needed for installation):

```bash
./install.sh --user
```

Uninstall anytime:

```bash
./install.sh --uninstall
```

## Updating

When a new version is released, pull the latest changes inside your cloned folder and re-run the installer:

```bash
cd lxs
git pull
chmod +x lxs install.sh
./install.sh
```

If you installed it only for your current user (`~/.local/bin/lxs`):

```bash
cd lxs
git pull
chmod +x lxs install.sh
./install.sh --user
```

If you no longer have the cloned folder, clone it fresh and reinstall:

```bash
git clone https://github.com/PhoenixAze/mypc.git lxs
cd lxs
chmod +x lxs install.sh
./install.sh   # or ./install.sh --user
```

Verify the updated version:

```bash
lxs --version
```

> **Upgrading from older `mypc` installs:** remove the old binary if it is still on your system (`sudo rm -f /usr/local/bin/mypc` and/or `rm -f ~/.local/bin/mypc`).

## Quick Start

```bash
lxs status                  # Detailed live dashboard (CPU, RAM, swap, disk, temps, fan, battery, net)
lxs menu                    # Tidy interactive terminal menu (fan options grouped together)
lxs battery limit 80        # Cap battery charging at 80% & persist via systemd
lxs fan slow                # Quiet fan (PWM 80) with 80°C auto-recovery safety guard
lxs fan auto                # Hand fan control back to BIOS/EC
lxs power performance       # Switch power profile & CPU governor
lxs brightness 65           # Set screen backlight to 65%
lxs volume +10              # Increase volume by 10%
lxs wifi off                # Toggle Wi-Fi radio
lxs doctor                  # Inspect supported kernel drivers & tools
```

## Command Reference

### System & Diagnostics
- `lxs status` — Detailed overview of OS, kernel/arch, init system, CPU model/frequency, uptime/load, memory, swap, disk(s), current temperature, max temperature, fan mode/speed, battery health/power/limit, power profile, CPU governor, brightness, volume, Wi-Fi, Bluetooth, and IP address.
- `lxs info` — Detailed CPU, GPU, per-sensor temperatures, block devices, and network interfaces.
- `lxs doctor` — Checks available sysfs hardware interfaces, init system, and system utilities.
- `lxs clean [--yes]` — Inspects cache size (`--yes` cleans thumbnail cache, journal logs, and package caches for APT/DNF/YUM/Zypper/APK).
- `lxs menu` — Organized interactive terminal menu with grouped submenus for Fan Control, Power Profile, Battery, Display & Audio, and Connectivity.

### Battery & Power
- `lxs battery status` — Shows capacity, wattage, health %, cycle count, AC status, and charge threshold.
- `lxs battery limit <50-100>` — Sets `charge_control_end_threshold` or `charge_stop_threshold` and creates a `systemd` oneshot unit if running systemd.
- `lxs battery reset` — Restores 100% charge limit and removes the custom systemd unit.
- `lxs power <saver|balanced|performance|status>` — Controls `powerprofilesctl`, ACPI `platform_profile` (choice-aware), ASUS thermal policies, and CPU scaling governors.

### Fan & Thermal Safety Guard
- `lxs fan auto` — Restores BIOS/EC automatic fan control and stops the guard daemon.
- `lxs fan off` (or `no`) — Stops fan (PWM 0) with a background `70°C` safety guard.
- `lxs fan slow` (or `low`) — Low fan speed (PWM 80) with an `80°C` safety guard.
- `lxs fan medium` — Medium fan speed (PWM 145) with an `85°C` safety guard.
- `lxs fan max` (or `high` / `full`) — Full fan speed (PWM 255).
- `lxs fan set <0-100>` — Custom fan percentage with an `82°C` safety guard for speeds under 80%.
- `lxs fan info` — Lists all detected `hwmon` and ACPI fan interfaces.

When running in manual reduced-fan modes (`off`, `slow`, `medium`, or `set <80%`), `lxs` spawns `lxs-fan-guard` (via `systemd-run` on systemd distros or a background PID-tracked daemon on OpenRC/runit/s6/SysVinit/containers) which monitors CPU/GPU sensors every 3 seconds and automatically restores BIOS `auto` cooling if the safety ceiling is reached.

### Display, Audio & Wireless
- `lxs brightness <0-100|+N|-N|status>` — Controls `/sys/class/backlight/*` or `brightnessctl`.
- `lxs volume <0-150|+N|-N|mute|unmute|toggle|status>` — Works with `wpctl` (PipeWire), `pactl` (PulseAudio), or `amixer` (ALSA).
- `lxs wifi <on|off|status>` — Controls Wi-Fi via `nmcli` or `rfkill`.
- `lxs bt <on|off|status>` — Controls Bluetooth via `rfkill` or `bluetoothctl`.

### Backwards-Compatible Legacy Flags
- `lxs -status`
- `lxs -batterylimit <50-100>`
- `lxs -fan <no|slow|auto>`

## Compatibility

Designed to run across Debian/Ubuntu, Arch, Fedora, openSUSE, Void, Alpine, and Gentoo on ASUS (`asus-nb-wmi` / `asus-ec-sensors`), ThinkPad (`thinkpad_acpi`), Dell (`dell_smm`), HP, Lenovo/IdeaPad/Legion, generic ACPI `platform_profile`, and desktop `hwmon` (`nct6775`, `it87`, `w83627`, `f718`) hardware.
