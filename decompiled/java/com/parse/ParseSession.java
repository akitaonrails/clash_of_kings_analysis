package com.parse;

import bolts.Continuation;
import bolts.Task;
import com.parse.ParseObject;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

/* JADX INFO: loaded from: classes5.dex */
@ParseClassName("_Session")
public class ParseSession extends ParseObject {
    private static final String KEY_SESSION_TOKEN = "sessionToken";
    private static final String KEY_CREATED_WITH = "createdWith";
    private static final String KEY_RESTRICTED = "restricted";
    private static final String KEY_USER = "user";
    private static final String KEY_EXPIRES_AT = "expiresAt";
    private static final String KEY_INSTALLATION_ID = "installationId";
    private static final List<String> READ_ONLY_KEYS = Collections.unmodifiableList(Arrays.asList(KEY_SESSION_TOKEN, KEY_CREATED_WITH, KEY_RESTRICTED, KEY_USER, KEY_EXPIRES_AT, KEY_INSTALLATION_ID));

    @Override // com.parse.ParseObject
    boolean needsDefaultACL() {
        return false;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static ParseSessionController getSessionController() {
        return ParseCorePlugins.getInstance().getSessionController();
    }

    public static Task<ParseSession> getCurrentSessionInBackground() {
        return ParseUser.getCurrentSessionTokenAsync().onSuccessTask(new Continuation<String, Task<ParseSession>>() { // from class: com.parse.ParseSession.1
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<ParseSession> then(Task<String> task) throws Exception {
                String result = task.getResult();
                if (result != null) {
                    return ParseSession.getSessionController().getSessionAsync(result).onSuccess(new Continuation<ParseObject.State, ParseSession>() { // from class: com.parse.ParseSession.1.1
                        /* JADX WARN: Can't rename method to resolve collision */
                        @Override // bolts.Continuation
                        public ParseSession then(Task<ParseObject.State> task2) throws Exception {
                            return (ParseSession) ParseObject.from(task2.getResult());
                        }
                    });
                }
                return Task.forResult(null);
            }
        });
    }

    public static void getCurrentSessionInBackground(GetCallback<ParseSession> getCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(getCurrentSessionInBackground(), getCallback);
    }

    static Task<Void> revokeAsync(String str) {
        if (str == null || !isRevocableSessionToken(str)) {
            return Task.forResult(null);
        }
        return getSessionController().revokeAsync(str);
    }

    static Task<String> upgradeToRevocableSessionAsync(String str) {
        if (str == null || isRevocableSessionToken(str)) {
            return Task.forResult(str);
        }
        return getSessionController().upgradeToRevocable(str).onSuccess(new Continuation<ParseObject.State, String>() { // from class: com.parse.ParseSession.2
            @Override // bolts.Continuation
            public String then(Task<ParseObject.State> task) throws Exception {
                return ((ParseSession) ParseObject.from(task.getResult())).getSessionToken();
            }
        });
    }

    static boolean isRevocableSessionToken(String str) {
        return str.contains("r:");
    }

    public static ParseQuery<ParseSession> getQuery() {
        return ParseQuery.getQuery(ParseSession.class);
    }

    @Override // com.parse.ParseObject
    boolean isKeyMutable(String str) {
        return !READ_ONLY_KEYS.contains(str);
    }

    public String getSessionToken() {
        return getString(KEY_SESSION_TOKEN);
    }
}
