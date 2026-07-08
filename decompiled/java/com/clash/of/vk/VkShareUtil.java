package com.clash.of.vk;

import android.app.Activity;
import android.content.Intent;
import android.util.Log;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.BaseRequestOptions;
import com.bumptech.glide.request.RequestOptions;
import com.clash.of.share.ShareContent;
import com.clash.of.share.ShareManager;
import com.clash.of.vk.VKShareDialog;
import com.clash.of.vk.photo.VKImageParameters;
import com.clash.of.vk.photo.VKUploadImage;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.util.LogUtil;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import com.vk.api.sdk.VK;
import com.vk.api.sdk.VKTokenExpiredHandler;
import com.vk.api.sdk.auth.VKAccessToken;
import com.vk.api.sdk.auth.VKAuthCallback;
import com.vk.api.sdk.auth.VKScope;
import com.vk.api.sdk.exceptions.VKAuthException;
import java.lang.ref.WeakReference;
import java.util.Arrays;
import org.apache.commons.lang3.StringUtils;
import org.cocos2dx.ext.Native;
import org.hcg.util.Constants;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class VkShareUtil {
    private static final String TAG = "VkShareUtil";
    private static WeakReference<Activity> sActivityWeak;
    private static ShareContent sCurrentShare;
    private static volatile boolean sFlag;

    public static void init(Activity activity) {
        LogUtil.printVariablesWithFuctionName(3, TAG, "init");
        if (checkSupport()) {
            try {
                VK.addTokenExpiredHandler(new VKTokenExpiredHandler() { // from class: com.clash.of.vk.VkShareUtil$$ExternalSyntheticLambda0
                    @Override // com.vk.api.sdk.VKTokenExpiredHandler
                    public final void onTokenExpired() {
                        Log.d(VkShareUtil.TAG, "Vk Token is Expired,please relogin");
                    }
                });
                VK.initialize(activity.getApplicationContext());
                sActivityWeak = new WeakReference<>(activity);
            } catch (Exception unused) {
            }
        }
    }

    public static void destroy() {
        LogUtil.printVariablesWithFuctionName(3, TAG, "destroy");
        sCurrentShare = null;
        sActivityWeak.clear();
    }

    public static void shareVK(String str, String str2, String str3) {
        shareVK(new ShareContent(5, str, str3, str2));
    }

    public static void shareVK(ShareContent shareContent) {
        if (shareContent == null || !checkSupport()) {
            onShareResult(shareContent, 2);
            return;
        }
        WeakReference<Activity> weakReference = sActivityWeak;
        if (weakReference == null || weakReference.get() == null || sActivityWeak.get().isFinishing()) {
            onShareResult(shareContent, 2);
            return;
        }
        sCurrentShare = shareContent;
        sFlag = true;
        if (VK.isLoggedIn()) {
            shareVK(sActivityWeak.get(), sCurrentShare);
        } else {
            VK.login(sActivityWeak.get(), Arrays.asList(VKScope.FRIENDS, VKScope.WALL, VKScope.PHOTOS, VKScope.MESSAGES, VKScope.DOCS));
        }
    }

    public static boolean onActivityResult(int i, int i2, Intent intent) {
        LogUtil.printVariablesWithFuctionName(3, TAG, "onActivityResult");
        if (!checkSupport()) {
            return false;
        }
        try {
            return VK.onActivityResult(i, i2, intent, new VKAuthCallback() { // from class: com.clash.of.vk.VkShareUtil.1
                @Override // com.vk.api.sdk.auth.VKAuthCallback
                public void onLogin(VKAccessToken vKAccessToken) {
                    LogUtil.printVariablesWithFuctionName(3, VkShareUtil.TAG, "onResult:" + VkShareUtil.sFlag);
                    VkShareUtil.notifyVKResult(vKAccessToken);
                    if (!VkShareUtil.sFlag || VkShareUtil.sActivityWeak == null || VkShareUtil.sActivityWeak.get() == null) {
                        return;
                    }
                    VkShareUtil.shareVK((Activity) VkShareUtil.sActivityWeak.get(), VkShareUtil.sCurrentShare);
                }

                @Override // com.vk.api.sdk.auth.VKAuthCallback
                public void onLoginFailed(VKAuthException vKAuthException) {
                    LogUtil.printVariablesWithFuctionName(3, VkShareUtil.TAG, "onActivityResult onError", vKAuthException.getMessage());
                    if (VkShareUtil.sFlag) {
                        if (vKAuthException.isCanceled()) {
                            VkShareUtil.onShareResult(VkShareUtil.sCurrentShare, 3);
                        } else {
                            VkShareUtil.onShareResult(VkShareUtil.sCurrentShare, 2);
                        }
                    }
                }
            });
        } catch (Exception e) {
            Log.e(TAG, "Vk onActivityResult Exception:" + e.getMessage());
            return false;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void notifyVKResult(VKAccessToken vKAccessToken) {
        LogUtil.printVariablesWithFuctionName(3, TAG, "notifyVKResult");
        try {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("msgId", "login_sucess_other");
            jSONObject.put(Oauth2AccessToken.KEY_SCREEN_NAME, String.valueOf(vKAccessToken.getUserId()));
            jSONObject.put("platform", Constants.Platform.VK);
            jSONObject.put("userId", String.valueOf(vKAccessToken.getUserId()));
            jSONObject.put(SDKConstants.PARAM_ACCESS_TOKEN, vKAccessToken.getAccessToken());
            Native.postNotification("onResponsed3rdPlatform", jSONObject.toString());
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void shareVK(final Activity activity, final ShareContent shareContent) {
        ShareManager.sExecutor.execute(new Runnable() { // from class: com.clash.of.vk.VkShareUtil$$ExternalSyntheticLambda1
            @Override // java.lang.Runnable
            public final void run() {
                VkShareUtil.shareVKInner(activity, shareContent);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void shareVKInner(Activity activity, final ShareContent shareContent) {
        try {
            sFlag = false;
            if (shareContent != null && !shareContent.isEmpty()) {
                if (activity != null && !activity.isFinishing()) {
                    LogUtil.printVariablesWithFuctionName(3, TAG, shareContent.toString());
                    VKShareDialog vKShareDialog = new VKShareDialog();
                    if (shareContent.hasTitle()) {
                        vKShareDialog.setText(shareContent.getTitle());
                    } else if (shareContent.hasContent()) {
                        vKShareDialog.setText(shareContent.getContent());
                    }
                    if (shareContent.hasImage()) {
                        if (getImageParameters(shareContent.getImage()) != null) {
                            vKShareDialog.setAttachmentImages(new VKUploadImage[]{new VKUploadImage(Glide.with(activity.getApplicationContext()).asBitmap().apply((BaseRequestOptions<?>) new RequestOptions().fitCenter()).load(shareContent.getImage()).submit(1000, 1000).get(), VKImageParameters.pngImage())});
                        } else {
                            LogUtil.printVariablesWithFuctionName(3, TAG, "VKShare not support imageUrl:" + shareContent.getImage());
                        }
                    }
                    if (shareContent.hasUrl()) {
                        if (shareContent.hasTitle()) {
                            vKShareDialog.setAttachmentLink(shareContent.getTitle(), shareContent.getUrl());
                        } else {
                            vKShareDialog.setAttachmentLink("", shareContent.getUrl());
                        }
                    }
                    vKShareDialog.setShareDialogListener(new VKShareDialog.VKShareDialogListener() { // from class: com.clash.of.vk.VkShareUtil.2
                        @Override // com.clash.of.vk.VKShareDialog.VKShareDialogListener
                        public void onVkShareComplete(int i) {
                            LogUtil.printVariablesWithFuctionName(3, VkShareUtil.TAG, "onVkShareComplete postId:" + i);
                            VkShareUtil.onShareResult(shareContent, 1);
                        }

                        @Override // com.clash.of.vk.VKShareDialog.VKShareDialogListener
                        public void onVkShareCancel() {
                            LogUtil.printVariablesWithFuctionName(3, VkShareUtil.TAG, "onVkShareCancel");
                            VkShareUtil.onShareResult(shareContent, 3);
                        }
                    }).show(activity.getFragmentManager(), "VK_SHARE_DIALOG");
                    return;
                }
                onShareResult(shareContent, 2);
                return;
            }
            LogUtil.printVariablesWithFuctionName(3, TAG, "Share Entry is null!");
            onShareResult(shareContent, 2);
        } catch (Exception e) {
            onShareResult(shareContent, 2);
            LogUtil.printException(e);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void onShareResult(ShareContent shareContent, int i) {
        try {
            if (shareContent == null) {
                throw new IllegalArgumentException("Share params is null!!!");
            }
            if (!shareContent.hasListener()) {
                JniController.getInstance().excuteJNIVoidMethod("notifyShareResult", new Object[]{Integer.valueOf(i), Integer.valueOf(shareContent.getType())});
            } else {
                shareContent.getListener().onShareResult(shareContent.getType(), i);
            }
        } catch (Exception e) {
            Log.e(TAG, "onShareResult", e);
        }
    }

    private static VKImageParameters getImageParameters(String str) {
        int iLastIndexOf;
        if (StringUtils.isNotEmpty(str) && str.length() > 0 && (iLastIndexOf = str.lastIndexOf(InstructionFileId.DOT)) >= 0 && iLastIndexOf < str.length() - 1) {
            String strSubstring = str.substring(iLastIndexOf + 1);
            if ("jpg".equalsIgnoreCase(strSubstring)) {
                return VKImageParameters.jpgImage(0.75f);
            }
            if ("png".equalsIgnoreCase(strSubstring)) {
                return VKImageParameters.pngImage();
            }
        }
        return null;
    }

    private static boolean checkSupport() {
        if (SwitchUtils.vkShareDisEnable) {
            LogUtil.printVariablesWithFuctionName(3, TAG, "VK Share disable.");
        } else {
            if (isSupport()) {
                return true;
            }
            LogUtil.printVariablesWithFuctionName(3, TAG, "VK SDK not support.");
        }
        return false;
    }

    private static boolean isSupport() {
        try {
            Class.forName("com.vk.api.sdk.VK");
            return true;
        } catch (Exception e) {
            LogUtil.printException(e);
            return false;
        }
    }
}
