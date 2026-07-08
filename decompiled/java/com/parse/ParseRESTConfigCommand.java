package com.parse;

import com.facebook.internal.NativeProtocol;
import com.parse.http.ParseHttpRequest;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
class ParseRESTConfigCommand extends ParseRESTCommand {
    public ParseRESTConfigCommand(String str, ParseHttpRequest.Method method, Map<String, ?> map, String str2) {
        super(str, method, map, str2);
    }

    public static ParseRESTConfigCommand fetchConfigCommand(String str) {
        return new ParseRESTConfigCommand("config", ParseHttpRequest.Method.GET, null, str);
    }

    public static ParseRESTConfigCommand updateConfigCommand(Map<String, ?> map, String str) {
        HashMap map2;
        if (map != null) {
            map2 = new HashMap();
            map2.put(NativeProtocol.WEB_DIALOG_PARAMS, map);
        } else {
            map2 = null;
        }
        return new ParseRESTConfigCommand("config", ParseHttpRequest.Method.PUT, map2, str);
    }
}
