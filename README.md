# Linux Thermal Guard

Universal, distro-agnostic dynamic thermal protection daemon and desktop monitor for Linux laptops and desktops (AMD Ryzen, Intel, and generic `hwmon`/`thermal_zone` hardware).

Designed to work across **all major Linux distributions** (Ubuntu/Debian, Fedora/Bazzite, Arch Linux, openSUSE, etc.) and **all major Desktop Environments** (**GNOME**, **XFCE**, **Cinnamon**, **MATE**, **KDE Plasma 6**, and more).

---

## Screenshots

![Desktop Showcase](docs/screenshots/desktop-showcase.jpg)

| Panel Popup & Live Daemon Logs | Transparent Desktop Widget |
| :---: | :---: |
| ![Panel Popup](docs/screenshots/panel-popup.jpg) | ![Desktop Widget](docs/screenshots/desktop-widget.png) |

---

## Features

- **Auto-Detecting Multi-Vendor Daemon (`linux-thermal-guard`):**
  - **AMD Ryzen (`amd`):** Monitors `k10temp` (`Tctl`), controls `ryzenadj --tctl-temp`, `cpufreq/boost`, `amd-pstate-epp` (`energy_performance_preference`), and `tuned-adm` / `power-profiles-daemon`.
  - **Intel (`intel`):** Monitors `coretemp` (or `dell_smm` fallback), controls `intel_pstate` (`no_turbo`, `max_perf_pct`), and `power-profiles-daemon` / `tuned-adm`.
  - **Generic (`generic`):** Falls back to `thermal_zone*/temp`, `cpufreq/boost`, and `power-profiles-daemon` / `tuned-adm`.
- **Hysteresis with Hold-Ticks (Anti-Flapping):**
  - **Normal (`< 85°C`):** Full performance (`tctl-temp=85°C`, Boost ON, EPP `balance_performance` / `balanced`).
  - **Cooling (`>= 85°C` for 2 polls):** Lowers thermal ceiling (`tctl-temp=80°C`, Boost OFF, EPP `balance_power` / `max_perf_pct=80`).
  - **Critical (`>= 92°C` for 2 polls):** Strict thermal ceiling (`tctl-temp=75°C`, Boost OFF, EPP `power` / `max_perf_pct=65`).
  - **Recovery (`<= 65°C` for 15 polls):** Automatically restores Normal mode.
  - **Suspend/Resume Safe:** Periodically re-applies `ryzenadj` limits every `REFRESH_TICKS` polls.
- **Rich Hardware Telemetry (Auto-Hiding Unavailable Sensors):**
  - **CPU:** Temperature, thermal limit, and live power draw (W) via Intel RAPL / AMD `zenergy`.
  - **GPU / NVMe / Fan:** Temperature, GPU power (W), and fan RPM (automatically hidden if a sensor is not exposed by the hardware).
  - **Battery, Charger & System Power:** Battery percentage, discharge wattage, AC charger status/input wattage (hidden when unplugged), and unified overall `Power` consumption (W).
- **Cross-Desktop UI Support (GNOME, XFCE, KDE Plasma 6, etc.):**
  - **GTK3 System Tray (`linux-thermal-tray`):** Works on **GNOME** (with AppIndicator extension), **XFCE**, **Cinnamon**, **MATE**, and **KDE**. Renders a color-coded thermometer + temperature badge, rich hover tooltip, auto-dismissing desktop notifications with a thermometer icon, and a built-in Details & Logs viewer (`journalctl`). Automatically hides its tray icon if the native KDE Plasma 6 widget is active to avoid duplicates.
  - **Native KDE Plasma 6 Widget (`org.linuxthermalguard.monitor`):** Automatically installed and added to the panel on KDE Plasma 6 (skipped on GNOME/XFCE). Features a horizontal pill badge, transparent desktop widget mode, hover tooltip, and panel popup with live daemon logs (`/logs`).

---

## Dependencies

Works on any Linux distribution with `systemd` and Python 3:

- **Daemon:** `python3`, `systemd`, and optionally `ryzenadj` (for AMD Ryzen SMU), `tuned` (`tuned-adm`), or `power-profiles-daemon` (`gdbus`).
- **System Tray (GNOME / XFCE / Cinnamon / KDE):** `python3-gobject`, `gtk3`, `libappindicator-gtk3` (or `libayatana-appindicator3`), `libnotify`, and `Pillow` (`PIL`).
- **GNOME Note:** Enable the *AppIndicator and KStatusNotifierItem Support* extension (`gnome-shell-extension-appindicator`) so tray icons appear in the top bar.

Package hints:
- **Ubuntu / Debian:** `python3-gi gir1.2-gtk-3.0 gir1.2-ayatanaappindicator3-0.1 gir1.2-notify-0.7 python3-pil gnome-shell-extension-appindicator`
- **Fedora / Bazzite:** `python3-gobject gtk3 libappindicator-gtk3 libnotify python3-pillow`
- **Arch Linux:** `python-gobject gtk3 libappindicator-gtk3 libnotify python-pillow`
- **openSUSE:** `python3-gobject python3-gobject-Gdk typelib-1_0-Gtk-3_0 typelib-1_0-AyatanaAppIndicator3-0_1 typelib-1_0-Notify-0_7 python3-Pillow`

---

## Installation

```bash
git clone https://github.com/adjieputnug/linux-thermal-guard.git
cd linux-thermal-guard
chmod +x install.sh daemon/linux-thermal-guard tray/linux-thermal-tray
./install.sh --install
```

The installer automatically:
1. Installs the daemon, tray monitor, config (`/etc/linux-thermal-guard.conf`), and `systemd` service.
2. Enables and starts `linux-thermal-guard.service` (with `restorecon` on SELinux systems).
3. Sets up desktop autostart and launches `linux-thermal-tray` immediately.
4. On KDE Plasma 6, installs and adds the `org.linuxthermalguard.monitor` panel widget.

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
- **Linux Kernel `hwmon`**, `powercap` (`intel-rapl`), `intel_pstate`, `amd-pstate-epp`, `systemd`, `tuned`, `PyGObject`, `GTK 3`, `libappindicator3`, `libnotify`, `Pillow`, and `KDE Plasma 6`.

---

## License

MIT License — see [LICENSE](LICENSE) for details.
