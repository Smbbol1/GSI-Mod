package com.custom.ultrabattery;
import android.app.Activity;
import android.os.Bundle;
import android.provider.Settings;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.SeekBar;
import android.widget.TextView;
import android.widget.Toast;

public class CpuControlActivity extends Activity {
    private TextView status;
    private SeekBar seek;

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        ScrollView sv = new ScrollView(this);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(48, 64, 48, 48);

        int cur = Settings.Global.getInt(getContentResolver(), "gsi_cpu_pct", 100);
        status = new TextView(this);
        status.setTextSize(18f);
        status.setPadding(0, 0, 0, 24);
        status.setText("Limite maximo actual de CPU: " + cur + "%");
        root.addView(status);

        addPreset(root, "Ultra Minimo (25% - Maxima bateria)", 25);
        addPreset(root, "Ahorro Diario (50% - Fluido y frio)", 50);
        addPreset(root, "Balanceado (75% - Uso mixto)", 75);
        addPreset(root, "Normal / Fabrica (100% - Sin limite)", 100);

        TextView lbl = new TextView(this);
        lbl.setPadding(0, 36, 0, 16);
        lbl.setText("Ajuste Personalizado de CPU (15% a 100%):");
        root.addView(lbl);

        seek = new SeekBar(this);
        seek.setMax(85);
        seek.setProgress(Math.max(0, cur - 15));
        seek.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener() {
            public void onProgressChanged(SeekBar s, int p, boolean u) {
                status.setText("Limite maximo seleccionado: " + (p + 15) + "%");
            }
            public void onStartTrackingTouch(SeekBar s) {}
            public void onStopTrackingTouch(SeekBar s) {
                applyPct(s.getProgress() + 15);
            }
        });
        root.addView(seek);

        TextView lbl2 = new TextView(this);
        lbl2.setPadding(0, 48, 0, 16);
        lbl2.setText("Gestion de Apps en Segundo Plano:");
        root.addView(lbl2);

        Button hib = new Button(this);
        hib.setText("Hibernar Apps en Segundo Plano Ahora");
        hib.setOnClickListener(v -> {
            Settings.Global.putInt(getContentResolver(), "gsi_hibernate_req", 1);
            Toast.makeText(this, "Hibernando apps en segundo plano...", Toast.LENGTH_SHORT).show();
        });
        root.addView(hib);

        sv.addView(root);
        setContentView(sv);
    }

    private void addPreset(LinearLayout root, String title, final int pct) {
        Button btn = new Button(this);
        btn.setText(title);
        btn.setOnClickListener(v -> {
            seek.setProgress(pct - 15);
            applyPct(pct);
        });
        root.addView(btn);
    }

    private void applyPct(int pct) {
        Settings.Global.putInt(getContentResolver(), "gsi_cpu_pct", pct);
        status.setText("Limite maximo actual de CPU: " + pct + "%");
        Toast.makeText(this, "CPU ajustada al " + pct + "%", Toast.LENGTH_SHORT).show();
    }
}
