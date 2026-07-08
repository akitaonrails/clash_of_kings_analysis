package com.parse;

import android.net.Uri;
import com.parse.http.ParseHttpRequest;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class ParseRESTAnalyticsCommand extends ParseRESTCommand {
    static final String EVENT_APP_OPENED = "AppOpened";

    public ParseRESTAnalyticsCommand(String str, ParseHttpRequest.Method method, Map<String, ?> map, String str2) {
        super(str, method, map, str2);
    }

    public static ParseRESTAnalyticsCommand trackAppOpenedCommand(String str, String str2) {
        HashMap map;
        if (str != null) {
            map = new HashMap();
            map.put("push_hash", str);
        } else {
            map = null;
        }
        return trackEventCommand(EVENT_APP_OPENED, map, str2);
    }

    public static ParseRESTAnalyticsCommand trackEventCommand(String str, JSONObject jSONObject, String str2) {
        HashMap map;
        if (jSONObject != null) {
            map = new HashMap();
            map.put("dimensions", jSONObject);
        } else {
            map = null;
        }
        return trackEventCommand(str, map, str2);
    }

    static ParseRESTAnalyticsCommand trackEventCommand(String str, Map<String, ?> map, String str2) {
        String str3 = String.format("events/%s", Uri.encode(str));
        HashMap map2 = new HashMap();
        if (map != null) {
            map2.putAll(map);
        }
        map2.put("at", NoObjectsEncoder.get().encode(new Date()));
        return new ParseRESTAnalyticsCommand(str3, ParseHttpRequest.Method.POST, map2, str2);
    }
}
