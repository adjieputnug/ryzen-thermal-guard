# Ryzen Thermal Guard

Dynamic thermal guard daemon and lightweight system tray monitor for AMD Ryzen laptops on Linux.

It keeps full gaming/boost performance during normal operation, automatically applies a stricter thermal ceiling and disables CPU boost when sustained high temperatures are detected, and restores full performance once the CPU cools down.

---

## Features

- **Dynamic Hysteresis Control (`ryzen-thermal-guard` daemon):**
  - **Normal / Gaming Mode** (`Tctl < 88°C`): `tctl-temp=85°C`, CPU Boost **ON**, EPP `balance_performance`.
  - **Cooling Mode** (`Tctl ≥ 88°C` for 12s): drops `tctl-temp=80°C`, CPU Boost **OFF**, EPP `balance_power` to prevent thermal spikes.
  - **Recovery** (`Tctl ≤ 75°C` for 16s): automatically returns to Normal / Gaming Mode.
  - **Suspend/Resume Safe:** periodically refreshes `ryzenadj` limits every 60 seconds.
- **Lightweight System Tray Monitor (`ryzen-thermal-tray`):**
  - Renders a live, color-coded numeric `Tctl` badge directly in the system tray (Blue `<65°C` cool, Green `65–74°C` normal, Orange `75–84°C` warning, Red `≥85°C` hot).
  - Displays CPU `Tctl`, iGPU `edge`, APU `PPT` power, NVMe temperature, CPU Boost/EPP state, and active `tuned` profile.
  - Desktop notifications on Normal ↔ Cooling transitions (toggleable).
  - Built-in Details & Logs viewer (`journalctl -u ryzen-thermal-guard.service`).

---

## Supported Distributions & Dependencies

Works on any Linux distribution with `systemd`, AMD `k10temp`, and `ryzenadj` (tested on Fedora/Bazzite, compatible with Ubuntu/Debian, Arch Linux, and openSUSE):

- **Daemon:** `bash`, `systemd`, `ryzenadj` (with `ryzen_smu` kernel module or `/dev/mem` access), and optionally `tuned` (`tuned-adm`).
- **Tray Monitor:** Python 3, PyGObject (`Gtk 3.0`, `AppIndicator3` or `AyatanaAppIndicator3`, `Notify 0.7`, `GLib 2.0`), and `Pillow` (`PIL`).

Package hints:
- **Fedora / Bazzite:** `python3-gobject gtk3 libappindicator-gtk3 libnotify python3-pillow`
- **Ubuntu / Debian:** `python3-gi gir1.2-gtk-3.0 gir1.2-ayatanaappindicator3-0.1 gir1.2-notify-0.7 python3-pil`
- **Arch Linux:** `python-gobject gtk3 libappindicator-gtk3 libnotify python-pillow`

---

## Installation

```bash
git clone https://github.com/adjieputnug/ryzen-thermal-guard.git
cd ryzen-thermal-guard
chmod +x install.sh
./install.sh --install
```

To launch the tray icon immediately without logging out:

```bash
nohup /usr/local/bin/ryzen-thermal-tray >/dev/null 2>&1 &
```

---

## Configuration

Edit `/etc/ryzen-thermal-guard.conf` and restart the service:

```ini
NORMAL_TCTL=85
COOL_TCTL=80
HOT_ENTER_C=88
HOT_HOLD_TICKS=3
COOL_EXIT_C=75
COOL_HOLD_TICKS=4
POLL_SEC=4
REFRESH_TICKS=15
TUNED_NORMAL_PROFILE="auto"
```

Apply changes:

```bash
sudo systemctl restart ryzen-thermal-guard.service
```

View live daemon logs:

```bash
journalctl -u ryzen-thermal-guard.service -f
```

---

## Uninstall

```bash
./install.sh --uninstall
```

---

## Credits & Attributions

This project builds on and interacts with the following open-source projects:

- **[RyzenAdj](https://github.com/FlyGoat/RyzenAdj)** (LGPL-3.0) — Power & thermal management CLI for Ryzen Mobile APUs.
- **Linux Kernel `hwmon` (`k10temp`, `amdgpu`, `nvme`) & `amd-pstate-epp`** — Hardware sensor telemetry and CPU frequency/EPP scaling.
- **[systemd](https://systemd.io/)** & **[tuned](https://tuned-project.org/)** — Service supervision and power profile management.
- **[PyGObject](https://pygobject.gnome.org/)**, **GTK 3**, **libappindicator3**, **libnotify**, and **[Pillow](https://python-pillow.org/)** — Lightweight system tray UI and dynamic icon rendering.

---

## License

MIT License — see [LICENSE](LICENSE) for details.
