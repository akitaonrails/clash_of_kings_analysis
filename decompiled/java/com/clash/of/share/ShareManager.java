package com.clash.of.share;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.text.TextUtils;
import android.util.Log;
import com.clash.of.share.IShare;
import com.clash.of.twitter.TwitterSdk;
import com.clash.of.vk.VkShareUtil;
import com.clash.of.weibo.WeiBoSdk;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.Executor;
import java.util.concurrent.Executors;
import java.util.concurrent.ThreadFactory;

/* JADX INFO: loaded from: classes.dex */
public class ShareManager {
    private static final String AUTHORITY_CLASHOFKINGS = "clashofkings";
    private static final String AUTHORITY_INVITATION = "invitation";
    private static final String FACEBOOK = "faceBook";
    private static final String INVITATION_CODE = "code";
    private static final String INVITATION_PLATFORM = "pf";
    private static final String SCHEME_COK = "cok";
    public static final int SHARE_CANCEL = 3;
    public static final int SHARE_FACEBOOK = 1;
    public static final int SHARE_FAILED = 2;
    public static final int SHARE_MESSAGER = 7;
    public static final int SHARE_SUCCESS = 1;
    public static final int SHARE_TWITTER = 6;
    public static final int SHARE_VK = 5;
    public static final int SHARE_WECHAT = 2;
    public static final int SHARE_WECHAT_MOMEENT = 4;
    public static final int SHARE_WEIBO = 3;
    private static final String TAG = "ShareManager";
    private static final String TWITTER = "twitter";
    private static final String VK = "vk";
    private static final String WECHAT = "wechat";
    private static final String WEIBO = "weibo";
    private static final HashMap<String, BaseShare> sCache;
    public static final Executor sExecutor = Executors.newSingleThreadExecutor(new ThreadFactory() { // from class: com.clash.of.share.ShareManager.1
        @Override // java.util.concurrent.ThreadFactory
        public Thread newThread(Runnable runnable) {
            return new Thread(runnable, "Share Thread");
        }
    });

    static {
        HashMap<String, BaseShare> map = new HashMap<>();
        sCache = map;
        map.put(FACEBOOK, new FacebookShare());
        map.put("wechat", new WeChatShare());
        map.put("weibo", new WeiBoShare());
        map.put("vk", new VKShare());
        map.put("twitter", new TwitterShare());
    }

    public static void init(Activity activity) {
        Log.d(TAG, "init");
        for (Map.Entry<String, BaseShare> entry : sCache.entrySet()) {
            if (entry == null) {
                return;
            }
            try {
            } catch (Throwable th) {
                Log.e(TAG, entry.getKey() + " init", th);
            }
            if (TextUtils.isEmpty(entry.getKey())) {
                return;
            } else {
                entry.getValue().init(activity);
            }
        }
        handlerIntent(activity.getIntent());
        openWACHandlerIntent(activity.getIntent());
    }

    public static void destroy() {
        Map.Entry<String, BaseShare> next;
        Log.d(TAG, "destroy");
        Iterator<Map.Entry<String, BaseShare>> it = sCache.entrySet().iterator();
        while (it.hasNext() && (next = it.next()) != null) {
            try {
            } catch (Throwable th) {
                Log.e(TAG, next.getKey() + " destroy", th);
            }
            if (TextUtils.isEmpty(next.getKey())) {
                return;
            } else {
                next.getValue().destroy();
            }
        }
    }

    public static WeChatShare getWeChatShare() {
        return (WeChatShare) sCache.get("wechat");
    }

    public static WeiBoShare getWeiBoShare() {
        return (WeiBoShare) sCache.get("weibo");
    }

    public static TwitterShare getTwitterShare() {
        return (TwitterShare) sCache.get("twitter");
    }

    public static void onNewIntent(Activity activity, Intent intent) {
        try {
            getWeiBoShare().doResultIntent(activity, intent);
            handlerIntent(intent);
        } catch (Exception e) {
            Log.e(TAG, "onNewIntent", e);
        }
    }

    public static boolean handlerActivityResult(Activity activity, int i, int i2, Intent intent) {
        try {
            if (getTwitterShare().onActivityResult(i, i2, intent)) {
                return true;
            }
            TwitterSdk.onActivityResult(i, i2, intent);
            if (VkShareUtil.onActivityResult(i, i2, intent)) {
                return true;
            }
            if (WeiBoSdk.getInstance().getApi() != null) {
                WeiBoSdk.getInstance().getApi().authorizeCallback(activity, i, i2, intent);
            }
            getWeiBoShare().doResultIntent(activity, intent);
            return false;
        } catch (Exception e) {
            Log.e(TAG, "handlerActivityResult", e);
            return false;
        }
    }

    public static void onWbShareSuccess() {
        try {
            WeiBoShare weiBoShare = getWeiBoShare();
            if (weiBoShare != null) {
                weiBoShare.onWbShareSuccess();
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "onWbShareSuccess", e);
        }
    }

    public static void onWbShareCancel() {
        try {
            WeiBoShare weiBoShare = getWeiBoShare();
            if (weiBoShare != null) {
                weiBoShare.onWbShareCancel();
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "onWbShareCancel", e);
        }
    }

    public static void onWbShareFail() {
        try {
            WeiBoShare weiBoShare = getWeiBoShare();
            if (weiBoShare != null) {
                weiBoShare.onWbShareFail();
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "onWbShareFail", e);
        }
    }

    public static IShare create(ShareContent shareContent, IShare.ShareListener shareListener) {
        if (shareContent != null) {
            shareContent.setListener(shareListener);
            switch (shareContent.getType()) {
                case 1:
                case 7:
                    return sCache.get(FACEBOOK);
                case 2:
                case 4:
                    return getWeChatShare();
                case 3:
                    return getWeiBoShare();
                case 5:
                    return sCache.get("vk");
                case 6:
                    return getTwitterShare();
            }
        }
        return new IShare() { // from class: com.clash.of.share.ShareManager.2
            @Override // com.clash.of.share.IShare
            public void share(ShareContent shareContent2) {
            }
        };
    }

    public static String buildTransactionId(int i) {
        if (i != 2) {
            if (i == 3) {
                return "COK_WEIBO_" + UUID.randomUUID().toString();
            }
            if (i != 4) {
                return "COK_" + UUID.randomUUID().toString();
            }
        }
        return "COK_WECHAT_" + UUID.randomUUID().toString();
    }

    public static boolean isEnable() {
        return SwitchManager.isEnable(Constant.H5_SHARE);
    }

    public static void handlerIntent(Intent intent) {
        Uri data;
        if (intent != null) {
            try {
                if ("android.intent.action.VIEW".equals(intent.getAction())) {
                    if (intent.getCategories() != null && intent.getCategories().contains("android.intent.category.BROWSABLE") && (data = intent.getData()) != null && SCHEME_COK.equals(data.getScheme())) {
                        String authority = data.getAuthority();
                        if (!TextUtils.isEmpty(authority) && authority.contains("invitation")) {
                            final String queryParameter = data.getQueryParameter("code");
                            final String queryParameter2 = data.getQueryParameter(INVITATION_PLATFORM);
                            if (!TextUtils.isEmpty(queryParameter) && !TextUtils.isEmpty(queryParameter2)) {
                                Log.d(TAG, "code:" + queryParameter + ", platform:" + queryParameter2);
                                if (SwitchManager.hasInit()) {
                                    ECGNativeJniAdapter.setInvitationCodeAndPlatform(queryParameter, queryParameter2);
                                } else {
                                    SwitchManager.addSingleListener(new SwitchManager.Listener() { // from class: com.clash.of.share.ShareManager.3
                                        @Override // com.elex.chatservice.gswitch.SwitchManager.Listener
                                        public void onBefore() {
                                        }

                                        @Override // com.elex.chatservice.gswitch.SwitchManager.Listener
                                        public void onAfter() {
                                            ShareManager.setInvitationCodeAndPlatform(queryParameter, queryParameter2);
                                        }
                                    });
                                }
                            }
                        }
                    }
                }
            } catch (Exception e) {
                Log.e(TAG, "handlerIntent", e);
            }
        }
    }

    public static void openWACHandlerIntent(Intent intent) {
        Uri data;
        if (intent != null) {
            try {
                if ("android.intent.action.VIEW".equals(intent.getAction()) && intent.getCategories() != null && intent.getCategories().contains("android.intent.category.BROWSABLE") && (data = intent.getData()) != null && SCHEME_COK.equals(data.getScheme())) {
                    String authority = data.getAuthority();
                    if (!TextUtils.isEmpty(authority) && authority.contains(AUTHORITY_CLASHOFKINGS)) {
                        Log.d(TAG, "setParamStrFromShareUrl...1+" + data.toString());
                        ECGNativeJniAdapter.setParamStrFromShareUrl(data.toString());
                    }
                }
            } catch (Exception e) {
                Log.e(TAG, "openWACHandlerIntent", e);
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void setInvitationCodeAndPlatform(String str, String str2) {
        if (SwitchManager.isEnable(Constant.INVITATION_CODE_LAUNCH)) {
            ECGNativeJniAdapter.setInvitationCodeAndPlatform(str, str2);
        } else {
            Log.d(TAG, "invitation_code_launch switch is disable!");
        }
    }
}
