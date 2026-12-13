#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  cat <<EOF
Usage: $0 [--install | --uninstall]
  --install     Install daemon, systemd service, tray monitor, and user autostart (default)
  --uninstall   Stop service and remove installed files
EOF
}

do_install() {
  echo "Installing ryzen-thermal-guard..."
  sudo install -m 755 "${SCRIPT_DIR}/daemon/ryzen-thermal-guard" /usr/local/bin/ryzen-thermal-guard
  sudo install -m 755 "${SCRIPT_DIR}/tray/ryzen-thermal-tray" /usr/local/bin/ryzen-thermal-tray

  if [[ ! -f /etc/ryzen-thermal-guard.conf ]]; then
    sudo install -m 644 "${SCRIPT_DIR}/config/ryzen-thermal-guard.conf" /etc/ryzen-thermal-guard.conf
  else
    echo "Keeping existing /etc/ryzen-thermal-guard.conf"
  fi

  sudo install -m 644 "${SCRIPT_DIR}/systemd/ryzen-thermal-guard.service" /etc/systemd/system/ryzen-thermal-guard.service

  if command -v restorecon >/dev/null 2>&1; then
    sudo restorecon -v \
      /usr/local/bin/ryzen-thermal-guard \
      /usr/local/bin/ryzen-thermal-tray \
      /etc/ryzen-thermal-guard.conf \
      /etc/systemd/system/ryzen-thermal-guard.service || true
  fi

  sudo systemctl daemon-reload
  sudo systemctl enable --now ryzen-thermal-guard.service

  mkdir -p "${HOME}/.config/autostart" "${HOME}/.local/share/applications"
  install -m 644 "${SCRIPT_DIR}/desktop/ryzen-thermal-guard.desktop" "${HOME}/.config/autostart/ryzen-thermal-guard.desktop"
  install -m 644 "${SCRIPT_DIR}/desktop/ryzen-thermal-guard.desktop" "${HOME}/.local/share/applications/ryzen-thermal-guard.desktop"
  command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${HOME}/.local/share/applications" 2>/dev/null || true

  echo "Done. Start tray now with: /usr/local/bin/ryzen-thermal-tray &"
}

do_uninstall() {
  echo "Uninstalling ryzen-thermal-guard..."
  pkill -f "/usr/local/bin/ryzen-thermal-tray" 2>/dev/null || true
  rm -f "${HOME}/.config/autostart/ryzen-thermal-guard.desktop"
  rm -f "${HOME}/.local/share/applications/ryzen-thermal-guard.desktop"
  command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${HOME}/.local/share/applications" 2>/dev/null || true
  sudo systemctl disable --now ryzen-thermal-guard.service 2>/dev/null || true
  sudo rm -f /etc/systemd/system/ryzen-thermal-guard.service
  sudo rm -f /usr/local/bin/ryzen-thermal-guard
  sudo rm -f /usr/local/bin/ryzen-thermal-tray
  sudo systemctl daemon-reload
  echo "Uninstalled. Config kept at /etc/ryzen-thermal-guard.conf (remove manually if desired)."
}

case "${1:---install}" in
  --install) do_install ;;
  --uninstall) do_uninstall ;;
  -h|--help) usage ;;
  *) usage; exit 1 ;;
esac
