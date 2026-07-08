package com.parse;

import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import java.io.File;
import java.io.IOException;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class PushRouter {
    private static final String LEGACY_STATE_LOCATION = "pushState";
    private static int MAX_HISTORY_LENGTH = 10;
    private static final String STATE_LOCATION = "push";
    private static final String TAG = "com.parse.ParsePushRouter";
    private static PushRouter instance;
    private final File diskState;
    private final PushHistory history;

    public static synchronized PushRouter getInstance() {
        if (instance == null) {
            instance = pushRouterFromState(new File(ParsePlugins.get().getFilesDir(), STATE_LOCATION), new File(ParsePlugins.get().getParseDir(), LEGACY_STATE_LOCATION), MAX_HISTORY_LENGTH);
        }
        return instance;
    }

    static synchronized void resetInstance() {
        ParseFileUtils.deleteQuietly(new File(ParsePlugins.get().getFilesDir(), STATE_LOCATION));
        instance = null;
    }

    static PushRouter pushRouterFromState(File file, File file2, int i) {
        boolean z;
        JSONObject jSONFileQuietly;
        JSONObject jSONFileQuietly2 = readJSONFileQuietly(file);
        PushHistory pushHistory = new PushHistory(i, jSONFileQuietly2 != null ? jSONFileQuietly2.optJSONObject("history") : null);
        if (pushHistory.getLastReceivedTimestamp() != null || (jSONFileQuietly = readJSONFileQuietly(file2)) == null) {
            z = false;
        } else {
            String strOptString = jSONFileQuietly.optString("lastTime", null);
            if (strOptString != null) {
                pushHistory.setLastReceivedTimestamp(strOptString);
            }
            z = true;
        }
        PushRouter pushRouter = new PushRouter(file, pushHistory);
        if (z) {
            pushRouter.saveStateToDisk();
            ParseFileUtils.deleteQuietly(file2);
        }
        return pushRouter;
    }

    private static JSONObject readJSONFileQuietly(File file) {
        if (file != null) {
            try {
                return ParseFileUtils.readFileToJSONObject(file);
            } catch (IOException | JSONException unused) {
            }
        }
        return null;
    }

    private PushRouter(File file, PushHistory pushHistory) {
        this.diskState = file;
        this.history = pushHistory;
    }

    synchronized JSONObject toJSON() throws JSONException {
        JSONObject jSONObject;
        jSONObject = new JSONObject();
        jSONObject.put("history", this.history.toJSON());
        return jSONObject;
    }

    private synchronized void saveStateToDisk() {
        try {
            ParseFileUtils.writeJSONObjectToFile(this.diskState, toJSON());
        } catch (IOException | JSONException e) {
            PLog.e(TAG, "Unexpected error when serializing push state to " + this.diskState, e);
        }
    }

    public synchronized String getLastReceivedTimestamp() {
        return this.history.getLastReceivedTimestamp();
    }

    public synchronized boolean handlePush(String str, String str2, String str3, JSONObject jSONObject) {
        if (!ParseTextUtils.isEmpty(str) && !ParseTextUtils.isEmpty(str2)) {
            if (!this.history.tryInsertPush(str, str2)) {
                return false;
            }
            saveStateToDisk();
            Bundle bundle = new Bundle();
            bundle.putString(ParsePushBroadcastReceiver.KEY_PUSH_CHANNEL, str3);
            if (jSONObject == null) {
                bundle.putString(ParsePushBroadcastReceiver.KEY_PUSH_DATA, "{}");
            } else {
                bundle.putString(ParsePushBroadcastReceiver.KEY_PUSH_DATA, jSONObject.toString());
            }
            Intent intent = new Intent(ParsePushBroadcastReceiver.ACTION_PUSH_RECEIVE);
            intent.putExtras(bundle);
            Context applicationContext = Parse.getApplicationContext();
            intent.setPackage(applicationContext.getPackageName());
            applicationContext.sendBroadcast(intent);
            return true;
        }
        return false;
    }
}
