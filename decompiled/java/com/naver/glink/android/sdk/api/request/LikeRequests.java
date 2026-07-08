package com.naver.glink.android.sdk.api.request;

import android.text.TextUtils;
import com.amazon.identity.auth.map.device.token.Token;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.GResponses;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.login.neoid.NeoIdSdkManager;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public class LikeRequests {
    public static final String LIKE_REACTION_TYPE = "like";

    public static Request<GResponses.LikeCountResponse> likeCountRequest(int i) {
        return get(contentsPath(i), defaultParameters(null), GResponses.LikeCountResponse.class);
    }

    public static Request<GResponses.LikeResponse> likeRequest(int i, GResponses.LikeCountResponse likeCountResponse) {
        Map<String, String> mapDefaultParameters = defaultParameters(likeCountResponse);
        mapDefaultParameters.put("suppress_response_codes", "true");
        mapDefaultParameters.put("_method", "POST");
        return get(contentsPath(i), mapDefaultParameters, GResponses.LikeResponse.class);
    }

    public static Request<GResponses.LikeResponse> deleteLikeRequest(int i, GResponses.LikeCountResponse likeCountResponse) {
        Map<String, String> mapDefaultParameters = defaultParameters(likeCountResponse);
        mapDefaultParameters.put("suppress_response_codes", "true");
        mapDefaultParameters.put("_method", "DELETE");
        return get(contentsPath(i), mapDefaultParameters, GResponses.LikeResponse.class);
    }

    private static String contentsId(int i) {
        return c.d().e.f131a + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + CacheRequests.getChannelId() + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + i;
    }

    private static String categoryId() {
        return String.valueOf(CacheRequests.getChannelId());
    }

    static String contentsPath(int i) {
        return "/like_neoid/v1/services/glink/contents/" + contentsId(i);
    }

    private static <T extends Response> Request<T> get(String str, Map<String, String> map, Class<T> cls) {
        return request(0, str, map, cls);
    }

    private static <T extends Response> Request<T> request(int i, String str, Map<String, String> map, Class<T> cls) {
        return new Request<>(Builders.likeBuilder(i, c.d().c.d + "/plug", str, map, null, cls), 10000);
    }

    static Map<String, String> defaultParameters(GResponses.LikeCountResponse likeCountResponse) {
        HashMap map = new HashMap();
        map.put("consumerKey", c.d().e.b);
        String strD = NeoIdSdkManager.d();
        if (!TextUtils.isEmpty(strD)) {
            map.put(Token.KEY_TOKEN, strD);
            map.put("snsCode", com.naver.glink.android.sdk.login.neoid.c.b(c.k()));
        }
        map.put("reactionType", LIKE_REACTION_TYPE);
        map.put("categoryId", categoryId());
        if (likeCountResponse != null) {
            map.put("isPostTimeline", "false");
            map.put("guestToken", likeCountResponse.guestToken);
            map.put("timestamp", likeCountResponse.timestamp);
        }
        return map;
    }
}
