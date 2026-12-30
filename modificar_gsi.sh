#!/usr/bin/env bash
set -e
MNT="$1"
SYS="$MNT/system"

# 1. COPIAR ARCHIVOS PERSONALIZADOS DESDE mods/system/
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

# 2. DEBLOAT SEGURO + ELIMINACION DE WAKELOCKS DE BATERIA
rm -rf   "$SYS/app/BasicDreams"   "$SYS/app/BookmarkProvider"   "$SYS/app/BuiltInPrintService"   "$SYS/app/EasterEgg"   "$SYS/app/GooglePrintRecommendationService"   "$SYS/app/PartnerBookmarksProvider"   "$SYS/app/PrintSpooler"   "$SYS/priv-app/BuiltInPrintService"   "$SYS/priv-app/DeviceDiagnostics"   "$SYS/priv-app/LiveWallpapersPicker"   "$SYS/product/app/Glimpse"   "$SYS/product/app/GoogleLocationHistory"   "$SYS/product/app/Jelly"   "$SYS/product/app/MarkupGoogle_v2"   "$SYS/product/app/PhotoTable"   "$SYS/product/app/SpeechServicesByGoogle"   "$SYS/product/app/WallpaperEmojiPrebuilt-foldable-wallpaper"   "$SYS/product/app/talkback"   "$SYS/product/priv-app/AndroidAutoStub"   "$SYS/product/priv-app/GoogleOneTimeInitializer"   "$SYS/product/priv-app/GooglePartnerSetup"   "$SYS/product/priv-app/Velvet"   "$SYS/system_ext/app/OmniJaws"   "$SYS/system_ext/priv-app/AxThemeStore"   "$SYS/system_ext/priv-app/ColumbusService"   "$SYS/system_ext/priv-app/GameSpace"   "$SYS/system_ext/priv-app/LMOFreeform"   "$SYS/system_ext/priv-app/LMOFreeformSidebar"   "$SYS/system_ext/priv-app/MagicPortraitWallpapers"

# 3. SCRIPT INIT PARA DOZE AGRESIVO (DEEP SLEEP EN 30 SEGUNDOS)
mkdir -p "$SYS/etc/init"
cat <<EOF > "$SYS/etc/init/gsi_battery.rc"
on property:sys.boot_completed=1
    exec - root root -- /system/bin/settings put global device_idle_constants inactive_to=30000,sensing_to=0,locating_to=0,location_accuracy=20.0,motion_inactive_to=0,idle_after_inactive_to=30000,idle_pending_to=30000,max_idle_pending_to=60000,idle_pending_factor=2.0,idle_to=3600000,max_idle_to=21600000,idle_factor=2.0,min_time_to_alarm=3600000,max_temp_app_whitelist_duration=30000,mms_temp_app_whitelist_duration=30000,sms_temp_app_whitelist_duration=30000
EOF
chown 0:0 "$SYS/etc/init/gsi_battery.rc"
chmod 644 "$SYS/etc/init/gsi_battery.rc"
chcon -h u:object_r:system_file:s0 "$SYS/etc/init/gsi_battery.rc" || true

# 4. OPTIMIZACION DE BATERIA, RADIOS Y FLUIDEZ EN BUILD.PROP
PROP="$SYS/product/build.prop"
[ -f "$PROP" ] || PROP="$SYS/build.prop"
cat <<EOF >> "$PROP"

# --- Optimizaciones de Bateria y Rendimiento GSI-Mod ---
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
EOF
