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

# 2. DEBLOAT SEGURO (Ahorra espacio en system y RAM en segundo plano)
rm -rf   "$SYS/app/BasicDreams"   "$SYS/app/BookmarkProvider"   "$SYS/app/BuiltInPrintService"   "$SYS/app/EasterEgg"   "$SYS/app/GooglePrintRecommendationService"   "$SYS/app/PartnerBookmarksProvider"   "$SYS/app/PrintSpooler"   "$SYS/priv-app/BuiltInPrintService"   "$SYS/priv-app/LiveWallpapersPicker"   "$SYS/product/app/Glimpse"   "$SYS/product/app/GoogleLocationHistory"   "$SYS/product/app/Jelly"   "$SYS/product/app/MarkupGoogle_v2"   "$SYS/product/app/PhotoTable"   "$SYS/product/app/SpeechServicesByGoogle"   "$SYS/product/app/WallpaperEmojiPrebuilt-foldable-wallpaper"   "$SYS/product/app/talkback"   "$SYS/product/priv-app/AndroidAutoStub"   "$SYS/product/priv-app/Velvet"   "$SYS/system_ext/priv-app/AxThemeStore"   "$SYS/system_ext/priv-app/MagicPortraitWallpapers"

# 3. OPTIMIZACION DE RENDIMIENTO, BATERIA Y FLUIDEZ
PROP="$SYS/product/build.prop"
[ -f "$PROP" ] || PROP="$SYS/build.prop"
cat <<EOF >> "$PROP"

# --- Optimizaciones GSI-Mod ---
ro.config.nocheckin=1
profiler.force_disable_err_rpt=1
profiler.force_disable_ulog=1
debug.sf.hw=1
debug.egl.hw=1
persist.sys.purgeable_assets=1
pm.sleep_mode=1
ro.ril.disable.power.collapse=0
wifi.supplicant_scan_interval=180
windowsmgr.max_events_per_sec=150
EOF
