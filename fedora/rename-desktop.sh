#!/bin/sh
# shellcheck disable=SC2086 # $vdm is two arguments and has to be split
# Ask for a name and rename the current virtual desktop.
qdbus=$(command -v qdbus6 || command -v qdbus-qt6) || exit 1
vdm="org.kde.KWin /VirtualDesktopManager"
id=$("$qdbus" $vdm org.kde.KWin.VirtualDesktopManager.current)
name=$(kdialog --title "Rename desktop" --inputbox "Desktop name:") || exit 0
[ -n "$name" ] && "$qdbus" $vdm setDesktopName "$id" "$name"
