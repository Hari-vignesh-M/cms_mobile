package com.example.cms;

import android.Manifest;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.net.Uri;
import android.provider.CallLog;
import android.provider.Settings;

import androidx.annotation.NonNull;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

/**
 * Exposes the device call log to Dart so the app can tell whether a call to a
 * lead really went through. Only READ_CALL_LOG is used, and only after the user
 * grants it.
 */
public class MainActivity extends FlutterActivity {
    private static final String CHANNEL = "cms/call_log";
    private static final int REQ_CALL_LOG = 4201;
    private MethodChannel.Result pendingPermission;

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine engine) {
        super.configureFlutterEngine(engine);
        new MethodChannel(engine.getDartExecutor().getBinaryMessenger(), CHANNEL)
                .setMethodCallHandler((call, result) -> {
                    switch (call.method) {
                        case "hasPermission":
                            result.success(granted());
                            break;
                        case "requestPermission":
                            if (granted()) {
                                result.success(true);
                            } else if (pendingPermission != null) {
                                result.error("busy", "Permission request in progress", null);
                            } else {
                                pendingPermission = result;
                                ActivityCompat.requestPermissions(
                                        this,
                                        new String[]{Manifest.permission.READ_CALL_LOG},
                                        REQ_CALL_LOG);
                            }
                            break;
                        case "canAskAgain":
                            result.success(ActivityCompat.shouldShowRequestPermissionRationale(
                                    this, Manifest.permission.READ_CALL_LOG));
                            break;
                        case "openSettings":
                            Intent i = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                    Uri.parse("package:" + getPackageName()));
                            startActivity(i);
                            result.success(true);
                            break;
                        case "findCalls":
                            if (!granted()) {
                                result.success(new ArrayList<>());
                                break;
                            }
                            String number = call.argument("number");
                            Number since = call.argument("since");
                            result.success(findCalls(number, since == null ? 0L : since.longValue()));
                            break;
                        default:
                            result.notImplemented();
                    }
                });
    }

    private boolean granted() {
        return ContextCompat.checkSelfPermission(this, Manifest.permission.READ_CALL_LOG)
                == PackageManager.PERMISSION_GRANTED;
    }

    @Override
    public void onRequestPermissionsResult(int code, @NonNull String[] perms, @NonNull int[] results) {
        super.onRequestPermissionsResult(code, perms, results);
        if (code == REQ_CALL_LOG && pendingPermission != null) {
            pendingPermission.success(results.length > 0 && results[0] == PackageManager.PERMISSION_GRANTED);
            pendingPermission = null;
        }
    }

    private static String tail(String raw) {
        if (raw == null) return "";
        String d = raw.replaceAll("[^0-9]", "");
        return d.length() > 10 ? d.substring(d.length() - 10) : d;
    }

    /** Calls to [number] at or after [since] (epoch ms), newest first. */
    private List<Map<String, Object>> findCalls(String number, long since) {
        List<Map<String, Object>> out = new ArrayList<>();
        String want = tail(number);
        if (want.isEmpty()) return out;
        try (Cursor c = getContentResolver().query(
                CallLog.Calls.CONTENT_URI,
                new String[]{CallLog.Calls.NUMBER, CallLog.Calls.TYPE,
                        CallLog.Calls.DURATION, CallLog.Calls.DATE},
                CallLog.Calls.DATE + " >= ?",
                new String[]{String.valueOf(since)},
                CallLog.Calls.DATE + " DESC")) {
            if (c == null) return out;
            while (c.moveToNext()) {
                if (!want.equals(tail(c.getString(0)))) continue;
                Map<String, Object> m = new HashMap<>();
                m.put("type", c.getInt(1));
                m.put("duration", c.getLong(2));
                m.put("date", c.getLong(3));
                out.add(m);
            }
        } catch (SecurityException ignored) {
        }
        return out;
    }
}
