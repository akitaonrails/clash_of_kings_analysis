package com.bi.demo.net;

import android.text.TextUtils;
import android.util.Log;
import java.util.HashMap;
import java.util.Map;
import org.json.JSONException;
import org.json.JSONObject;
import sfs2x.client.requests.GenericMessageRequest;

/* JADX INFO: loaded from: classes.dex */
public class JsonUtils {
    public static boolean getRC(String response) {
        int i;
        try {
            i = new JSONObject(response).getInt(GenericMessageRequest.KEY_RECIPIENT);
        } catch (JSONException e) {
            e.printStackTrace();
            i = -1;
        }
        return i == 0;
    }

    public static int getRCValue(String response) {
        if (!TextUtils.isEmpty(response)) {
            try {
                return new JSONObject(response).getInt(GenericMessageRequest.KEY_RECIPIENT);
            } catch (JSONException e) {
                e.printStackTrace();
            }
        }
        return -1;
    }

    public static String getMsg(String response) {
        try {
            return new JSONObject(response).getString("msg");
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public static String getContentJson(String action, HashMap<String, Object> normalData) {
        if (action != null && !action.equals("")) {
            JSONObject jSONObject = new JSONObject();
            JSONObject jSONObject2 = new JSONObject();
            if (normalData != null) {
                for (Map.Entry<String, Object> entry : normalData.entrySet()) {
                    try {
                        jSONObject.put(entry.getKey(), entry.getValue());
                    } catch (JSONException e) {
                        e.printStackTrace();
                    }
                }
            }
            try {
                jSONObject2.put(action, jSONObject);
                return jSONObject2.toString();
            } catch (JSONException e2) {
                e2.printStackTrace();
                return null;
            }
        }
        Log.e("BISDK BiService", "action must be not null!");
        return null;
    }
}
