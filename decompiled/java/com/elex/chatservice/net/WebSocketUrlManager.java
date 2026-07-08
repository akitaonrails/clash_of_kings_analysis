package com.elex.chatservice.net;

import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import java.util.ArrayList;
import java.util.LinkedList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class WebSocketUrlManager {
    private static final String TAG = "WebSocketUrlManager";
    private int mIndex;
    private final LinkedList<String> mList;

    private static class Instance {
        private static final WebSocketUrlManager instance = new WebSocketUrlManager();

        private Instance() {
        }
    }

    public static WebSocketUrlManager getInstance() {
        return Instance.instance;
    }

    private WebSocketUrlManager() {
        this.mList = new LinkedList<>();
    }

    public synchronized void setUrlList(List<String> list) {
        this.mIndex = 0;
        this.mList.clear();
        this.mList.addAll(list);
    }

    public synchronized boolean isEnable() {
        return !this.mList.isEmpty();
    }

    public synchronized String select() {
        int i = this.mIndex;
        if (i < 0 || i >= this.mList.size()) {
            return null;
        }
        LinkedList<String> linkedList = this.mList;
        int i2 = this.mIndex;
        this.mIndex = i2 + 1;
        return linkedList.get(i2);
    }

    public static void parse(JSONObject jSONObject) {
        try {
            JSONArray jSONArrayOptJSONArray = null;
            if (SwitchManager.isEnable(Constant.ECG_CHANGE_WEBSOCKET_URL_CONFIG_SWITCH)) {
                if (jSONObject.has("websocket")) {
                    JSONObject jSONObject2 = jSONObject.getJSONObject("websocket");
                    if (jSONObject2.has("urlArray")) {
                        jSONArrayOptJSONArray = jSONObject2.optJSONArray("urlArray");
                    }
                }
            } else if (jSONObject.has("url")) {
                JSONObject jSONObject3 = jSONObject.getJSONObject("url");
                if (jSONObject3.has("websocket")) {
                    jSONArrayOptJSONArray = jSONObject3.optJSONArray("websocket");
                }
            }
            if (jSONArrayOptJSONArray != null) {
                ArrayList arrayList = new ArrayList();
                for (int i = 0; i < jSONArrayOptJSONArray.length(); i++) {
                    String string = jSONArrayOptJSONArray.getString(i);
                    if (!TextUtils.isEmpty(string)) {
                        arrayList.add(string);
                    }
                }
                getInstance().setUrlList(arrayList);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "parse err:", e);
        }
    }
}
