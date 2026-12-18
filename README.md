# Linux Thermal Guard

Universal, distro-agnostic dynamic thermal protection daemon and system tray / KDE Plasma 6 monitor for Linux laptops and desktops (AMD Ryzen, Intel, and generic `hwmon`/`thermal_zone` hardware).

Unifies the dynamic hysteresis hold-tick engine and cross-DE system tray of `ryzen-thermal-guard` with the multi-tier thermal protection, pill-badge thermometer UI, and local HTTP JSON endpoint of `bazzite-thermal-guard`.

---

## Features

- **Auto-Detecting Multi-Vendor Daemon (`linux-thermal-guard`):**
  - **AMD Ryzen (`amd`):** Monitors `k10temp` (`Tctl`), controls `ryzenadj --tctl-temp`, `cpufreq/boost`, `amd-pstate-epp` (`energy_performance_preference`), and `tuned-adm`.
  - **Intel (`intel`):** Monitors `coretemp` (or `dell_smm` fallback), controls `intel_pstate` (`no_turbo`, `max_perf_pct`), and `power-profiles-daemon` / `tuned-adm`.
  - **Generic (`generic`):** Falls back to `thermal_zone*/temp`, `cpufreq/boost`, and `power-profiles-daemon` / `tuned-adm`.
- **Hysteresis with Hold-Ticks (Anti-Flapping):**
  - **Normal (`< 85°C`):** Full performance (`tctl-temp=85°C`, Boost ON, EPP `balance_performance` / `balanced`).
  - **Cooling (`>= 85°C` for 2 polls):** Reduces thermal ceiling (`tctl-temp=80°C`, Boost OFF, EPP `balance_power` / `max_perf_pct=80`).
  - **Critical (`>= 92°C` for 2 polls):** Strict thermal ceiling (`tctl-temp=75°C`, Boost OFF, EPP `power` / `max_perf_pct=65`).
  - **Recovery (`<= 65°C` for 15 polls):** Automatically restores Normal mode.
  - **Suspend/Resume Safe:** Periodically re-applies `ryzenadj` limits every `REFRESH_TICKS` polls.
- **System Tray Monitor (`linux-thermal-tray`):**
  - Renders a rounded pill badge with a thermometer icon and live temperature, color-coded by temperature/state.
  - Rich hover tooltip showing CPU, GPU, NVMe, Fan RPM, Boost, EPP, and Power Profile.
  - Desktop notifications on state transitions and a built-in Details & Logs viewer (`journalctl`).
- **Optional KDE Plasma 6 Plasmoid (`org.linuxthermalguard.monitor`):**
  - Native Plasma 6 panel widget reading `http://127.0.0.1:47321/status.json` with hover popup and click-to-expand details.

---

## Dependencies

Works on any Linux distribution with `systemd` and Python 3 (Fedora/Bazzite, Ubuntu/Debian, Arch Linux, openSUSE, etc.):

- **Daemon:** `python3`, `systemd`, and optionally `ryzenadj` (for AMD Ryzen SMU), `tuned` (`tuned-adm`), or `power-profiles-daemon` (`gdbus`).
- **Tray Monitor:** `python3-gobject`, `gtk3`, `libappindicator-gtk3` (or `libayatana-appindicator3`), `libnotify`, and `Pillow` (`PIL`).

Package hints:
- **Fedora / Bazzite:** `python3-gobject gtk3 libappindicator-gtk3 libnotify python3-pillow`
- **Ubuntu / Debian:** `python3-gi gir1.2-gtk-3.0 gir1.2-ayatanaappindicator3-0.1 gir1.2-notify-0.7 python3-pil`
- **Arch Linux:** `python-gobject gtk3 libappindicator-gtk3 libnotify python-pillow`

---

## Installation

```bash
git clone <repository-url>
cd linux-thermal-guard
chmod +x install.sh daemon/linux-thermal-guard tray/linux-thermal-tray
./install.sh --install
```

To launch the tray icon immediately without logging out:

```bash
nohup /usr/local/bin/linux-thermal-tray >/dev/null 2>&1 &
```

---

## Configuration

Edit `/etc/linux-thermal-guard.conf` and restart the service:

```bash
sudo systemctl restart linux-thermal-guard.service
```

View live daemon logs:

```bash
journalctl -u linux-thermal-guard.service -f
```

---

## Uninstall

```bash
./install.sh --uninstall
```

---

## Credits & Attributions

This project unifies and builds upon:
- **[ryzen-thermal-guard](https://github.com/adjieputnug/ryzen-thermal-guard)** (MIT)
- **[bazzite-thermal-guard](https://github.com/Patricia-Hamdoyo/bazzite-thermal-guard)** (MIT)
- **[RyzenAdj](https://github.com/FlyGoat/RyzenAdj)** (LGPL-3.0)
- **Linux Kernel `hwmon`**, `intel_pstate`, `amd-pstate-epp`, `systemd`, `tuned`, `PyGObject`, `GTK 3`, `libappindicator3`, `libnotify`, `Pillow`, and `KDE Plasma 6`.

---

## License

MIT License — see [LICENSE](LICENSE) for details.
