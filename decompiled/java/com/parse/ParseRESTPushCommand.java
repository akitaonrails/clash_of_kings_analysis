package com.parse;

import com.parse.ParseQuery;
import com.parse.http.ParseHttpRequest;
import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.Set;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class ParseRESTPushCommand extends ParseRESTCommand {
    static final String KEY_CHANNELS = "channels";
    static final String KEY_DATA = "data";
    static final String KEY_DEVICE_TYPE = "deviceType";
    static final String KEY_EXPIRATION_INTERVAL = "expiration_interval";
    static final String KEY_EXPIRATION_TIME = "expiration_time";
    static final String KEY_WHERE = "where";

    public ParseRESTPushCommand(String str, ParseHttpRequest.Method method, Map<String, ?> map, String str2) {
        super(str, method, map, str2);
    }

    public static ParseRESTPushCommand sendPushCommand(ParseQuery.State<ParseInstallation> state, Set<String> set, String str, Long l, Long l2, JSONObject jSONObject, String str2) {
        HashMap map = new HashMap();
        if (set != null) {
            map.put(KEY_CHANNELS, new JSONArray((Collection) set));
        } else {
            if (state != null) {
                map.put(KEY_WHERE, (JSONObject) PointerEncoder.get().encode(state.constraints()));
            }
            if (str != null) {
                JSONObject jSONObject2 = new JSONObject();
                try {
                    jSONObject2.put(KEY_DEVICE_TYPE, str);
                    map.put(KEY_WHERE, jSONObject2);
                } catch (JSONException e) {
                    throw new RuntimeException(e.getMessage());
                }
            }
            if (map.size() == 0) {
                map.put(KEY_WHERE, new JSONObject());
            }
        }
        if (l != null) {
            map.put(KEY_EXPIRATION_TIME, l);
        } else if (l2 != null) {
            map.put(KEY_EXPIRATION_INTERVAL, l2);
        }
        if (jSONObject != null) {
            map.put("data", jSONObject);
        }
        return new ParseRESTPushCommand("push", ParseHttpRequest.Method.POST, map, str2);
    }
}
