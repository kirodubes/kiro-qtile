#!/bin/bash
# =============================================================================
# autostart.sh — qtile (X11) session startup script
#
# Called BY qtile from the startup hook in config.py (not by the display
# manager directly), so it has NO window-manager loop — it just starts the
# background services and exits.
#
# To autostart your own apps, add:  run "your-app"
# To stop an autostart entry, comment it out with #
# =============================================================================

# run() — start a program only if it is not already running.
# Exact-match (-x) on the 15-char process comm name avoids false "already up"
# hits from loose substring matching.
run() {
  if ! pgrep -x "$(basename "$1" | head -c 15)" >/dev/null; then
    "$@" &
  fi
}

# ── Monitor layout ────────────────────────────────────────────────────────────
# Apply a saved arandr/xrandr screen layout named after the current user.
# Generate your layout with arandr, save it to ~/.screenlayout/<username>.sh
[ -f "$HOME/.screenlayout/$(whoami).sh" ] && sh "$HOME/.screenlayout/$(whoami).sh"

# ── Compositor ────────────────────────────────────────────────────────────────
# -C: no shadow on docks. Plank's tall see-through window got one, a dark band with a line across the wallpaper
# (KiroTux qtile test, 2026-12-17; same fix as kiro-bspwm)
run fastcompmgr -c -C                                # Transparency and shadows, none on docks

# ── System tray applets ───────────────────────────────────────────────────────
run nm-applet                                        # NetworkManager wifi/eth tray
run pamac-tray                                       # Arch package manager tray
run xfce4-power-manager                              # Battery / display power management
run blueberry-tray                                   # Bluetooth manager tray
run /usr/lib/xfce4/notifyd/xfce4-notifyd             # Desktop notification daemon
run /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1  # Polkit auth popups (sudo GUI)

# Live ISO only: start the installer (the bootmnt folder exists only in the live session, so this does nothing once
# installed). After the polkit agent, because calamares_polkit asks for the password through pkexec. The pgrep
# guard keeps a reload of this script from opening a second installer.
sh -c '[ -d /run/archiso/bootmnt ] && ! pgrep -x calamares >/dev/null && calamares_polkit -d -style kvantum' &

# ── Volume control ────────────────────────────────────────────────────────────
# volctl 1.x only offers a StatusNotifierItem icon; qtile's Systray widget is XEmbed.
# snixembed bridges the two. --fork returns once it owns the watcher name, so
# volctl finds it at start-up.
command -v snixembed >/dev/null && ! pgrep -x snixembed >/dev/null && snixembed --fork
run volctl                                           # PipeWire/PulseAudio volume tray

# ── Keyboard ──────────────────────────────────────────────────────────────────
numlockx on &                                        # Numpad on at login

# ── Wallpaper ─────────────────────────────────────────────────────────────────
# feh paints the default Kiro wallpaper once; variety then takes over the
# rotation (alt+n / alt+p and friends are bound in config.py).
feh --bg-fill /usr/share/backgrounds/kiro/kiro-wallpaper.jpg &
run variety                                          # Wallpaper changer
