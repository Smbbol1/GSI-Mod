package com.custom.ultrabattery;
import android.app.UiModeManager;
import android.content.ContentResolver;
import android.os.PowerManager;
import android.provider.Settings;
import android.service.quicksettings.Tile;
import android.service.quicksettings.TileService;

public class UltraTileService extends TileService {
    private static final String KEY_ULTRA = "gsi_ultra_battery_active";
    private static final String EXTREME = "vibration_disabled=true,animation_disabled=true,soundtrigger_disabled=true,fullbackup_deferred=true,keyvaluebackup_deferred=true,firehose_disabled=true,gps_mode=2,launch_boost_disabled=true,adjust_brightness_disabled=false,adjust_brightness_factor=0.4,datasaver_disabled=false,enable_night_mode=true,quick_doze_enabled=true";

    @Override
    public void onStartListening() {
        super.onStartListening();
        updateState();
    }

    @Override
    public void onClick() {
        super.onClick();
        ContentResolver cr = getContentResolver();
        boolean active = Settings.Global.getInt(cr, KEY_ULTRA, 0) == 1;
        PowerManager pm = (PowerManager) getSystemService(POWER_SERVICE);
        UiModeManager ui = (UiModeManager) getSystemService(UI_MODE_SERVICE);
        if (!active) {
            Settings.Global.putString(cr, "battery_saver_constants", EXTREME);
            Settings.Global.putInt(cr, KEY_ULTRA, 1);
            Settings.Global.putInt(cr, "gsi_cpu_pct", 30);
            Settings.Global.putInt(cr, "gsi_hibernate_req", 1);
            ContentResolver.setMasterSyncAutomatically(false);
            if (ui != null) ui.setNightMode(UiModeManager.MODE_NIGHT_YES);
            try { if (pm != null) pm.getClass().getMethod("setPowerSaveModeEnabled", boolean.class).invoke(pm, true); } catch (Exception ignored) {}
        } else {
            Settings.Global.putString(cr, "battery_saver_constants", "");
            Settings.Global.putInt(cr, KEY_ULTRA, 0);
            Settings.Global.putInt(cr, "gsi_cpu_pct", 100);
            ContentResolver.setMasterSyncAutomatically(true);
            if (ui != null) ui.setNightMode(UiModeManager.MODE_NIGHT_NO);
            try { if (pm != null) pm.getClass().getMethod("setPowerSaveModeEnabled", boolean.class).invoke(pm, false); } catch (Exception ignored) {}
        }
        updateState();
    }

    private void updateState() {
        Tile t = getQsTile();
        if (t == null) return;
        boolean active = Settings.Global.getInt(getContentResolver(), KEY_ULTRA, 0) == 1;
        t.setState(active ? Tile.STATE_ACTIVE : Tile.STATE_INACTIVE);
        t.updateTile();
    }
}
