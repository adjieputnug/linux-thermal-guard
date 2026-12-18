#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLASMOID_ID="org.linuxthermalguard.monitor"
PLASMOID_DIR="${SCRIPT_DIR}/plasmoid/${PLASMOID_ID}"

run_sudo() {
  if [[ -n "${SUDO_ASKPASS:-}" ]]; then
    sudo -A "$@"
  else
    sudo "$@"
  fi
}

usage() {
  cat <<EOF
Usage: $0 [--install | --uninstall]
  --install     Install daemon, systemd service, tray monitor, desktop autostart, and Plasma 6 widget (if KDE)
  --uninstall   Stop service and remove installed files
EOF
}

do_install() {
  echo "Installing linux-thermal-guard..."
  run_sudo install -m 755 "${SCRIPT_DIR}/daemon/linux-thermal-guard" /usr/local/bin/linux-thermal-guard
  run_sudo install -m 755 "${SCRIPT_DIR}/tray/linux-thermal-tray" /usr/local/bin/linux-thermal-tray

  if [[ ! -f /etc/linux-thermal-guard.conf ]]; then
    run_sudo install -m 644 "${SCRIPT_DIR}/config/linux-thermal-guard.conf" /etc/linux-thermal-guard.conf
  else
    echo "Keeping existing /etc/linux-thermal-guard.conf"
  fi

  run_sudo install -m 644 "${SCRIPT_DIR}/systemd/linux-thermal-guard.service" /etc/systemd/system/linux-thermal-guard.service

  if command -v restorecon >/dev/null 2>&1; then
    run_sudo restorecon -v \
      /usr/local/bin/linux-thermal-guard \
      /usr/local/bin/linux-thermal-tray \
      /etc/linux-thermal-guard.conf \
      /etc/systemd/system/linux-thermal-guard.service || true
  fi

  run_sudo systemctl daemon-reload
  run_sudo systemctl enable --now linux-thermal-guard.service

  mkdir -p "${HOME}/.config/autostart" "${HOME}/.local/share/applications"
  install -m 644 "${SCRIPT_DIR}/desktop/linux-thermal-guard.desktop" "${HOME}/.config/autostart/linux-thermal-guard.desktop"
  install -m 644 "${SCRIPT_DIR}/desktop/linux-thermal-guard.desktop" "${HOME}/.local/share/applications/linux-thermal-guard.desktop"
  command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${HOME}/.local/share/applications" 2>/dev/null || true

  if command -v kpackagetool6 >/dev/null 2>&1 && [[ -d "${PLASMOID_DIR}" ]]; then
    if kpackagetool6 -t Plasma/Applet -s "${PLASMOID_ID}" >/dev/null 2>&1; then
      kpackagetool6 -t Plasma/Applet -u "${PLASMOID_DIR}" || true
    else
      kpackagetool6 -t Plasma/Applet -i "${PLASMOID_DIR}" || true
    fi

    # Automatically add the widget to the primary KDE panel if not already present
    QDBUS_BIN="$(command -v qdbus6 || command -v qdbus || true)"
    if [[ -n "${QDBUS_BIN}" ]] && pgrep -x plasmashell >/dev/null 2>&1; then
      "${QDBUS_BIN}" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "
        var ps = panels();
        var exists = false;
        for (var i = 0; i < ps.length; i++) {
          var ws = ps[i].widgets();
          for (var j = 0; j < ws.length; j++) {
            if (ws[j].type === '${PLASMOID_ID}') { exists = true; break; }
          }
        }
        if (!exists && ps.length > 0) {
          ps[0].addWidget('${PLASMOID_ID}');
        }
      " >/dev/null 2>&1 || true
    fi
  fi

  # Launch tray monitor immediately in the background
  if [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    pkill -f '^python3 /usr/local/bin/linux-thermal-tray' 2>/dev/null || true
    setsid -f /usr/local/bin/linux-thermal-tray </dev/null >/dev/null 2>&1 || true
  fi

  echo "Done. linux-thermal-guard daemon and tray monitor are now active."
}

do_uninstall() {
  echo "Uninstalling linux-thermal-guard..."
  pkill -f "/usr/local/bin/linux-thermal-tray" 2>/dev/null || true
  rm -f "${HOME}/.config/autostart/linux-thermal-guard.desktop"
  rm -f "${HOME}/.local/share/applications/linux-thermal-guard.desktop"
  command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${HOME}/.local/share/applications" 2>/dev/null || true

  if command -v kpackagetool6 >/dev/null 2>&1; then
    kpackagetool6 -t Plasma/Applet -r "${PLASMOID_ID}" 2>/dev/null || true
  fi

  run_sudo systemctl disable --now linux-thermal-guard.service 2>/dev/null || true
  run_sudo rm -f /etc/systemd/system/linux-thermal-guard.service
  run_sudo rm -f /usr/local/bin/linux-thermal-guard
  run_sudo rm -f /usr/local/bin/linux-thermal-tray
  run_sudo systemctl daemon-reload
  echo "Uninstalled. Config kept at /etc/linux-thermal-guard.conf (remove manually if desired)."
}

case "${1:---install}" in
  --install) do_install ;;
  --uninstall) do_uninstall ;;
  -h|--help) usage ;;
  *) usage; exit 1 ;;
esac
