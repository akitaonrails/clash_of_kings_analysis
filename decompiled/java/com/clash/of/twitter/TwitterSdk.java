package com.clash.of.twitter;

import android.app.Activity;
import android.content.Intent;
import com.elex.chatservice.chatui.log.SDKLog;
import com.twitter.sdk.android.core.DefaultLogger;
import com.twitter.sdk.android.core.Result;
import com.twitter.sdk.android.core.Twitter;
import com.twitter.sdk.android.core.TwitterAuthConfig;
import com.twitter.sdk.android.core.TwitterConfig;
import com.twitter.sdk.android.core.TwitterException;
import com.twitter.sdk.android.core.TwitterSession;
import com.twitter.sdk.android.core.identity.TwitterAuthClient;
import java.lang.ref.WeakReference;

/* JADX INFO: loaded from: classes.dex */
public class TwitterSdk {
    private static final String API_KEY = "vP5fz7Mp1mtDWXTz2n85UJdZM";
    private static final String SECRET_KEY = "Ie12HgxRqrfzK9mO4iobAWgPPQgWbYoR9Ze0trp4deqZHlbV1L";
    private static final String TAG = "TwitterSdk";
    private static WeakReference<Activity> sActivityRef;
    private static TwitterAuthClient sAuthClient;

    public interface Callback {
        void failure();

        void success(TwitterSession twitterSession);
    }

    public static void initialize(Activity activity) {
        if (!isSupportTwitter()) {
            SDKLog.d(TAG, "twitter is not support");
            return;
        }
        Twitter.initialize(new TwitterConfig.Builder(activity).logger(new DefaultLogger(3)).twitterAuthConfig(new TwitterAuthConfig(API_KEY, SECRET_KEY)).debug(true).build());
        sAuthClient = new TwitterAuthClient();
        sActivityRef = new WeakReference<>(activity);
    }

    public static void wakeUpSession(final Callback callback) {
        if (!isSupportTwitter()) {
            SDKLog.d(TAG, "twitter is not support");
            return;
        }
        try {
            checkCallback(callback);
            checkActivity(sActivityRef.get());
            sAuthClient.authorize(sActivityRef.get(), new com.twitter.sdk.android.core.Callback<TwitterSession>() { // from class: com.clash.of.twitter.TwitterSdk.1
                @Override // com.twitter.sdk.android.core.Callback
                public void success(Result<TwitterSession> result) {
                    Callback callback2 = callback;
                    if (callback2 != null) {
                        callback2.success(result.data);
                    }
                }

                @Override // com.twitter.sdk.android.core.Callback
                public void failure(TwitterException twitterException) {
                    Callback callback2 = callback;
                    if (callback2 != null) {
                        callback2.failure();
                    }
                }
            });
        } catch (Exception unused) {
            if (callback != null) {
                callback.failure();
            }
        }
    }

    private static boolean isSessionValid(TwitterSession twitterSession) {
        return (twitterSession == null || twitterSession.getAuthToken() == null || twitterSession.getAuthToken().isExpired()) ? false : true;
    }

    public static void onActivityResult(int i, int i2, Intent intent) {
        if (!isSupportTwitter()) {
            SDKLog.d(TAG, "twitter is not support");
        } else if (i == sAuthClient.getRequestCode()) {
            sAuthClient.onActivityResult(i, i2, intent);
        }
    }

    private static void checkCallback(Callback callback) {
        if (callback == null) {
            throw new IllegalArgumentException("Callback is null!!!");
        }
    }

    private static void checkActivity(Activity activity) {
        if (activity == null || activity.isFinishing()) {
            throw new IllegalArgumentException("Activity is null or finish!!!");
        }
    }

    public static boolean isSupportTwitter() {
        try {
            Class.forName("com.twitter.sdk.android.core.Twitter");
            return true;
        } catch (ClassNotFoundException unused) {
            return false;
        }
    }
}
