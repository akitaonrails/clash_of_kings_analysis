package com.clash.of.share;

import android.net.Uri;
import android.text.TextUtils;
import android.util.Log;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.BaseRequestOptions;
import com.bumptech.glide.request.RequestOptions;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.facebook.FacebookCallback;
import com.facebook.FacebookException;
import com.facebook.share.Sharer;
import com.facebook.share.model.ShareLinkContent;
import com.facebook.share.model.ShareMessengerGenericTemplateContent;
import com.facebook.share.model.ShareMessengerGenericTemplateElement;
import com.facebook.share.model.ShareMessengerURLActionButton;
import com.facebook.share.model.SharePhoto;
import com.facebook.share.model.SharePhotoContent;
import com.facebook.share.widget.MessageDialog;
import com.facebook.share.widget.ShareDialog;
import org.cocos2dx.ext.Native;
import org.hcg.IF.IF;
import org.hcg.IF.SDKConfig;

/* JADX INFO: loaded from: classes.dex */
public class FacebookShare extends BaseShare {
    private static final String PAGE_ID = "871470146215610";
    private static final String TAG = "FacebookShare";
    private ShareContent mShareContent;

    private void notifyMessagerNotInstall() {
    }

    @Override // com.clash.of.share.BaseShare
    protected int getDefaultType() {
        return 1;
    }

    @Override // com.clash.of.share.BaseShare
    protected boolean isSupport() {
        return true;
    }

    protected FacebookShare() {
    }

    @Override // com.clash.of.share.BaseShare
    protected void shareInner(ShareContent shareContent) {
        try {
            if (!checkShareContent(shareContent)) {
                throw new IllegalArgumentException("Share content is null!!!");
            }
            this.mShareContent = shareContent;
            if (shareContent.getType() == 1) {
                shareToFacebook(shareContent);
            } else {
                if (shareContent.getType() == 7) {
                    shareToMessenger(shareContent);
                    return;
                }
                throw new UnsupportedOperationException("Share type not support.");
            }
        } catch (Exception e) {
            Log.d(TAG, "shareInner", e);
            notifyShareResult(shareContent, 2);
        }
    }

    private void shareToMessenger(final ShareContent shareContent) {
        Log.d(TAG, "shareToMessenger");
        ShareMessengerGenericTemplateElement messengerShareContent = getMessengerShareContent(shareContent);
        ShareMessengerGenericTemplateContent.ImageAspectRatio imageAspectRatio = ShareMessengerGenericTemplateContent.ImageAspectRatio.HORIZONTAL;
        if (shareContent.getImageShowType() == 1) {
            imageAspectRatio = ShareMessengerGenericTemplateContent.ImageAspectRatio.SQUARE;
        }
        final ShareMessengerGenericTemplateContent shareMessengerGenericTemplateContentBuild = new ShareMessengerGenericTemplateContent.Builder().setPageId(PAGE_ID).setImageAspectRatio(imageAspectRatio).setGenericTemplateElement(messengerShareContent).build();
        runOnUiThread(new Runnable() { // from class: com.clash.of.share.FacebookShare.1
            @Override // java.lang.Runnable
            public void run() {
                FacebookShare.this.shareMessengerOnUIThread(shareContent, shareMessengerGenericTemplateContentBuild);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void shareMessengerOnUIThread(final ShareContent shareContent, ShareMessengerGenericTemplateContent shareMessengerGenericTemplateContent) {
        Log.d(TAG, "shareMessengerOnUIThread");
        try {
            MessageDialog messageDialog = new MessageDialog(this.mActivity);
            messageDialog.registerCallback(IF.getInstance().getCallbackManager(), new FacebookCallback<Sharer.Result>() { // from class: com.clash.of.share.FacebookShare.2
                @Override // com.facebook.FacebookCallback
                public void onCancel() {
                    Log.d(FacebookShare.TAG, "share Messenger onCancel");
                    FacebookShare.this.notifyShareResult(shareContent, 3);
                }

                @Override // com.facebook.FacebookCallback
                public void onError(FacebookException facebookException) {
                    Log.d(FacebookShare.TAG, "share Messenger onError", facebookException);
                    FacebookShare.this.notifyShareResult(shareContent, 2);
                }

                @Override // com.facebook.FacebookCallback
                public void onSuccess(Sharer.Result result) {
                    Log.d(FacebookShare.TAG, "share Messenger onSuccess" + result);
                    FacebookShare.this.notifyShareResult(shareContent, 1);
                }
            });
            if (messageDialog.canShow(shareMessengerGenericTemplateContent)) {
                Log.d(TAG, "share Messenger show share content");
                messageDialog.show(shareMessengerGenericTemplateContent);
            } else {
                handlerNotSupport(shareContent);
            }
        } catch (Exception e) {
            Log.d(TAG, "shareMessengerOnUIThread", e);
            notifyShareResult(shareContent, 2);
        }
    }

    private ShareMessengerGenericTemplateElement getMessengerShareContent(ShareContent shareContent) {
        ShareMessengerGenericTemplateElement.Builder builder = new ShareMessengerGenericTemplateElement.Builder();
        if (shareContent.hasUrl()) {
            String urlTitle = shareContent.getUrlTitle();
            if (TextUtils.isEmpty(urlTitle)) {
                urlTitle = LanguageManager.getLangByKey(LanguageKeys.FB_CHARE_CHLICK);
            }
            builder.setButton(new ShareMessengerURLActionButton.Builder().setTitle(urlTitle).setUrl(Uri.parse(shareContent.getUrl())).build());
        }
        if (shareContent.hasTitle()) {
            builder.setTitle(shareContent.getTitle());
            builder.setSubtitle(shareContent.getContent());
        } else {
            builder.setTitle(shareContent.getContent());
        }
        if (shareContent.hasImage()) {
            builder.setImageUrl(Uri.parse(shareContent.getImage()));
        }
        return builder.build();
    }

    private void shareToFacebook(final ShareContent shareContent) throws Exception {
        final com.facebook.share.model.ShareContent shareContent2 = getShareContent(shareContent);
        runOnUiThread(new Runnable() { // from class: com.clash.of.share.FacebookShare.3
            @Override // java.lang.Runnable
            public void run() {
                FacebookShare.this.shareToFacebookOnUIThread(shareContent, shareContent2);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void shareToFacebookOnUIThread(final ShareContent shareContent, com.facebook.share.model.ShareContent shareContent2) {
        try {
            ShareDialog shareDialog = new ShareDialog(this.mActivity);
            shareDialog.registerCallback(IF.getInstance().getCallbackManager(), new FacebookCallback<Sharer.Result>() { // from class: com.clash.of.share.FacebookShare.4
                @Override // com.facebook.FacebookCallback
                public void onCancel() {
                    Log.d(FacebookShare.TAG, "share Facebook onCancel");
                    FacebookShare.this.notifyShareResult(shareContent, 3);
                }

                @Override // com.facebook.FacebookCallback
                public void onError(FacebookException facebookException) {
                    Log.d(FacebookShare.TAG, "share Facebook onError", facebookException);
                    FacebookShare.this.notifyShareResult(shareContent, 2);
                }

                @Override // com.facebook.FacebookCallback
                public void onSuccess(Sharer.Result result) {
                    Log.d(FacebookShare.TAG, "share Facebook onSuccess" + result);
                    FacebookShare.this.notifyShareResult(shareContent, 1);
                }
            });
            if (shareDialog.canShow(shareContent2)) {
                Log.d(TAG, "share Facebook show share content");
                shareDialog.show(shareContent2);
            } else {
                handlerNotSupport(shareContent);
            }
        } catch (Exception e) {
            Log.d(TAG, "shareToFacebookOnUIThread", e);
            notifyShareResult(shareContent, 2);
        }
    }

    @Override // com.clash.of.share.BaseShare
    protected void handlerNotSupport(ShareContent shareContent) {
        if (shareContent.getType() == 1) {
            showUnSupportDialog("132198");
            notifyFacebookNotInstall();
        } else {
            showUnSupportDialog("650009");
            notifyMessagerNotInstall();
        }
        notifyShareResult(shareContent, 2);
    }

    private void notifyFacebookNotInstall() {
        Native.postNotification("fb_app_not_install", null);
    }

    private com.facebook.share.model.ShareContent getShareContent(ShareContent shareContent) throws Exception {
        if (shareContent.hasUrl()) {
            return wrapLinkContent(shareContent);
        }
        if (shareContent.hasImage()) {
            return wrapPhotoContent(shareContent);
        }
        throw new UnsupportedOperationException("Not support share!!!!");
    }

    private com.facebook.share.model.ShareContent wrapLinkContent(ShareContent shareContent) {
        if (!shareContent.hasUrl()) {
            return null;
        }
        ShareLinkContent.Builder builder = new ShareLinkContent.Builder();
        builder.setContentUrl(Uri.parse(shareContent.getUrl()));
        if (shareContent.hasTitle()) {
            builder.setContentTitle(shareContent.getTitle());
        } else {
            builder.setContentTitle(SDKConfig.FB_APP_NAME);
        }
        if (shareContent.hasContent()) {
            builder.setContentTitle(shareContent.getContent());
        } else {
            builder.setContentTitle(SDKConfig.FB_APP_NAME);
        }
        if (shareContent.hasImage()) {
            builder.setImageUrl(Uri.parse(shareContent.getImage()));
        }
        return builder.build();
    }

    private com.facebook.share.model.ShareContent wrapPhotoContent(ShareContent shareContent) throws Exception {
        if (!shareContent.hasImage()) {
            return null;
        }
        return new SharePhotoContent.Builder().addPhoto(new SharePhoto.Builder().setBitmap(Glide.with(this.mActivity).asBitmap().apply((BaseRequestOptions<?>) new RequestOptions().fitCenter()).load(shareContent.getImage()).into(1000, 1000).get()).build()).build();
    }
}
