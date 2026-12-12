# mypc

Universal Linux hardware and system control CLI (`bash`), built to manage battery charge limits, fan curves with automatic thermal safety protection, power profiles, display brightness, audio volume, wireless radios, and system diagnostics from the terminal.

## Installation

```bash
git clone https://github.com/PhoenixAze/mypc.git
cd mypc
chmod +x mypc install.sh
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

## Quick Start

```bash
mypc status                  # Full terminal dashboard (CPU, RAM, disk, temps, fan, battery)
mypc menu                    # Interactive terminal menu
mypc battery limit 80        # Cap battery charging at 80% & persist via systemd
mypc fan slow                # Quiet fan (PWM 80) with 80°C auto-recovery safety guard
mypc fan auto                # Hand fan control back to BIOS/EC
mypc power performance       # Switch power profile & CPU governor
mypc brightness 65           # Set screen backlight to 65%
mypc volume +10              # Increase volume by 10%
mypc wifi off                # Toggle Wi-Fi radio
mypc doctor                  # Inspect supported kernel drivers & tools
```

## Command Reference

### System & Diagnostics
- `mypc status` — Live overview of OS, uptime, memory, disk, max temperature, fan mode/PWM/RPM, thermal guard, battery, and power profile.
- `mypc info` — Detailed CPU, GPU, per-sensor temperatures, block devices, and network interfaces.
- `mypc doctor` — Checks available sysfs hardware interfaces and system utilities.
- `mypc clean [--yes]` — Inspects cache size (`--yes` cleans thumbnail/system caches).
- `mypc menu` — Interactive terminal menu.

### Battery & Power
- `mypc battery status` — Shows capacity, wattage, health %, cycle count, AC status, and charge threshold.
- `mypc battery limit <50-100>` — Sets `charge_control_end_threshold` or `charge_stop_threshold` and creates a `systemd` oneshot unit if running systemd.
- `mypc battery reset` — Restores 100% charge limit and removes the custom systemd unit.
- `mypc power <saver|balanced|performance|status>` — Controls `powerprofilesctl`, ACPI `platform_profile`, ASUS thermal policies, and CPU scaling governors.

### Fan & Thermal Safety Guard
- `mypc fan auto` — Restores BIOS/EC automatic fan control and stops the guard daemon.
- `mypc fan off` (or `no`) — Stops fan (PWM 0) with a background `70°C` safety guard.
- `mypc fan slow` (or `low`) — Low fan speed (PWM 80) with an `80°C` safety guard.
- `mypc fan medium` — Medium fan speed (PWM 145) with an `85°C` safety guard.
- `mypc fan max` (or `high` / `full`) — Full fan speed (PWM 255).
- `mypc fan set <0-100>` — Custom fan percentage with an `82°C` safety guard for speeds under 80%.
- `mypc fan info` — Lists all detected `hwmon` and ACPI fan interfaces.

When running in manual reduced-fan modes (`off`, `slow`, `medium`, or `set <80%`), `mypc` spawns `mypc-fan-guard` (via `systemd-run` on systemd distros or a background PID-tracked daemon on OpenRC/runit/containers) which monitors CPU/GPU sensors every 3 seconds and automatically restores BIOS `auto` cooling if the safety ceiling is reached.

### Display, Audio & Wireless
- `mypc brightness <0-100|+N|-N|status>` — Controls `/sys/class/backlight/*` or `brightnessctl`.
- `mypc volume <0-100|+N|-N|mute|unmute|toggle|status>` — Works with `wpctl` (PipeWire), `pactl` (PulseAudio), or `amixer` (ALSA).
- `mypc wifi <on|off|status>` — Controls Wi-Fi via `nmcli` or `rfkill`.
- `mypc bt <on|off|status>` — Controls Bluetooth via `rfkill` or `bluetoothctl`.

### Backwards-Compatible Legacy Flags
- `mypc -status`
- `mypc -batterylimit <50-100>`
- `mypc -fan <no|slow|auto>`

## Compatibility

Designed to run across Debian/Ubuntu, Arch, Fedora, openSUSE, Void, Alpine, and Gentoo on ASUS (`asus-nb-wmi` / `asus-ec-sensors`), ThinkPad (`thinkpad_acpi`), Dell (`dell_smm`), generic ACPI `platform_profile`, and desktop `hwmon` (`nct6775`, `it87`, `amdgpu`) hardware.
