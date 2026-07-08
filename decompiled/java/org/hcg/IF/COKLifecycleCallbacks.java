package org.hcg.IF;

import android.app.Activity;
import android.app.Application;
import android.os.Bundle;
import android.util.Log;
import com.elex.chatservice.chatui.log.SDKLog;
import com.facebook.AccessToken;
import com.facebook.AccessTokenTracker;
import com.facebook.CallbackManager;
import com.facebook.FacebookCallback;
import com.facebook.FacebookException;
import com.facebook.FacebookSdk;
import com.facebook.Profile;
import com.facebook.ProfileTracker;
import com.facebook.appevents.AppEventsLogger;
import com.facebook.login.LoginManager;
import com.facebook.login.LoginResult;
import io.branch.referral.Branch;
import org.hcg.stac.empire.sns.FBUtil;
import org.hcg.util.CommonUtil;
import org.hcg.util.GameContext;

/* JADX INFO: loaded from: classes7.dex */
public final class COKLifecycleCallbacks implements Application.ActivityLifecycleCallbacks {
    private static final String TAG = "COKLifecycleCallbacks";
    private AppEventsLogger appEventsLogger;
    private CallbackManager callbackManager;
    private ProfileTracker profileTracker;
    AccessTokenTracker tracker;

    private boolean isMainActivity(Activity activity) {
        if (activity instanceof IF) {
            return true;
        }
        SDKLog.d(TAG, "notMainActivity");
        return false;
    }

    @Override // android.app.Application.ActivityLifecycleCallbacks
    public void onActivityCreated(Activity activity, Bundle bundle) {
        SDKLog.d(TAG, "onActivityCreated");
        if (isMainActivity(activity) && GameContext.getGameInstance().facebookEnabled && FBUtil.isSupportFacebook()) {
            FacebookSdk.sdkInitialize(GameContext.getGameInstance());
            FacebookSdk.setApplicationName(SDKConfig.FB_APP_NAME);
            initProfileTracker(activity);
            initCallbackManager(activity);
            initAppEventsLogger(activity);
            AccessTokenTracker accessTokenTracker = new AccessTokenTracker() { // from class: org.hcg.IF.COKLifecycleCallbacks.1
                @Override // com.facebook.AccessTokenTracker
                protected void onCurrentAccessTokenChanged(AccessToken accessToken, AccessToken accessToken2) {
                    Log.d(COKLifecycleCallbacks.TAG, "Facebook token changed");
                    AccessToken.setCurrentAccessToken(accessToken2);
                }
            };
            this.tracker = accessTokenTracker;
            if (!accessTokenTracker.isTracking()) {
                this.tracker.startTracking();
            }
            FBUtil.createLikeButton(activity);
        }
    }

    @Override // android.app.Application.ActivityLifecycleCallbacks
    public void onActivityStarted(Activity activity) {
        SDKLog.d(TAG, "onActivityStarted");
        CommonUtil.APP_COUNT++;
        if (isMainActivity(activity)) {
            Branch.expectDelayedSessionInitialization(true);
            try {
                Jni.cancelAll();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    @Override // android.app.Application.ActivityLifecycleCallbacks
    public void onActivityResumed(Activity activity) {
        SDKLog.d(TAG, "onActivityResumed");
        if (isMainActivity(activity)) {
            try {
                String string = activity.getResources().getString(R.string.fb_app_id);
                if (GameContext.getGameInstance().facebookEnabled && FBUtil.isSupportFacebook()) {
                    AppEventsLogger.activateApp(activity.getApplication(), string);
                }
            } catch (Exception unused) {
            }
            GameContext.getGamePublisher().triggerEventAppForground();
        }
    }

    @Override // android.app.Application.ActivityLifecycleCallbacks
    public void onActivityPaused(Activity activity) {
        SDKLog.d(TAG, "onActivityPaused");
        if (isMainActivity(activity)) {
            GameContext.getGamePublisher().triggerEventAppBackground();
        }
    }

    @Override // android.app.Application.ActivityLifecycleCallbacks
    public void onActivityStopped(Activity activity) {
        SDKLog.d(TAG, "onActivityStopped");
        CommonUtil.APP_COUNT--;
        isMainActivity(activity);
    }

    @Override // android.app.Application.ActivityLifecycleCallbacks
    public void onActivitySaveInstanceState(Activity activity, Bundle bundle) {
        SDKLog.d(TAG, "onActivitySaveInstanceState");
        isMainActivity(activity);
    }

    @Override // android.app.Application.ActivityLifecycleCallbacks
    public void onActivityDestroyed(Activity activity) {
        SDKLog.d(TAG, "onActivityDestroyed");
        if (isMainActivity(activity)) {
            ProfileTracker profileTracker = this.profileTracker;
            if (profileTracker != null) {
                profileTracker.stopTracking();
            }
            AccessTokenTracker accessTokenTracker = this.tracker;
            if (accessTokenTracker == null || !accessTokenTracker.isTracking()) {
                return;
            }
            this.tracker.stopTracking();
        }
    }

    private void initProfileTracker(Activity activity) {
        if (this.profileTracker != null) {
            return;
        }
        this.profileTracker = new ProfileTracker() { // from class: org.hcg.IF.COKLifecycleCallbacks.2
            @Override // com.facebook.ProfileTracker
            protected void onCurrentProfileChanged(Profile profile, Profile profile2) {
                AccessToken currentAccessToken = AccessToken.getCurrentAccessToken();
                if (profile2 == null || currentAccessToken == null) {
                    SDKLog.d(COKLifecycleCallbacks.TAG, "fb onCurrentProfileChanged profile is null");
                    return;
                }
                SDKLog.d(COKLifecycleCallbacks.TAG, "fb onCurrentProfileChanged id " + profile2.getId());
                SDKLog.d(COKLifecycleCallbacks.TAG, "fb onCurrentProfileChanged name " + profile2.getName());
                SDKLog.d(COKLifecycleCallbacks.TAG, "fb change FBUtil.preRequest=" + FBUtil.preRequest);
                final String id = profile2.getId();
                final String name = profile2.getName();
                final String token = currentAccessToken.getToken();
                GameContext.getGameInstance().runOnGLThread(new Runnable() { // from class: org.hcg.IF.COKLifecycleCallbacks.2.1
                    @Override // java.lang.Runnable
                    public void run() {
                        FBUtil.nativeSetIsLogin(true, id, name, token);
                    }
                });
                SDKLog.d(COKLifecycleCallbacks.TAG, "fb onCurrentProfileChanged FBUtil.preRequest=" + FBUtil.preRequest);
                int i = FBUtil.preRequest;
                SDKLog.d(COKLifecycleCallbacks.TAG, "fb onCurrentProfileChanged requestType=" + i);
                if (i == 5) {
                    SDKLog.d(COKLifecycleCallbacks.TAG, "fb onCurrentProfileChanged execute feed");
                    if (FBUtil.feedType == 1 && !AccessToken.getCurrentAccessToken().getPermissions().contains("publish_actions")) {
                        FBUtil.feedType = 0;
                    }
                    FBUtil.rePublishFeedDialog();
                }
            }
        };
        FBUtil.preRequest = 0;
    }

    private void initCallbackManager(Activity activity) {
        if (this.callbackManager != null) {
            return;
        }
        this.callbackManager = CallbackManager.Factory.create();
        GameContext.getGameInstance().setCallbackManager(this.callbackManager);
        LoginManager.getInstance().registerCallback(this.callbackManager, new FacebookCallback<LoginResult>() { // from class: org.hcg.IF.COKLifecycleCallbacks.3
            @Override // com.facebook.FacebookCallback
            public void onCancel() {
            }

            @Override // com.facebook.FacebookCallback
            public void onError(FacebookException facebookException) {
            }

            @Override // com.facebook.FacebookCallback
            public void onSuccess(LoginResult loginResult) {
            }
        });
    }

    private void initAppEventsLogger(Activity activity) {
        String string;
        if (this.appEventsLogger != null) {
            return;
        }
        try {
            string = activity.getResources().getString(R.string.fb_app_id);
        } catch (Exception unused) {
            SDKLog.e(TAG, "getAppEventsLogger Exception getResources().getString");
            string = "nullerr";
        }
        this.appEventsLogger = AppEventsLogger.newLogger(GameContext.getGameInstance(), string, null);
        GameContext.getGameInstance().setAppEventsLogger(this.appEventsLogger);
    }
}
