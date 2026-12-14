#!/usr/bin/env bash
# Start the portals under systemd with this session's Wayland environment.
# The units (and the pipewire.conf drop-ins in ~/.config/systemd/user) restart
# them whenever PipeWire restarts, so screen sharing keeps working.
dbus-update-activation-environment --systemd \
    WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE
# Kill any copies started outside systemd (the old version of this script)
pkill -f '^/usr/lib/xdg-desktop-portal-hyprland$'
pkill -f '^/usr/lib/xdg-desktop-portal$'
# The backend has to own its bus name before the frontend scans for it;
# Type=dbus makes each restart wait for that.
systemctl --user restart xdg-desktop-portal-hyprland.service
systemctl --user restart xdg-desktop-portal.service
