package com.naver.glink.android.sdk.api.request;

import android.os.Build;
import com.google.gson.GsonBuilder;
import com.naver.glink.android.sdk.ChannelCodes;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.configure.SdkBuildPhase;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public class VideoPlayLogRequests {

    public static class PlayLogResponse extends Response {
    }

    public static Request<PlayLogResponse> sendPlayLogRequest(String str) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put(ChannelCodes.PORTUGUESE, "plug_a");
        mapDefaultParameters.put("inout", "in");
        mapDefaultParameters.put("os", "android");
        mapDefaultParameters.put("stp", "0");
        mapDefaultParameters.put("vt", "");
        mapDefaultParameters.put("cc", "");
        mapDefaultParameters.put("pv", "2.0.0");
        mapDefaultParameters.put("d", Build.MODEL);
        mapDefaultParameters.put("osv", String.valueOf(Build.VERSION.RELEASE));
        mapDefaultParameters.put("vid", str);
        String json = new GsonBuilder().create().toJson(mapDefaultParameters);
        HashMap map = new HashMap();
        map.put("p", json);
        return post("/pc.nhn", map, PlayLogResponse.class);
    }

    private static <T extends Response> Request<T> get(String str, Map<String, String> map, Class<T> cls) {
        return request(0, str, map, cls);
    }

    private static <T extends Response> Request<T> post(String str, Map<String, String> map, Class<T> cls) {
        return request(1, str, map, cls);
    }

    private static <T extends Response> Request<T> request(int i, String str, Map<String, String> map, Class<T> cls) {
        if (c.d().c.g == null) {
            return null;
        }
        return new Request<>(Builders.VideoPlayLogBuilder(i, c.d().c.g, str, map, null, cls), 10000);
    }

    static Map<String, String> defaultParameters() {
        HashMap map = new HashMap();
        map.put("sid", String.valueOf(getServiceId()));
        return map;
    }

    private static int getServiceId() {
        return c.d().b == SdkBuildPhase.DEV ? 22027 : 2027;
    }
}
