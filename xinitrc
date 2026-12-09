#!/bin/sh
#
# ~/.xinitrc
#

# HiDPI: 1.5x scaling via Xft.dpi: 144 in ~/.Xdefaults; GTK can't do
# fractional widget scaling, so keep it at 1x and let fonts follow Xft.dpi
export GDK_SCALE=1

# export X session env to systemd --user and D-Bus, so activated services
# (notably xdg-desktop-portal-gtk, which Flatpak apps use for file dialogs)
# have a display to draw on
dbus-update-activation-environment --systemd DISPLAY XAUTHORITY GDK_SCALE

# load X resources into the server (Chrome/Qt read Xft.dpi from there)
xrdb -merge ~/.Xdefaults

# wait (up to ~2s) for X to pick up the second GPU's HDMI output
for i in $(seq 20); do
    xrandr --current | grep -q '^HDMI-1-1 ' && break
    sleep 0.1
done

xrandr --output HDMI-1-1 --mode 3840x2160 --pos 0x0 \
       --output DP-6     --mode 3840x2160 --pos 3840x0 \
       --output DP-4     --mode 3840x2160 --pos 7680x0 --primary

# DP-4 can come up scanning out the 0,0 region (a copy of HDMI-1-1) even
# though xrandr reports it at +7680; turning it off and on again fixes it
xrandr --output DP-4 --off
xrandr --output DP-4 --mode 3840x2160 --pos 7680x0 --primary

# set desktop background
/usr/bin/feh --bg-fill /home/jk/personal/bg-colorized.png

# keyboard remaps; the status loop below reapplies them when needed
keys() {
   xkbset m
   # swap Esc and Caps in XKB itself; xmodmap leaves Chrome half-swapped
   setxkbmap -option '' -option caps:swapescape
   xmodmap -e "keycode 108 = Pointer_Button1"
   xmodmap -e "keycode 135 = Pointer_Button2"
   xmodmap -e "keycode 105 = Pointer_Button3"
}

# status bar for dwm
while true; do
   xsetroot -name "\
       $( free | awk 'FNR == 2 {printf "%.0f%%",$3/$2*100}') $(cat /proc/loadavg|awk '{print $2}'|sed 's/,//') $( date +"%a %F %R" )" && sleep 10s
   xkbset m
   # a replugged keyboard (or udevadm trigger) gets the default keymap back
   xmodmap -pke | grep -q '^keycode  66 = Escape' || keys
done &

# remap some keyboard keys
keys

# to make arduino work
_JAVA_AWT_WM_NONREPARENTING=1
export _JAVA_AWT_WM_NONREPARENTING

# conky for status display
/usr/bin/conky &

exec /usr/local/bin/dwm
