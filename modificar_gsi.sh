#!/usr/bin/env bash
set -e
MNT="$1"
if [ -d "$MNT/system/system" ]; then SYS="$MNT/system/system"; else SYS="$MNT/system"; fi

if [ -d "mods/system" ] && [ "$(ls -A mods/system 2>/dev/null)" ]; then
  cp -rf mods/system/* "$SYS/"
  find mods/system -mindepth 1 ! -name ".*" | while read -r item; do
    rel="${item#mods/system/}"
    target="$SYS/$rel"
    chown -R 0:0 "$target"
    if [ -d "$target" ]; then chmod 755 "$target"; else chmod 644 "$target"; fi
    chcon -h u:object_r:system_file:s0 "$target" || true
  done
fi

for app in   "app/BasicDreams" "app/BookmarkProvider" "app/BuiltInPrintService" "app/EasterEgg"   "app/GooglePrintRecommendationService" "app/PartnerBookmarksProvider" "app/PrintSpooler"   "priv-app/BuiltInPrintService" "priv-app/DeviceDiagnostics" "priv-app/LiveWallpapersPicker"   "product/app/Glimpse" "product/app/GoogleLocationHistory" "product/app/Jelly"   "product/app/MarkupGoogle_v2" "product/app/PhotoTable" "product/app/SpeechServicesByGoogle"   "product/app/WallpaperEmojiPrebuilt-foldable-wallpaper" "product/app/talkback"   "product/priv-app/AndroidAutoStub" "product/priv-app/GoogleOneTimeInitializer"   "product/priv-app/GooglePartnerSetup" "product/priv-app/Velvet"   "system_ext/app/OmniJaws" "system_ext/priv-app/AxThemeStore"   "system_ext/priv-app/ColumbusService" "system_ext/priv-app/GameSpace"   "system_ext/priv-app/MagicPortraitWallpapers"; do
  rm -rf "$SYS/$app"
done

mkdir -p "$SYS/bin" "$SYS/etc/init"
cat <<\EOF > "$SYS/bin/gsi_cpu_ctrl"
#!/system/bin/sh
LAST=""
while true; do
  PCT=$(settings get global gsi_cpu_pct 2>/dev/null)
  [ -z "$PCT" ] || [ "$PCT" = "null" ] && PCT=100
  if [ "$PCT" != "$LAST" ]; then
    LAST="$PCT"
    for pol in /sys/devices/system/cpu/cpufreq/policy*; do
      [ -d "$pol" ] || continue
      MIN=$(cat "$pol/cpuinfo_min_freq" 2>/dev/null)
      MAX=$(cat "$pol/cpuinfo_max_freq" 2>/dev/null)
      [ -z "$MIN" ] || [ -z "$MAX" ] && continue
      TARGET=$(( MIN + (MAX - MIN) * PCT / 100 ))
      if [ -f "$pol/scaling_available_frequencies" ]; then
        BEST=$MIN
        for f in $(cat "$pol/scaling_available_frequencies"); do
          [ "$f" -le "$TARGET" ] && [ "$f" -gt "$BEST" ] && BEST=$f
        done
        TARGET=$BEST
      fi
      chmod 644 "$pol/scaling_max_freq" 2>/dev/null
      echo "$TARGET" > "$pol/scaling_max_freq" 2>/dev/null
    done
  fi
  HIB=$(settings get global gsi_hibernate_req 2>/dev/null)
  if [ "$HIB" = "1" ]; then
    settings put global gsi_hibernate_req 0
    for pkg in $(pm list packages -3 | cut -d: -f2); do
      case "$pkg" in
        *whatsapp*|*telegram*|*ultrabattery*) continue ;;
      esac
      am set-standby-bucket "$pkg" restricted 2>/dev/null
    done
    pm trim-caches 512M 2>/dev/null
  fi
  sleep 4
done
EOF
chown 0:2000 "$SYS/bin/gsi_cpu_ctrl"
chmod 755 "$SYS/bin/gsi_cpu_ctrl"
chcon -h u:object_r:system_file:s0 "$SYS/bin/gsi_cpu_ctrl" || true

cat <<\EOF > "$SYS/etc/init/gsi_battery.rc"
service gsi_cpu_ctrl /system/bin/gsi_cpu_ctrl
    class late_start
    user root
    group root
    seclabel u:r:init:s0

on property:sys.boot_completed=1
    write /proc/sys/vm/swappiness 60
    write /proc/sys/vm/vfs_cache_pressure 50
    exec - root root -- /system/bin/settings put global device_idle_constants inactive_to=30000,sensing_to=0,locating_to=0,location_accuracy=20.0,motion_inactive_to=0,idle_after_inactive_to=30000,idle_pending_to=30000,max_idle_pending_to=60000,idle_pending_factor=2.0,idle_to=3600000,max_idle_to=21600000,idle_factor=2.0,min_time_to_alarm=3600000,max_temp_app_whitelist_duration=30000,mms_temp_app_whitelist_duration=30000,sms_temp_app_whitelist_duration=30000
    start gsi_cpu_ctrl
EOF
chown 0:0 "$SYS/etc/init/gsi_battery.rc"
chmod 644 "$SYS/etc/init/gsi_battery.rc"
chcon -h u:object_r:system_file:s0 "$SYS/etc/init/gsi_battery.rc" || true

for PROP in "$SYS/product/build.prop" "$SYS/build.prop"; do
  if [ -f "$PROP" ]; then
    cat <<\EOF >> "$PROP"

# --- Optimizaciones Universales GSI-Mod ---
ro.config.nocheckin=1
profiler.force_disable_err_rpt=1
profiler.force_disable_ulog=1
debug.sf.hw=1
debug.egl.hw=1
persist.sys.purgeable_assets=1
pm.sleep_mode=1
power.saving.mode=1
ro.config.hw_power_saving=1
ro.ril.disable.power.collapse=0
persist.vendor.radio.add_power_save=1
ro.mot.eri.losalert.delay=1000
wifi.supplicant_scan_interval=300
windowsmgr.max_events_per_sec=150
ro.lmk.kill_heaviest_task=true
EOF
    break
  fi
done
