#!/bin/bash
# Menambahkan widget layar utama 2x1 "dzikirmu hari ini" ke proyek Android hasil `cap add android`.
# Jalankan dari folder utama repo, SESUDAH `npx cap add android` dan SESUDAH MainActivity.java disalin.
set -e

APP=android/app/src/main
PKG=$APP/java/com/ahmad/tasbih
mkdir -p "$PKG" "$APP/res/layout" "$APP/res/xml" "$APP/res/drawable"

cat > "$PKG/WidgetBridge.java" <<'EOF'
package com.ahmad.tasbih;

import android.content.Context;
import android.content.SharedPreferences;
import android.webkit.JavascriptInterface;

public class WidgetBridge {
    private final Context ctx;

    public WidgetBridge(Context c) {
        ctx = c.getApplicationContext();
    }

    @JavascriptInterface
    public void setToday(int total, String label, String date) {
        SharedPreferences sp = ctx.getSharedPreferences("tasbih_widget", Context.MODE_PRIVATE);
        sp.edit().putInt("total", total).putString("label", label).putString("date", date).apply();
        TodayWidget.refresh(ctx);
    }
}
EOF

cat > "$PKG/TodayWidget.java" <<'EOF'
package com.ahmad.tasbih;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.widget.RemoteViews;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

public class TodayWidget extends AppWidgetProvider {

    @Override
    public void onUpdate(Context c, AppWidgetManager m, int[] ids) {
        for (int id : ids) m.updateAppWidget(id, build(c));
    }

    public static void refresh(Context c) {
        AppWidgetManager m = AppWidgetManager.getInstance(c);
        int[] ids = m.getAppWidgetIds(new ComponentName(c, TodayWidget.class));
        for (int id : ids) m.updateAppWidget(id, build(c));
    }

    static RemoteViews build(Context c) {
        SharedPreferences sp = c.getSharedPreferences("tasbih_widget", Context.MODE_PRIVATE);
        String today = new SimpleDateFormat("yyyy-MM-dd", Locale.US).format(new Date());
        int total = today.equals(sp.getString("date", "")) ? sp.getInt("total", 0) : 0;
        String label = sp.getString("label", "dzikirmu hari ini");

        RemoteViews v = new RemoteViews(c.getPackageName(), R.layout.widget_today);
        v.setTextViewText(R.id.w_label, label);
        v.setTextViewText(R.id.w_total, String.valueOf(total));

        Intent i = new Intent(c, MainActivity.class);
        i.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_SINGLE_TOP);
        v.setOnClickPendingIntent(R.id.w_root,
            PendingIntent.getActivity(c, 0, i, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE));
        return v;
    }
}
EOF

cat > "$APP/res/layout/widget_today.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/w_root"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:orientation="vertical"
    android:gravity="center_horizontal"
    android:padding="6dp"
    android:background="@drawable/widget_bg">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="horizontal"
        android:gravity="center_vertical">

        <ImageView
            android:layout_width="14dp"
            android:layout_height="14dp"
            android:src="@drawable/widget_spark_l" />

        <TextView
            android:id="@+id/w_label"
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_weight="1"
            android:gravity="center"
            android:text="dzikirmu hari ini"
            android:textColor="#FFF1CC"
            android:textSize="16sp"
            android:textStyle="bold"
            android:autoSizeTextType="uniform"
            android:autoSizeMinTextSize="9sp"
            android:autoSizeMaxTextSize="18sp"
            android:maxLines="1" />

        <ImageView
            android:layout_width="14dp"
            android:layout_height="14dp"
            android:src="@drawable/widget_spark_r" />
    </LinearLayout>

    <FrameLayout
        android:layout_width="match_parent"
        android:layout_height="0dp"
        android:layout_weight="1"
        android:layout_marginTop="2dp">

        <ImageView
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:scaleType="fitCenter"
            android:src="@drawable/widget_ring" />

        <TextView
            android:id="@+id/w_total"
            android:layout_width="56dp"
            android:layout_height="56dp"
            android:layout_gravity="center"
            android:gravity="center"
            android:text="0"
            android:textColor="#FFF3D6"
            android:textSize="36sp"
            android:textStyle="bold"
            android:autoSizeTextType="uniform"
            android:autoSizeMinTextSize="10sp"
            android:autoSizeMaxTextSize="40sp"
            android:maxLines="1" />
    </FrameLayout>
</LinearLayout>
EOF

cat > "$APP/res/drawable/widget_bg.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#0A1836" />
    <corners android:radius="22dp" />
</shape>
EOF

cat > "$APP/res/drawable/widget_ring.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="100dp" android:height="100dp"
    android:viewportWidth="100" android:viewportHeight="100">
    <path android:pathData="M44.00,9.00 a6,6 0 1,0 12,0 a6,6 0 1,0 -12,0 Z M64.50,14.49 a6,6 0 1,0 12,0 a6,6 0 1,0 -12,0 Z M79.51,29.50 a6,6 0 1,0 12,0 a6,6 0 1,0 -12,0 Z M85.00,50.00 a6,6 0 1,0 12,0 a6,6 0 1,0 -12,0 Z M79.51,70.50 a6,6 0 1,0 12,0 a6,6 0 1,0 -12,0 Z M64.50,85.51 a6,6 0 1,0 12,0 a6,6 0 1,0 -12,0 Z M44.00,91.00 a6,6 0 1,0 12,0 a6,6 0 1,0 -12,0 Z M23.50,85.51 a6,6 0 1,0 12,0 a6,6 0 1,0 -12,0 Z M8.49,70.50 a6,6 0 1,0 12,0 a6,6 0 1,0 -12,0 Z M3.00,50.00 a6,6 0 1,0 12,0 a6,6 0 1,0 -12,0 Z M8.49,29.50 a6,6 0 1,0 12,0 a6,6 0 1,0 -12,0 Z M23.50,14.49 a6,6 0 1,0 12,0 a6,6 0 1,0 -12,0 Z" android:fillColor="#FCD272" />
</vector>
EOF

cat > "$APP/res/drawable/widget_spark_l.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:pathData="M3,3 L10,9 M1,15 L9,17" android:strokeColor="#FCD272" android:strokeWidth="2.6" android:strokeLineCap="round" android:fillColor="#00000000" />
</vector>
EOF

cat > "$APP/res/drawable/widget_spark_r.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:pathData="M21,3 L14,9 M23,15 L15,17" android:strokeColor="#FCD272" android:strokeWidth="2.6" android:strokeLineCap="round" android:fillColor="#00000000" />
</vector>
EOF

cat > "$APP/res/xml/widget_today_info.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:minWidth="110dp"
    android:minHeight="40dp"
    android:targetCellWidth="2"
    android:targetCellHeight="1"
    android:updatePeriodMillis="1800000"
    android:initialLayout="@layout/widget_today"
    android:resizeMode="horizontal|vertical"
    android:widgetCategory="home_screen" />
EOF

# Daftarkan receiver widget di AndroidManifest.xml dan sambungkan jembatan di MainActivity.java
python3 - <<'PY'
import re

mp = 'android/app/src/main/AndroidManifest.xml'
m = open(mp, encoding='utf-8').read()
if 'android.permission.VIBRATE' not in m:
    m = m.replace('<application', '<uses-permission android:name="android.permission.VIBRATE" />\n    <application', 1)
    open(mp, 'w', encoding='utf-8').write(m)
if 'TodayWidget' not in m:
    rec = ('    <receiver android:name=".TodayWidget" android:exported="true">\n'
           '        <intent-filter><action android:name="android.appwidget.action.APPWIDGET_UPDATE" /></intent-filter>\n'
           '        <meta-data android:name="android.appwidget.provider" android:resource="@xml/widget_today_info" />\n'
           '    </receiver>\n')
    if '</application>' not in m:
        raise SystemExit('ERROR: </application> tidak ditemukan di AndroidManifest.xml')
    m = m.replace('</application>', rec + '    </application>', 1)
    open(mp, 'w', encoding='utf-8').write(m)

jp = 'android/app/src/main/java/com/ahmad/tasbih/MainActivity.java'
j = open(jp, encoding='utf-8').read()
if 'AndroidWidget' not in j:
    x = re.search(r'super\.onCreate\([^;]*\);', j)
    if not x:
        raise SystemExit('ERROR: super.onCreate tidak ditemukan di MainActivity.java')
    add = ('\n        try { getBridge().getWebView().addJavascriptInterface(new WidgetBridge(this), "AndroidWidget"); }'
           ' catch (Exception e) { }')
    j = j[:x.end()] + add + j[x.end():]
    open(jp, 'w', encoding='utf-8').write(j)
print('Widget Dzikir hari ini terpasang')
PY
