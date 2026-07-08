package org.hcg.stac.empire.sns;

import android.app.AlertDialog;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.net.Uri;
import android.os.Bundle;
import android.util.Log;
import android.widget.Toast;
import com.appcoins.sdk.billing.analytics.AnalyticsSuperLabels;
import com.clash.of.share.ShareContent;
import com.clash.of.share.ShareManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.image.AsyncImageLoader;
import com.elex.chatservice.image.ImageLoaderListener;
import com.elex.chatservice.model.LanguageManager;
import com.facebook.AccessToken;
import com.facebook.FacebookCallback;
import com.facebook.FacebookException;
import com.facebook.FacebookOperationCanceledException;
import com.facebook.GraphRequest;
import com.facebook.GraphResponse;
import com.facebook.HttpMethod;
import com.facebook.appevents.AppEventsConstants;
import com.facebook.appevents.AppEventsLogger;
import com.facebook.internal.WebDialog;
import com.facebook.login.LoginManager;
import com.facebook.share.Sharer;
import com.facebook.share.internal.ShareConstants;
import com.facebook.share.model.AppInviteContent;
import com.facebook.share.model.GameRequestContent;
import com.facebook.share.model.ShareLinkContent;
import com.facebook.share.model.SharePhoto;
import com.facebook.share.model.SharePhotoContent;
import com.facebook.share.widget.AppInviteDialog;
import com.facebook.share.widget.GameRequestDialog;
import com.facebook.share.widget.LikeView;
import com.facebook.share.widget.ShareDialog;
import com.google.android.gms.fitness.FitnessStatusCodes;
import com.google.firebase.analytics.FirebaseAnalytics;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.math.BigDecimal;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Currency;
import net.sf.json.xml.JSONTypes;
import org.apache.commons.lang3.StringUtils;
import org.cocos2dx.ext.Device;
import org.cocos2dx.ext.Native;
import org.hcg.IF.IF;
import org.hcg.IF.SDKConfig;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes7.dex */
public class FBUtil {
    private static int REQUEST_CANCEl = 3;
    private static int REQUEST_ERROR = 2;
    public static int REQUEST_SUCESS = 1;
    private static String TAG = "COK_FBUtil";
    private static boolean _inFeedDialogue = false;
    public static String feedCaption = "";
    public static String feedLink = "";
    public static String feedLinkDesc = "";
    public static String feedName = "";
    public static String feedPicURL = "";
    public static String feedRef = "";
    public static int feedType = 0;
    private static LikeView likeView = null;
    public static Bitmap newmap = null;
    public static int preRequest = 0;
    public static Bitmap scendBitmap = null;
    public static String sharePicDialog = "";
    public static String sharePicURL = "";

    public static void addEventToGoogle(String str, String str2) {
    }

    public static void checkIsGameFans_FB() {
    }

    public static native void nativeFbDialogResult(int i);

    public static native void nativeSendFriendsList(String str);

    public static native void nativeSendHeadImgUrl(String str);

    public static native void nativeSendInviteFriendsList(String str);

    public static native void nativeSendRequestFriendsList(String str);

    public static native void nativeSetFBUID(String str);

    public static native void nativeSetFeedDialogResult(int i);

    public static native void nativeSetIsFBFan(boolean z);

    public static native void nativeSetIsLogin(boolean z, String str, String str2, String str3);

    public static native void nativeSetRequestResult(int i, String str);

    public static boolean Login() {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "Login: fail due to facebookEnabled false");
            return false;
        }
        if (AccessToken.getCurrentAccessToken() != null) {
            if (AccessToken.getCurrentAccessToken().isExpired()) {
                Log.d("FacebookLogin", "token is expired");
                LoginManager.getInstance().logOut();
            } else if (AccessToken.getCurrentAccessToken().isDataAccessExpired()) {
                Log.d("FacebookLogin", "token data is expired");
                LoginManager.getInstance().logOut();
            }
        } else {
            Log.d("FacebookLogin", "token is null");
        }
        try {
            LoginManager.getInstance().logInWithReadPermissions(IF.getInstance(), Arrays.asList("public_profile"));
            return true;
        } catch (Exception e) {
            Log.d(TAG, "Login exception: " + e.getMessage());
            return false;
        }
    }

    public static void showLike() {
        pressLikeButton();
    }

    public static void createLikeButton(Context context) {
        if (likeView == null) {
            LikeView likeView2 = new LikeView(context);
            likeView = likeView2;
            likeView2.setObjectIdAndType("https://www.facebook.com/Clash.Of.Kings.Game", null);
            likeView.setVisibility(8);
            likeView.setForegroundColor(-10475520);
        }
    }

    public static boolean pressLikeButton() {
        LikeView likeView2 = likeView;
        if (likeView2 == null) {
            return false;
        }
        likeView2.performClick();
        return true;
    }

    public static void hideLike() {
        if (likeView != null) {
            IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.1
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        FBUtil.likeView.setVisibility(8);
                    } catch (Exception unused) {
                    }
                }
            });
        }
    }

    public static LikeView getLikeView(Context context) {
        return likeView;
    }

    private void sendRequestDialog() {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "sendRequestDialog: fail due to facebookEnabled false");
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("message", "Learn how to make your Android apps social");
        new WebDialog.Builder(IF.getInstance(), "apprequest", bundle).setOnCompleteListener(new WebDialog.OnCompleteListener() { // from class: org.hcg.stac.empire.sns.FBUtil.2
            @Override // com.facebook.internal.WebDialog.OnCompleteListener
            public void onComplete(Bundle bundle2, FacebookException facebookException) {
                if (facebookException != null) {
                    if (facebookException instanceof FacebookOperationCanceledException) {
                        FBUtil.showToast("Request cancelled");
                        return;
                    } else {
                        FBUtil.showToast("Network Error");
                        return;
                    }
                }
                if (bundle2.getString(ShareConstants.WEB_DIALOG_RESULT_PARAM_REQUEST_ID) != null) {
                    FBUtil.showToast("Request sent");
                } else {
                    FBUtil.showToast("Request cancelled");
                }
            }
        }).build().show();
    }

    public static void callFacebookLogout() {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "callFacebookLogout: fail due to facebookEnabled false");
        } else {
            LoginManager.getInstance().logOut();
        }
    }

    public static void getFriendsList() {
        Log.d(TAG, " static getFriendsList");
        if (isLogin()) {
            makeFriendsRequest();
        }
    }

    public static void inviteFriends() {
        Log.d(TAG, " call inviteFriends");
        if (isLogin()) {
            Log.d(TAG, "makeInviteFriendsRequest");
            makeInviteFriendsRequest();
        }
    }

    public static void getAppRequestList() {
        Log.d(TAG, " static getAppRequestList");
        if (isLogin()) {
            getAppRequestFriends();
        }
    }

    public static void requestForMeInfo() {
        Log.d(TAG, " call requestForMeInfo");
        if (isLogin()) {
            Log.d(TAG, "makeRequestMe");
            makeRequestMe();
        }
    }

    public static void appInvite(final String str) {
        Log.d(TAG, " call appInvite");
        if (isLogin()) {
            IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.3
                @Override // java.lang.Runnable
                public void run() {
                    Log.d(FBUtil.TAG, "run appInvite");
                    if (AppInviteDialog.canShow()) {
                        AppInviteDialog.show(IF.getInstance(), new AppInviteContent.Builder().setApplinkUrl(str).build());
                    }
                }
            });
        } else {
            Log.d(TAG, "facebook not login");
        }
    }

    public static void showFansWall() {
        IF.getInstance().startActivity(new Intent("android.intent.action.VIEW", Uri.parse("https://www.facebook.com/Clash.of.Kings.fans")));
    }

    private static void makeFriendsRequest() {
        Log.d(TAG, "fb makeFriendsRequest");
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.4
            @Override // java.lang.Runnable
            public void run() {
                GraphRequest.newMyFriendsRequest(AccessToken.getCurrentAccessToken(), new GraphRequest.GraphJSONArrayCallback() { // from class: org.hcg.stac.empire.sns.FBUtil.4.1
                    @Override // com.facebook.GraphRequest.GraphJSONArrayCallback
                    public void onCompleted(JSONArray jSONArray, GraphResponse graphResponse) {
                        try {
                            Log.d(FBUtil.TAG, "fb makeFriendsRequest response " + graphResponse.toString());
                            if (graphResponse != null && graphResponse.getError() != null) {
                                Log.d(FBUtil.TAG, "fb makeFriendsRequest error ");
                            } else if (jSONArray != null) {
                                Log.d(FBUtil.TAG, "fb friends count " + jSONArray.length());
                                if (jSONArray.length() > 0) {
                                    final String string = jSONArray.toString();
                                    IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.4.1.1
                                        @Override // java.lang.Runnable
                                        public void run() {
                                            FBUtil.nativeSendFriendsList(string);
                                        }
                                    });
                                }
                            }
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                    }
                }).executeAsync();
            }
        });
    }

    private static void makeInviteFriendsRequest() {
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.5
            @Override // java.lang.Runnable
            public void run() {
                Log.d(FBUtil.TAG, "fb makeInviteFriendsRequest run");
                GraphRequest.newMyFriendsRequest(AccessToken.getCurrentAccessToken(), new GraphRequest.GraphJSONArrayCallback() { // from class: org.hcg.stac.empire.sns.FBUtil.5.1
                    @Override // com.facebook.GraphRequest.GraphJSONArrayCallback
                    public void onCompleted(JSONArray jSONArray, GraphResponse graphResponse) {
                        Log.d(FBUtil.TAG, "fb makeInviteFriendsRequest fbAllFriendPojs");
                        try {
                            Log.d(FBUtil.TAG, "fb Invite friends response " + graphResponse.toString());
                            if (graphResponse != null && graphResponse.getError() != null) {
                                Log.d(FBUtil.TAG, "fb Invite error ");
                            } else if (jSONArray != null) {
                                Log.d(FBUtil.TAG, "fb Invite friends count " + jSONArray.length());
                                if (jSONArray.length() > 0) {
                                    final String string = jSONArray.toString();
                                    IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.5.1.1
                                        @Override // java.lang.Runnable
                                        public void run() {
                                            FBUtil.nativeSendInviteFriendsList(string);
                                        }
                                    });
                                }
                            }
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                        Log.d(FBUtil.TAG, "fb Invite friends token " + AccessToken.getCurrentAccessToken());
                    }
                }).executeAsync();
            }
        });
    }

    public static void sendFriendRequest(final ArrayList<FBFriendPoj> arrayList, final String str, final String str2) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "isLogin: fail due to facebookEnabled false");
        } else {
            IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.6
                @Override // java.lang.Runnable
                public void run() {
                    if (!FBUtil.isLogin()) {
                        Log.d(FBUtil.TAG, "facebook not login");
                        return;
                    }
                    Log.d(FBUtil.TAG, "fb sendFriendRequest ftype=" + str2);
                    ArrayList arrayList2 = new ArrayList();
                    for (int i = 0; i < arrayList.size(); i++) {
                        arrayList2.add(((FBFriendPoj) arrayList.get(i)).getUserid());
                    }
                    new GameRequestDialog(IF.getInstance()).registerCallback(IF.getInstance().getCallbackManager(), new FacebookCallback<GameRequestDialog.Result>() { // from class: org.hcg.stac.empire.sns.FBUtil.6.1
                        @Override // com.facebook.FacebookCallback
                        public void onCancel() {
                            Log.d(FBUtil.TAG, "Canceled");
                        }

                        @Override // com.facebook.FacebookCallback
                        public void onError(FacebookException facebookException) {
                            Log.d(FBUtil.TAG, String.format("Error: %s", facebookException.toString()));
                        }

                        @Override // com.facebook.FacebookCallback
                        public void onSuccess(GameRequestDialog.Result result) {
                            Log.d(FBUtil.TAG, "Success!");
                            Log.d(FBUtil.TAG, "fb " + result.getRequestId());
                            final String requestId = result.getRequestId();
                            Log.d(FBUtil.TAG, "fb friends invite request id= " + requestId);
                            if (requestId == null || requestId.equals("")) {
                                return;
                            }
                            IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.6.1.1
                                @Override // java.lang.Runnable
                                public void run() {
                                    FBUtil.nativeSetRequestResult(FBUtil.REQUEST_SUCESS, requestId);
                                }
                            });
                        }
                    });
                    String str3 = str2;
                    if (str3 != null && str3.equals("1")) {
                        GameRequestContent gameRequestContentBuild = new GameRequestContent.Builder().setMessage(str).setObjectId("739067812873207").setActionType(GameRequestContent.ActionType.SEND).setRecipients(arrayList2).build();
                        if (GameRequestDialog.canShow()) {
                            GameRequestDialog.show(IF.getInstance(), gameRequestContentBuild);
                        }
                        Log.d(FBUtil.TAG, "fb params send object_id=739067812873207");
                    } else {
                        String str4 = str2;
                        if (str4 != null && str4.equals("2")) {
                            GameRequestContent gameRequestContentBuild2 = new GameRequestContent.Builder().setMessage(str).setObjectId("426169294209352").setActionType(GameRequestContent.ActionType.ASKFOR).setRecipients(arrayList2).build();
                            if (GameRequestDialog.canShow()) {
                                GameRequestDialog.show(IF.getInstance(), gameRequestContentBuild2);
                            }
                            Log.d(FBUtil.TAG, "fb params askfor object_id=426169294209352");
                        } else if (arrayList.size() <= 0) {
                            GameRequestContent gameRequestContentBuild3 = new GameRequestContent.Builder().setMessage(str).build();
                            if (GameRequestDialog.canShow()) {
                                GameRequestDialog.show(IF.getInstance(), gameRequestContentBuild3);
                            }
                            Log.d(FBUtil.TAG, "fb filters =app_non_users");
                        } else {
                            GameRequestContent gameRequestContentBuild4 = new GameRequestContent.Builder().setMessage(str).setRecipients(arrayList2).build();
                            if (GameRequestDialog.canShow()) {
                                GameRequestDialog.show(IF.getInstance(), gameRequestContentBuild4);
                            }
                            Log.d(FBUtil.TAG, "fb else send");
                        }
                    }
                    Log.d(FBUtil.TAG, "fb send ids =" + arrayList2);
                }
            });
        }
    }

    private static void getAppRequestFriends() {
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.7
            @Override // java.lang.Runnable
            public void run() {
                Log.d(FBUtil.TAG, "fb getAppRequestFriends run");
                GraphRequest.newMyFriendsRequest(AccessToken.getCurrentAccessToken(), new GraphRequest.GraphJSONArrayCallback() { // from class: org.hcg.stac.empire.sns.FBUtil.7.1
                    @Override // com.facebook.GraphRequest.GraphJSONArrayCallback
                    public void onCompleted(JSONArray jSONArray, GraphResponse graphResponse) {
                        try {
                            Log.d(FBUtil.TAG, "fb getAppRequestFriends response " + graphResponse.toString());
                            if (graphResponse != null && graphResponse.getError() != null) {
                                Log.d(FBUtil.TAG, "fb AppRequestFriends error ");
                            } else if (jSONArray != null) {
                                final String string = jSONArray.toString();
                                Log.d(FBUtil.TAG, "fb AppRequestFriends friends count " + jSONArray.length());
                                if (jSONArray.length() > 0) {
                                    IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.7.1.1
                                        @Override // java.lang.Runnable
                                        public void run() {
                                            FBUtil.nativeSendRequestFriendsList(string);
                                        }
                                    });
                                }
                            }
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                    }
                }).executeAsync();
            }
        });
    }

    private static void showDialogWithoutNotificationBar(String str, Bundle bundle) {
        if (isLogin()) {
            new WebDialog.Builder(IF.getInstance(), "apprequest", bundle).setOnCompleteListener(new WebDialog.OnCompleteListener() { // from class: org.hcg.stac.empire.sns.FBUtil.8
                @Override // com.facebook.internal.WebDialog.OnCompleteListener
                public void onComplete(Bundle bundle2, FacebookException facebookException) {
                    if (facebookException != null) {
                        Log.d(FBUtil.TAG, "fb friends invite error " + facebookException.toString());
                        if (facebookException instanceof FacebookOperationCanceledException) {
                            IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.8.1
                                @Override // java.lang.Runnable
                                public void run() {
                                    FBUtil.nativeSetRequestResult(FBUtil.REQUEST_CANCEl, "");
                                }
                            });
                            return;
                        } else {
                            IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.8.2
                                @Override // java.lang.Runnable
                                public void run() {
                                    FBUtil.nativeSetRequestResult(FBUtil.REQUEST_ERROR, "");
                                }
                            });
                            return;
                        }
                    }
                    Log.d(FBUtil.TAG, "fb friends invite result " + bundle2.toString());
                    final String string = bundle2.getString(ShareConstants.WEB_DIALOG_RESULT_PARAM_REQUEST_ID);
                    Log.d(FBUtil.TAG, "fb friends invite request id= " + string);
                    if (string != null && !string.equals("")) {
                        IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.8.3
                            @Override // java.lang.Runnable
                            public void run() {
                                FBUtil.nativeSetRequestResult(FBUtil.REQUEST_SUCESS, string);
                            }
                        });
                    } else {
                        IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.8.4
                            @Override // java.lang.Runnable
                            public void run() {
                                FBUtil.nativeSetRequestResult(FBUtil.REQUEST_CANCEl, string);
                            }
                        });
                    }
                }
            }).build().show();
        }
    }

    public static boolean isLogin() {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "isLogin: fail due to facebookEnabled false");
            return false;
        }
        if (AccessToken.getCurrentAccessToken() == null) {
            Log.d(TAG, "fb not login");
            return false;
        }
        if (!AccessToken.getCurrentAccessToken().isExpired()) {
            return true;
        }
        Log.d(TAG, "fb token expired");
        callFacebookLogout();
        return false;
    }

    public static boolean facebookHasGranted(String str) {
        if (IF.getInstance().facebookEnabled && isSupportFacebook()) {
            return isLogin() && AccessToken.getCurrentAccessToken().getPermissions().contains(str);
        }
        Log.d(TAG, "facebookHasGranted: fail due to facebookEnabled false");
        return false;
    }

    public static void fbShareMessenger(String str, String str2, String str3, String str4, String str5, int i, int i2) {
        Log.d(TAG, "fb fbShareMessenger start");
        ShareContent shareContent = new ShareContent(7, str3, str4, str, str2, str5, i2);
        ShareManager.create(shareContent, null).share(shareContent);
    }

    public static void facebookPostAction(final String str, final String str2, final String str3) {
        Log.d(TAG, "fb facebookPostAction");
        if (!isLogin()) {
            Log.d(TAG, "fb facebookPostAction not login ");
            return;
        }
        final Bundle bundle = new Bundle();
        bundle.putString(str2, str3);
        bundle.putString("fb:explicitly_shared", "true");
        Integer.toString(feedType);
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.9
            @Override // java.lang.Runnable
            public void run() {
                try {
                    String str4 = "me/clash-of-kings:" + str;
                    Log.d(FBUtil.TAG, "fb postAction  actionLink=" + str4);
                    Log.d(FBUtil.TAG, "fb postAction  actionType=" + str2);
                    Log.d(FBUtil.TAG, "fb postAction  actionObject=" + str3);
                    new GraphRequest(AccessToken.getCurrentAccessToken(), str4, bundle, HttpMethod.POST, new GraphRequest.Callback() { // from class: org.hcg.stac.empire.sns.FBUtil.9.1
                        @Override // com.facebook.GraphRequest.Callback
                        public void onCompleted(GraphResponse graphResponse) {
                            try {
                                Log.d(FBUtil.TAG, "fb postAction response" + graphResponse.toString());
                            } catch (Exception e) {
                                e.printStackTrace();
                            }
                            Log.d(FBUtil.TAG, "fb postAction  end");
                        }
                    }).executeAsync();
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        });
    }

    public static void facebookPostMethod(final String str, final String str2, final String str3, String str4, String str5, String str6) {
        Log.d(TAG, "fb facebookPfacebookPostMethodostAction");
        if (!isLogin()) {
            Log.d(TAG, "fb facebookPostMethod not login ");
            return;
        }
        final Bundle bundle = new Bundle();
        bundle.putString(str2, str3);
        if (str4 != null && !str4.equals("")) {
            bundle.putString(str4, str5);
        }
        bundle.putString("fb:explicitly_shared", "true");
        bundle.putString("caption", SDKConfig.FB_APP_NAME);
        bundle.putString("ref", str6);
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.10
            @Override // java.lang.Runnable
            public void run() {
                try {
                    String str7 = "me/" + str;
                    Log.d(FBUtil.TAG, "fb facebookPostMethod  method=" + str7);
                    Log.d(FBUtil.TAG, "fb facebookPostMethod  objectType=" + str2);
                    Log.d(FBUtil.TAG, "fb facebookPostMethod  objectValue=" + str3);
                    new GraphRequest(AccessToken.getCurrentAccessToken(), str7, bundle, HttpMethod.POST, new GraphRequest.Callback() { // from class: org.hcg.stac.empire.sns.FBUtil.10.1
                        @Override // com.facebook.GraphRequest.Callback
                        public void onCompleted(GraphResponse graphResponse) {
                            try {
                                Log.d(FBUtil.TAG, "fb facebookPostMethod response" + graphResponse.toString());
                            } catch (Exception e) {
                                e.printStackTrace();
                            }
                            Log.d(FBUtil.TAG, "fb facebookPostMethod  end");
                        }
                    }).executeAsync();
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        });
    }

    public static void showToast(final String str) {
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.11
            @Override // java.lang.Runnable
            public void run() {
                Toast.makeText(IF.getInstance(), str, 1).show();
            }
        });
    }

    public static void showToast(int i) {
        final String string = IF.getInstance().getString(i);
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.12
            @Override // java.lang.Runnable
            public void run() {
                Toast.makeText(IF.getInstance(), string, 1).show();
            }
        });
    }

    public static void rePublishFeedDialog() {
        Log.d(TAG, "fb rePublishFeedDialog execute feed");
        publishFeedDialog(feedName, feedCaption, feedLink, feedLinkDesc, feedPicURL, feedType, feedRef);
    }

    public static void publishFeedDialog(String str, String str2, String str3, String str4, String str5, final int i, String str6) {
        feedName = str;
        feedCaption = str2;
        feedLinkDesc = str4;
        feedLink = str3;
        feedPicURL = str5;
        feedType = i;
        feedRef = str6;
        Log.d(TAG, "fb publishFeedDialog start");
        if (_inFeedDialogue) {
            return;
        }
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "publishFeedDialog: fail due to facebookEnabled false");
            return;
        }
        if (!isLogin()) {
            Log.d(TAG, "fb publishFeedDialog not login ");
            preRequest = 5;
            Login();
            return;
        }
        if (!AccessToken.getCurrentAccessToken().getPermissions().contains("publish_actions")) {
            Log.d(TAG, "fb publishFeedDialog have no permission publish_actions");
        }
        Log.d(TAG, "fb publishFeedDialog ");
        _inFeedDialogue = true;
        final Bundle bundle = new Bundle();
        bundle.putString("name", str);
        bundle.putString("caption", str2);
        bundle.putString("description", str4);
        bundle.putString("link", str3);
        bundle.putString("ref", str6);
        bundle.putString("picture", str5);
        String string = Integer.toString(feedType);
        Log.d(TAG, "fb push feed feedType=" + string);
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.13
            @Override // java.lang.Runnable
            public void run() {
                ShareLinkContent shareLinkContentBuild;
                try {
                    if ((FBUtil.feedType != 1 || !AccessToken.getCurrentAccessToken().getPermissions().contains("publish_actions")) && i != 2) {
                        Log.d(FBUtil.TAG, "fb execute ShareDialog");
                        boolean unused = FBUtil._inFeedDialogue = false;
                        ShareDialog shareDialog = new ShareDialog(IF.getInstance());
                        shareDialog.registerCallback(IF.getInstance().getCallbackManager(), new FacebookCallback<Sharer.Result>() { // from class: org.hcg.stac.empire.sns.FBUtil.13.2
                            @Override // com.facebook.FacebookCallback
                            public void onCancel() {
                                Log.d(FBUtil.TAG, "fb Canceled");
                                JniController.getInstance().excuteJNIVoidMethod("notifyShareResult", new Object[]{Integer.valueOf(FBUtil.REQUEST_CANCEl), 1});
                            }

                            @Override // com.facebook.FacebookCallback
                            public void onError(FacebookException facebookException) {
                                Log.d(FBUtil.TAG, String.format("fb Error: %s", facebookException.toString()));
                                JniController.getInstance().excuteJNIVoidMethod("notifyShareResult", new Object[]{Integer.valueOf(FBUtil.REQUEST_ERROR), 1});
                            }

                            @Override // com.facebook.FacebookCallback
                            public void onSuccess(Sharer.Result result) {
                                Log.d(FBUtil.TAG, "fb Success!" + result);
                                JniController.getInstance().excuteJNIVoidMethod("notifyShareResult", new Object[]{Integer.valueOf(FBUtil.REQUEST_SUCESS), 1});
                            }
                        });
                        if (FBUtil.feedType == 0 && StringUtils.isEmpty(FBUtil.feedPicURL) && StringUtils.isEmpty(FBUtil.feedRef)) {
                            shareLinkContentBuild = new ShareLinkContent.Builder().setContentDescription(FBUtil.feedLinkDesc).setContentTitle(FBUtil.feedCaption).setContentUrl(Uri.parse(FBUtil.feedLink)).build();
                        } else {
                            shareLinkContentBuild = new ShareLinkContent.Builder().setContentDescription(FBUtil.feedLinkDesc).setContentTitle(FBUtil.feedCaption).setImageUrl(Uri.parse(FBUtil.feedPicURL)).setContentUrl(Uri.parse(FBUtil.feedLink)).setRef(FBUtil.feedRef).build();
                        }
                        if (shareDialog.canShow(shareLinkContentBuild)) {
                            Log.d(FBUtil.TAG, "fb execute ShareDialog show");
                            ShareDialog.show(IF.getInstance(), shareLinkContentBuild);
                            if (FBUtil.feedType == 1) {
                                IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.13.3
                                    @Override // java.lang.Runnable
                                    public void run() {
                                        FBUtil.nativeSetFeedDialogResult(FBUtil.REQUEST_SUCESS);
                                    }
                                });
                                return;
                            }
                            return;
                        }
                        return;
                    }
                    Log.d(FBUtil.TAG, "fb push feed feedType=");
                    new GraphRequest(AccessToken.getCurrentAccessToken(), "me/feed", bundle, HttpMethod.POST, new GraphRequest.Callback() { // from class: org.hcg.stac.empire.sns.FBUtil.13.1
                        @Override // com.facebook.GraphRequest.Callback
                        public void onCompleted(GraphResponse graphResponse) {
                            boolean unused2 = FBUtil._inFeedDialogue = false;
                            try {
                                Log.d(FBUtil.TAG, "fb push feed response" + graphResponse.toString());
                                if (graphResponse != null && graphResponse.getError() == null && i == 1) {
                                    IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.13.1.1
                                        @Override // java.lang.Runnable
                                        public void run() {
                                            FBUtil.nativeSetFeedDialogResult(FBUtil.REQUEST_SUCESS);
                                        }
                                    });
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            }
                            Log.d(FBUtil.TAG, "fb push feed end");
                        }
                    }).executeAsync();
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        });
        preRequest = 0;
    }

    private static Bitmap downloadPhoto(String str) {
        Log.d(TAG, "downloadPhoto");
        try {
            HttpURLConnection httpURLConnection = (HttpURLConnection) new URL(str).openConnection();
            httpURLConnection.setRequestMethod("GET");
            httpURLConnection.setConnectTimeout(FitnessStatusCodes.NEEDS_OAUTH_PERMISSIONS);
            httpURLConnection.connect();
            InputStream inputStream = httpURLConnection.getInputStream();
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            byte[] bArr = new byte[1024];
            while (true) {
                int i = inputStream.read(bArr);
                if (i != -1) {
                    byteArrayOutputStream.write(bArr, 0, i);
                } else {
                    byte[] byteArray = byteArrayOutputStream.toByteArray();
                    byteArrayOutputStream.close();
                    inputStream.close();
                    return BitmapFactory.decodeByteArray(byteArray, 0, byteArray.length);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public static void SharePhotos(String str, String str2) {
        sharePicURL = str;
        sharePicDialog = str2;
        Log.d(TAG, "fb SharePhotos start");
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "SharePhotos: fail due to facebookEnabled false");
            return;
        }
        if (str.indexOf("http") != -1) {
            Bitmap bitmapDownloadPhoto = downloadPhoto(sharePicURL);
            newmap = bitmapDownloadPhoto;
            if (bitmapDownloadPhoto == null) {
                Log.d(TAG, "SharePhotos err : newmap is null");
                return;
            } else {
                sharePhotoToFB();
                return;
            }
        }
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.14
            @Override // java.lang.Runnable
            public void run() {
                if (FBUtil.sharePicURL.indexOf(";") != -1) {
                    String[] strArrSplit = FBUtil.sharePicURL.split("\\;");
                    AsyncImageLoader.getInstance().loadBitmapFromStore(strArrSplit[1], new ImageLoaderListener() { // from class: org.hcg.stac.empire.sns.FBUtil.14.1
                        @Override // com.elex.chatservice.image.ImageLoaderListener
                        public void onImageLoaded(Bitmap bitmap) {
                            if (bitmap == null) {
                                Log.d(FBUtil.TAG, "SharePhotos err : newmap is null");
                            } else {
                                FBUtil.scendBitmap = bitmap;
                            }
                        }
                    });
                    AsyncImageLoader.getInstance().loadBitmapFromStore(strArrSplit[0], new ImageLoaderListener() { // from class: org.hcg.stac.empire.sns.FBUtil.14.2
                        @Override // com.elex.chatservice.image.ImageLoaderListener
                        public void onImageLoaded(Bitmap bitmap) {
                            if (bitmap == null) {
                                Log.d(FBUtil.TAG, "SharePhotos err : newmap is null");
                            } else {
                                FBUtil.newmap = bitmap;
                                FBUtil.sharePhotoToFB();
                            }
                        }
                    });
                    return;
                }
                AsyncImageLoader.getInstance().loadBitmapFromStore(FBUtil.sharePicURL, new ImageLoaderListener() { // from class: org.hcg.stac.empire.sns.FBUtil.14.3
                    @Override // com.elex.chatservice.image.ImageLoaderListener
                    public void onImageLoaded(Bitmap bitmap) {
                        if (bitmap == null) {
                            Log.d(FBUtil.TAG, "SharePhotos err : newmap is null");
                        } else {
                            FBUtil.newmap = bitmap;
                            FBUtil.sharePhotoToFB();
                        }
                    }
                });
            }
        });
    }

    public static void sharePhotoToFB() {
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.15
            @Override // java.lang.Runnable
            public void run() {
                SharePhotoContent sharePhotoContentBuild;
                Log.d(FBUtil.TAG, "fb download pic url===>" + FBUtil.sharePicURL);
                try {
                    Log.d(FBUtil.TAG, "fb execute SharePhotos");
                    ShareDialog shareDialog = new ShareDialog(IF.getInstance());
                    shareDialog.registerCallback(IF.getInstance().getCallbackManager(), new FacebookCallback<Sharer.Result>() { // from class: org.hcg.stac.empire.sns.FBUtil.15.1
                        @Override // com.facebook.FacebookCallback
                        public void onCancel() {
                            Log.d(FBUtil.TAG, "facebook Canceled");
                            FBUtil.nativeFbDialogResult(FBUtil.REQUEST_CANCEl);
                            JniController.getInstance().excuteJNIVoidMethod("notifyShareResult", new Object[]{Integer.valueOf(FBUtil.REQUEST_CANCEl), 1});
                        }

                        @Override // com.facebook.FacebookCallback
                        public void onError(FacebookException facebookException) {
                            Log.d(FBUtil.TAG, String.format("facebook Error: %s", facebookException.toString()));
                            FBUtil.nativeFbDialogResult(FBUtil.REQUEST_ERROR);
                            JniController.getInstance().excuteJNIVoidMethod("notifyShareResult", new Object[]{Integer.valueOf(FBUtil.REQUEST_ERROR), 1});
                        }

                        @Override // com.facebook.FacebookCallback
                        public void onSuccess(Sharer.Result result) {
                            Log.d(FBUtil.TAG, "facebook Success!" + result);
                            FBUtil.nativeFbDialogResult(FBUtil.REQUEST_SUCESS);
                            JniController.getInstance().excuteJNIVoidMethod("notifyShareResult", new Object[]{Integer.valueOf(FBUtil.REQUEST_SUCESS), 1});
                        }
                    });
                    SharePhoto sharePhotoBuild = new SharePhoto.Builder().setBitmap(FBUtil.newmap).build();
                    if (FBUtil.scendBitmap != null) {
                        SharePhoto sharePhotoBuild2 = new SharePhoto.Builder().setBitmap(FBUtil.scendBitmap).build();
                        ArrayList arrayList = new ArrayList();
                        arrayList.add(sharePhotoBuild);
                        arrayList.add(sharePhotoBuild2);
                        sharePhotoContentBuild = new SharePhotoContent.Builder().addPhotos(arrayList).build();
                    } else {
                        sharePhotoContentBuild = new SharePhotoContent.Builder().addPhoto(sharePhotoBuild).build();
                    }
                    Log.d(FBUtil.TAG, "newmap.getWidth()==" + FBUtil.newmap.getWidth() + ",newmap.getHeight()==" + FBUtil.newmap.getHeight());
                    if (shareDialog.canShow(sharePhotoContentBuild)) {
                        Log.d(FBUtil.TAG, "fb execute ShareDialog show");
                        shareDialog.show(sharePhotoContentBuild);
                    } else {
                        new AlertDialog.Builder(IF.getContext()).setMessage(LanguageManager.getLangByKey("132198")).show();
                        FBUtil.nativeFbDialogResult(FBUtil.REQUEST_CANCEl);
                        Native.postNotification("fb_app_not_install", null);
                        Log.d(FBUtil.TAG, "fb app not install");
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        });
    }

    public static void fbEventCompletedRegistration() {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "fbEventCompletedRegistration: fail due to facebookEnabled false");
            return;
        }
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        String strNativeGetFBOrderId = Native.nativeGetFBOrderId(0, Native.nativeGetUID());
        Bundle bundle = new Bundle();
        bundle.putString(AppEventsConstants.EVENT_PARAM_ORDER_ID, strNativeGetFBOrderId);
        appEventsLogger.logEvent(AppEventsConstants.EVENT_NAME_COMPLETED_REGISTRATION, bundle);
    }

    public static void fbEventCompletedTutorial() {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "fbEventCompletedTutorial: fail due to facebookEnabled false");
            return;
        }
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        appEventsLogger.logEvent(AppEventsConstants.EVENT_NAME_COMPLETED_TUTORIAL);
    }

    public static void fbEventAchievedLevel(int i) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "fbEventAchievedLevel: fail due to facebookEnabled false");
            return;
        }
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString(AppEventsConstants.EVENT_PARAM_LEVEL, String.valueOf(i));
        appEventsLogger.logEvent(AppEventsConstants.EVENT_NAME_ACHIEVED_LEVEL, bundle);
    }

    public static void fbEventPromotion(String str, String str2) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "fbEventPromotion: fail due to facebookEnabled false");
            return;
        }
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("type", str);
        bundle.putString("promotion", str2);
        appEventsLogger.logEvent("promotion", bundle);
    }

    public static void fbEventPurchase(String str, String str2, String str3) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "fbEventPurchase: fail due to facebookEnabled false");
            return;
        }
        String strNativeGetFBOrderId = Native.nativeGetFBOrderId(1, str3);
        Bundle bundle = new Bundle();
        bundle.putString(AppEventsConstants.EVENT_PARAM_ORDER_ID, strNativeGetFBOrderId);
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        appEventsLogger.logPurchase(BigDecimal.valueOf(Float.parseFloat(str)), Currency.getInstance("USD"), bundle);
    }

    public static void appPurchaseItem(int i, int i2, int i3, int i4, String str, int i5, int i6, int i7, String str2) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appPurchaseItem: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appPurchaseItem");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("type", String.valueOf(i));
        bundle.putString("user_level", String.valueOf(i2));
        bundle.putString("castle_level", String.valueOf(i3));
        bundle.putString(FirebaseAnalytics.Param.ITEM_ID, String.valueOf(i4));
        bundle.putString(FirebaseAnalytics.Param.ITEM_NAME, str);
        bundle.putString("item_price", String.valueOf(i5));
        bundle.putString("item_count", String.valueOf(i6));
        bundle.putString("spend", String.valueOf(i7));
        bundle.putString("entrance", str2);
        appEventsLogger.logEvent("Purchase_Item", i7, bundle);
    }

    public static void appEventShareLog(String str, int i, int i2, String str2) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appEventShareLog: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appEventShareLog");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("realm", str);
        bundle.putString("user_level", String.valueOf(i));
        bundle.putString("castle_level", String.valueOf(i2));
        bundle.putString("share_content", str2);
        appEventsLogger.logEvent("Share", bundle);
    }

    public static void appEventFBEntrance(String str) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appEventFBEntrance: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appEventFBEntrance");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("FacebookEntrance", str);
        appEventsLogger.logEvent("FacebookEntrance", bundle);
    }

    public static void appEventSpeedUp(int i, int i2, int i3, int i4) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appEventSpeedUp: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appEventSpeedUp");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("user_level", String.valueOf(i));
        bundle.putString("castle_level", String.valueOf(i2));
        bundle.putString("type", String.valueOf(i3));
        bundle.putString("spend", String.valueOf(i4));
        appEventsLogger.logEvent("SpeedUp", bundle);
    }

    public static void appEventGiftPackage(String str, String str2, int i, int i2, int i3) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appEventGiftPackage: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appEventGiftPackage");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("package_entracnce", str);
        bundle.putString(AnalyticsSuperLabels.GAME_PACKAGE_NAME, str2);
        bundle.putString("package_id", String.valueOf(i));
        bundle.putString("user_level", String.valueOf(i3));
        bundle.putString("user_castle", String.valueOf(i2));
        appEventsLogger.logEvent("appEventGiftPackage", bundle);
    }

    public static void appEventHireWorker(int i, int i2) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appEventHireWorker: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appEventHireWorker");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("user_level", String.valueOf(i2));
        bundle.putString("user_castle", String.valueOf(i));
        appEventsLogger.logEvent("HireWorker", bundle);
    }

    public static void appEventLevelUp(int i) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appEventLevelUp: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appEventLevelUp");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("user_level_up", String.valueOf(i));
        appEventsLogger.logEvent("LevelUp", bundle);
    }

    public static void appEventSdCardUnAvable(String str) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appEventSdCardUnAvable: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appEventSdCardUnAvable");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("type", str);
        appEventsLogger.logEvent("SdcardUnavalbe", bundle);
    }

    public static void appEventException(String str, String str2, String str3, String str4) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appEventException: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appEventException " + str + " " + str2);
        System.out.println("appEventException: " + str + " " + str2 + " " + str3 + " " + str4);
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString(JSONTypes.FUNCTION, Device.getVersionName() + " " + Device.getVersionCode() + " " + str2 + " " + str4);
        bundle.putString("cause", str3);
        bundle.putString("message", str4);
        StringBuilder sb = new StringBuilder("Exception_");
        sb.append(str);
        appEventsLogger.logEvent(sb.toString(), bundle);
    }

    public static void appEventMessage(String str, String... strArr) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appEventMessage: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appEventMessage " + str);
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        for (int i = 0; i < strArr.length; i += 2) {
            int i2 = i + 1;
            if (i2 < strArr.length) {
                bundle.putString(strArr[i], strArr[i2]);
            }
        }
        appEventsLogger.logEvent(str, bundle);
    }

    public static void appEventValue(String str, Object... objArr) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appEventValue: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appEventValue " + str);
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        for (int i = 0; i < objArr.length; i += 2) {
            int i2 = i + 1;
            if (i2 < objArr.length) {
                String str2 = (String) objArr[i];
                Object obj = objArr[i2];
                if (obj instanceof Integer) {
                    bundle.putInt(str2, ((Integer) obj).intValue());
                } else if (obj instanceof Long) {
                    bundle.putLong(str2, ((Long) obj).longValue());
                } else if (obj instanceof String) {
                    bundle.putString(str2, (String) obj);
                }
            }
        }
        appEventsLogger.logEvent(str, bundle);
    }

    public static void appEventAllianceHonorExchange(String str, int i, int i2, int i3, int i4) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appEventAllianceHonorExchange: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appEventGiftPackage");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("alliance_item_name", str);
        bundle.putString("alliance_item_id", String.valueOf(i));
        bundle.putString("user_level", String.valueOf(i3));
        bundle.putString("user_castle", String.valueOf(i2));
        bundle.putString("user_alliance_level", String.valueOf(i4));
        appEventsLogger.logEvent("AllianceHonorExchange", bundle);
    }

    public static void appEventAllianceScoreUsage(String str, int i, int i2) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appEventAllianceScoreUsage: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appEventAllianceScoreUsage");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("alliance_item_name", str);
        bundle.putString("alliance_item_id", String.valueOf(i));
        bundle.putString("user_alliance_level", String.valueOf(i2));
        appEventsLogger.logEvent("AllianceScoreUsage", bundle);
    }

    public static void appEventCityEffect(int i, int i2) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "appEventCityEffect: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "appEventCityEffect");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("user_castle", String.valueOf(i));
        bundle.putString("user_level", String.valueOf(i2));
        appEventsLogger.logEvent("cityEffect", bundle);
    }

    private static void makeRequestMe() {
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.16
            @Override // java.lang.Runnable
            public void run() {
                Log.d(FBUtil.TAG, "fb makeRequestMe run");
                GraphRequest.newMeRequest(AccessToken.getCurrentAccessToken(), new GraphRequest.GraphJSONObjectCallback() { // from class: org.hcg.stac.empire.sns.FBUtil.16.1
                    @Override // com.facebook.GraphRequest.GraphJSONObjectCallback
                    public void onCompleted(JSONObject jSONObject, GraphResponse graphResponse) {
                        if (graphResponse.getError() != null) {
                            return;
                        }
                        Log.d(FBUtil.TAG, "fb makeRequestMe id" + jSONObject.optString("id"));
                        final String strOptString = jSONObject.optString("id");
                        IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.stac.empire.sns.FBUtil.16.1.1
                            @Override // java.lang.Runnable
                            public void run() {
                                FBUtil.nativeSetFBUID(strOptString);
                            }
                        });
                    }
                }).executeAsync();
            }
        });
    }

    public static void questStageRd_pop(String str) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "questStageRd_pop: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "questStageRd_pop");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str);
        appEventsLogger.logEvent("questStageRd_pop", bundle);
    }

    public static void questStageRd_click(String str) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "questStageRd_click: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "questStageRd_click");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str);
        appEventsLogger.logEvent("questStageRd_click", bundle);
    }

    public static void alOrder_open_m(String str) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "alOrder_open_m: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "alOrder_open_m");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str);
        appEventsLogger.logEvent("alOrder_open_m", bundle);
    }

    public static void alOrder_open_w(String str) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "alOrder_open_w: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "alOrder_open_w");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str);
        appEventsLogger.logEvent("alOrder_open_w", bundle);
    }

    public static void alOrder_cmd(String str, String str2) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "alOrder_cmd: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "alOrder_cmd");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str2);
        appEventsLogger.logEvent(str, bundle);
    }

    public static void newPlayer_7rwd_pop(String str) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "newPlayer_7rwd_pop: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "newPlayer_7rwd_pop");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str);
        appEventsLogger.logEvent("newPlayer_7rwd_pop", bundle);
    }

    public static void newPlayer_7rwd_click(String str) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "newPlayer_7rwd_click: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "newPlayer_7rwd_click");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str);
        appEventsLogger.logEvent("newPlayer_7rwd_click", bundle);
    }

    public static void newplayer_7rwd(String str, String str2) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "newplayer_7rwd: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "newplayer_7rwd");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str2);
        appEventsLogger.logEvent(str, bundle);
    }

    public static void loginDay_7rwd_pop(String str) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "loginDay_7rwd_pop: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "loginDay_7rwd_pop");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str);
        appEventsLogger.logEvent("loginDay_7rwd_pop", bundle);
    }

    public static void loginDay_7rwd_click(String str) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "loginDay_7rwd_click: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "loginDay_7rwd_click");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str);
        appEventsLogger.logEvent("loginDay_7rwd_click", bundle);
    }

    public static void loginDay_7rwd(String str, String str2) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "loginDay_7rwd: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "loginDay_7rwd");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str2);
        appEventsLogger.logEvent(str, bundle);
    }

    public static void joinAllianceTip_close(String str) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "joinAllianceTip_close: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "joinAllianceTip_close");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str);
        appEventsLogger.logEvent("joinAllianceTip_close", bundle);
    }

    public static void joinAllianceTip_open(String str) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "joinAllianceTip_open: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "joinAllianceTip_open");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str);
        appEventsLogger.logEvent("joinAllianceTip_open", bundle);
    }

    public static void joinAllianceTip_join(String str) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "joinAllianceTip_join: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, "joinAllianceTip_join");
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str);
        appEventsLogger.logEvent("joinAllianceTip_join", bundle);
    }

    public static void addEventToFaceBook(String str, String str2) {
        if (!IF.getInstance().facebookEnabled || !isSupportFacebook()) {
            Log.d(TAG, "joinAllianceTip_join: fail due to facebookEnabled false");
            return;
        }
        Log.d(TAG, str);
        AppEventsLogger appEventsLogger = IF.getInstance().getAppEventsLogger();
        if (appEventsLogger == null) {
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("player_uuid", str2);
        appEventsLogger.logEvent(str, bundle);
    }

    public static boolean isSupportFacebook() {
        try {
            Class.forName("com.facebook.FacebookSdk");
            return true;
        } catch (ClassNotFoundException unused) {
            SDKLog.d(TAG, "Facebook sdk is not implemented");
            return false;
        }
    }
}
