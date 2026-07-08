package com.parse;

import bolts.Task;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

/* JADX INFO: loaded from: classes5.dex */
public final class ParseAnonymousUtils {
    static final String AUTH_TYPE = "anonymous";

    public static boolean isLinked(ParseUser parseUser) {
        return parseUser.isLinked(AUTH_TYPE);
    }

    public static Task<ParseUser> logInInBackground() {
        return ParseUser.logInWithInBackground(AUTH_TYPE, getAuthData());
    }

    public static void logIn(LogInCallback logInCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(logInInBackground(), logInCallback);
    }

    static Map<String, String> getAuthData() {
        HashMap map = new HashMap();
        map.put("id", UUID.randomUUID().toString());
        return map;
    }

    private ParseAnonymousUtils() {
    }
}
