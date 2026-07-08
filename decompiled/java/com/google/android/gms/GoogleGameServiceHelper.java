package com.google.android.gms;

import android.app.Activity;
import android.util.Log;
import android.widget.Toast;
import com.amazon.identity.auth.map.device.token.Token;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.google.android.gms.common.SignInButton;
import com.google.android.gms.games.Games;
import com.google.android.gms.games.Player;
import com.google.example.games.basegameutils.GameHelper;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import org.cocos2dx.ext.Native;
import org.hcg.IF.IF;
import org.hcg.IF.R;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class GoogleGameServiceHelper extends GameHelper implements GameHelper.GameHelperListener {
    private static String TAG = "COK GoogleGameServiceHelper";
    private boolean DEBUG_BUILD;
    boolean mIsFirstLogin;
    boolean mSetupDone;
    private SignInButton mSignInButton;
    private boolean tryOpenAchievements;
    private boolean tryOpenLeaderBoards;

    public GoogleGameServiceHelper(Activity activity) {
        super(activity, 1);
        this.DEBUG_BUILD = true;
        this.mSetupDone = false;
        this.tryOpenAchievements = false;
        this.tryOpenLeaderBoards = false;
        init();
    }

    private void init() {
        if (this.DEBUG_BUILD) {
            enableDebugLog(true);
        }
        this.mIsFirstLogin = true;
        this.mSignInButton = new SignInButton(getContext());
        if (this.mSetupDone) {
            return;
        }
        setup(this);
        this.mSetupDone = true;
    }

    private void clearOpenPanelCache() {
        this.tryOpenAchievements = false;
        this.tryOpenLeaderBoards = false;
    }

    private void handleSignInSucceeded() {
        JSONObject jsonObjLoiginfo = getJsonObjLoiginfo();
        try {
            jsonObjLoiginfo.put("msgId", "login_sucess_google");
        } catch (JSONException e) {
            e.printStackTrace();
        }
        Native.postNotification("onResponsed3rdPlatform", jsonObjLoiginfo.toString());
        if (this.tryOpenAchievements) {
            openAchievements();
        } else if (this.tryOpenLeaderBoards) {
            openLeaderBoards();
        }
    }

    private void handleSignInFailed() {
        JSONObject jsonObjLoiginfo = getJsonObjLoiginfo();
        try {
            jsonObjLoiginfo.put("msgId", "login_failed_google");
        } catch (JSONException e) {
            e.printStackTrace();
        }
        Native.postNotification("onResponsed3rdPlatform", jsonObjLoiginfo.toString());
        clearOpenPanelCache();
    }

    private void handleUnSupportedGooglePlayServices() {
        JSONObject jsonObjLoiginfo = getJsonObjLoiginfo();
        try {
            jsonObjLoiginfo.put("msgId", "login_failed_google");
            jsonObjLoiginfo.put("reason", "unsupported");
        } catch (JSONException e) {
            e.printStackTrace();
        }
        ((Activity) getContext()).runOnUiThread(new Runnable() { // from class: com.google.android.gms.GoogleGameServiceHelper.1
            @Override // java.lang.Runnable
            public void run() {
                Toast.makeText(GoogleGameServiceHelper.this.getContext(), R.string.plus_generic_error, 1).show();
            }
        });
        Native.postNotification("onResponsed3rdPlatform", jsonObjLoiginfo.toString());
        clearOpenPanelCache();
    }

    public String getLoginInfo_GoogleGameService() {
        return getJsonObjLoiginfo().toString();
    }

    private JSONObject getJsonObjLoiginfo() {
        String displayName;
        JSONObject jSONObject = new JSONObject();
        try {
            try {
                boolean z = false;
                if (isSignedIn()) {
                    Player currentPlayer = Games.Players.getCurrentPlayer(getApiClient());
                    if (currentPlayer == null) {
                        Log.w(TAG, "mGamesClient.getCurrentPlayer() is NULL!");
                        displayName = "???";
                    } else {
                        displayName = currentPlayer.getDisplayName();
                    }
                    try {
                        String currentAccountName = Games.getCurrentAccountName(getApiClient());
                        if (currentAccountName != null) {
                            jSONObject.put(Oauth2AccessToken.KEY_SCREEN_NAME, currentAccountName);
                            jSONObject.put(SDKConstants.PARAM_ACCESS_TOKEN, "");
                            z = true;
                        }
                    } catch (Exception unused) {
                    }
                    if (currentPlayer != null) {
                        String playerId = currentPlayer.getPlayerId();
                        jSONObject.put("platform", "google+");
                        jSONObject.put("displayName", displayName);
                        if (!z) {
                            jSONObject.put(Oauth2AccessToken.KEY_SCREEN_NAME, displayName);
                        }
                        jSONObject.put("userId", playerId);
                        Log.i(TAG, "SignedIn: DisplayName:" + displayName + " userName:" + playerId);
                    } else {
                        Log.i(TAG, "SignedIn: Error:");
                    }
                    jSONObject.put(Token.KEY_TOKEN, "");
                    jSONObject.put("is_connect", true);
                } else {
                    jSONObject.put("platform", "google+");
                    jSONObject.put("is_connect", false);
                }
            } catch (JSONException e) {
                e.printStackTrace();
            }
        } catch (Exception e2) {
            e2.printStackTrace();
        }
        return jSONObject;
    }

    public void signIn() {
        Log.i(TAG, "call login()");
        try {
            if (!isGooglePlayServicesAvailable()) {
                handleUnSupportedGooglePlayServices();
                return;
            }
            if (isSignedIn()) {
                signOut();
                if (this.mIsFirstLogin) {
                    this.mSignInButton.performClick();
                    beginUserInitiatedSignIn();
                    this.mIsFirstLogin = false;
                    return;
                }
                return;
            }
            this.mIsFirstLogin = false;
            this.mSignInButton.performClick();
            beginUserInitiatedSignIn();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override // com.google.example.games.basegameutils.GameHelper
    public void signOut() {
        try {
            super.signOut();
        } catch (IllegalStateException e) {
            e.printStackTrace();
        }
        JSONObject jsonObjLoiginfo = getJsonObjLoiginfo();
        try {
            jsonObjLoiginfo.put("msgId", "logout_sucess_google");
        } catch (JSONException e2) {
            e2.printStackTrace();
        }
        Native.postNotification("onResponsed3rdPlatform", jsonObjLoiginfo.toString());
        clearOpenPanelCache();
    }

    public void openAchievements() {
        clearOpenPanelCache();
        if (getApiClient().isConnected()) {
            try {
                IF.getInstance().startActivityForResult(Games.Achievements.getAchievementsIntent(getApiClient()), 3502);
                return;
            } catch (IllegalStateException e) {
                e.printStackTrace();
                return;
            }
        }
        this.tryOpenAchievements = true;
        signIn();
    }

    public void openLeaderBoards() {
        clearOpenPanelCache();
        if (getApiClient().isConnected()) {
            try {
                IF.getInstance().startActivityForResult(Games.Leaderboards.getAllLeaderboardsIntent(getApiClient()), 3602);
                return;
            } catch (IllegalStateException e) {
                e.printStackTrace();
                return;
            }
        }
        this.tryOpenLeaderBoards = true;
        signIn();
    }

    public void submitScore(int i) {
        if (getApiClient().isConnected()) {
            Log.d(TAG, "COK submitScore success");
            try {
                Games.Leaderboards.submitScore(getApiClient(), "CgkIoYzEkosJEAIQCQ", i);
                return;
            } catch (IllegalStateException e) {
                e.printStackTrace();
                return;
            }
        }
        Log.d(TAG, "COK submitScore fail");
    }

    public void unlockAchievements(String str) {
        if (getApiClient().isConnected()) {
            Log.d(TAG, "COK unlockAchievements success " + str);
            try {
                Games.Achievements.unlock(getApiClient(), str);
                return;
            } catch (IllegalStateException e) {
                e.printStackTrace();
                return;
            }
        }
        Log.d(TAG, "COK unlockAchievements fail");
    }

    @Override // com.google.example.games.basegameutils.GameHelper.GameHelperListener
    public void onSignInFailed() {
        Log.i(TAG, "onSignInFailed");
        handleSignInFailed();
    }

    @Override // com.google.example.games.basegameutils.GameHelper.GameHelperListener
    public void onSignInSucceeded() {
        Log.i(TAG, "onSignInSucceeded");
        handleSignInSucceeded();
    }
}
