#!/usr/bin/env bash
set -e
MNT="$1"
SYS="$MNT/system"
if [ -d "mods/system" ] && [ "$(ls -A mods/system 2>/dev/null)" ]; then
  cp -rf mods/system/* "$SYS/"
  find mods/system -mindepth 1 | while read -r item; do
    rel="${item#mods/system/}"
    target="$SYS/$rel"
    chown -R 0:0 "$target"
    if [ -d "$target" ]; then chmod 755 "$target"; else chmod 644 "$target"; fi
    chcon -h u:object_r:system_file:s0 "$target" || true
  done
fi
# rm -rf "$SYS/app/Browser2"
# echo "ro.sf.lcd_density=420" >> "$SYS/build.prop"
