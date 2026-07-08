package com.clash.of.share;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.util.Log;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.BaseRequestOptions;
import com.bumptech.glide.request.RequestOptions;
import com.clash.of.weibo.WeiBoSdk;
import com.elex.chatservice.chatui.log.SDKLog;
import com.naver.glink.android.sdk.ui.b.a;
import com.sina.weibo.sdk.api.ImageObject;
import com.sina.weibo.sdk.api.MediaObject;
import com.sina.weibo.sdk.api.TextObject;
import com.sina.weibo.sdk.api.WebpageObject;
import com.sina.weibo.sdk.api.WeiboMultiMessage;
import com.sina.weibo.sdk.share.WbShareCallback;
import java.io.ByteArrayOutputStream;
import java.util.UUID;
import net.londatiga.android.R;
import org.hcg.IF.SDKConfig;

/* JADX INFO: loaded from: classes.dex */
public class WeiBoShare extends BaseShare {
    private static final String TAG = "WeiBoShare";
    private ShareContent mShareContent;

    @Override // com.clash.of.share.BaseShare
    protected int getDefaultType() {
        return 3;
    }

    protected WeiBoShare() {
    }

    @Override // com.clash.of.share.BaseShare
    public void init(Activity activity) {
        super.init(activity);
        WeiBoSdk.getInstance().init(activity);
    }

    @Override // com.clash.of.share.BaseShare
    public void destroy() {
        super.destroy();
        this.mShareContent = null;
    }

    @Override // com.clash.of.share.BaseShare
    protected void shareInner(ShareContent shareContent) {
        if (isSupport()) {
            wakupSessionForShare(shareContent);
        } else {
            handlerNotSupport(shareContent);
        }
    }

    @Override // com.clash.of.share.BaseShare
    protected void handlerNotSupport(ShareContent shareContent) {
        Log.d(TAG, "Not support WeiBo share!!!!");
        showUnSupportDialog("4100036");
        notifyShareResult(shareContent, 2);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public void doResultIntent(Activity activity, Intent intent) {
        if (activity == 0 || !(activity instanceof WbShareCallback)) {
            return;
        }
        WeiBoSdk.getInstance().getApi().doResultIntent(intent, (WbShareCallback) activity);
    }

    private void wakupSessionForShare(final ShareContent shareContent) {
        WeiBoSdk.getInstance().wakupSession(new WeiBoSdk.WeiBoCallback() { // from class: com.clash.of.share.WeiBoShare.1
            @Override // com.clash.of.weibo.WeiBoSdk.WeiBoCallback
            public void onComplete() {
                Log.d(WeiBoShare.TAG, "onComplete");
                ShareManager.sExecutor.execute(new Runnable() { // from class: com.clash.of.share.WeiBoShare.1.1
                    @Override // java.lang.Runnable
                    public void run() {
                        WeiBoShare.this.shareMessageInner(shareContent);
                    }
                });
            }

            @Override // com.clash.of.weibo.WeiBoSdk.WeiBoCallback
            public void onError() {
                Log.d(WeiBoShare.TAG, "onError");
                WeiBoShare.this.notifyShareResult(shareContent, 2);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void shareMessageInner(ShareContent shareContent) {
        try {
            if (!checkShareContent(shareContent)) {
                throw new IllegalArgumentException("Share content is null!!!");
            }
            if (WeiBoSdk.getInstance().getApi() == null) {
                throw new IllegalArgumentException("IWeiboShareAPI is null!!!");
            }
            WeiboMultiMessage weiboMultiMessageWrapMultiRequest = wrapMultiRequest(shareContent);
            if (weiboMultiMessageWrapMultiRequest == null) {
                throw new IllegalArgumentException("Wrap share request error!!!");
            }
            this.mShareContent = shareContent;
            WeiBoSdk.getInstance().getApi().shareMessage(this.mActivity, weiboMultiMessageWrapMultiRequest, false);
        } catch (Exception e) {
            Log.d(TAG, "onComplete", e);
            notifyShareResult(shareContent, 2);
        }
    }

    private TextObject getTextObj(ShareContent shareContent) {
        if (!shareContent.hasTitle() && !shareContent.hasContent()) {
            return null;
        }
        TextObject textObject = new TextObject();
        if (shareContent.hasTitle()) {
            textObject.text = shareContent.getTitle();
        } else {
            textObject.text = shareContent.getContent();
        }
        return textObject;
    }

    private ImageObject getImageObj(ShareContent shareContent) throws Exception {
        if (!shareContent.hasImage()) {
            return null;
        }
        ImageObject imageObject = new ImageObject();
        imageObject.setImageData(Glide.with(this.mActivity).asBitmap().apply((BaseRequestOptions<?>) new RequestOptions().fitCenter()).load(shareContent.getImage()).into(1000, 1000).get());
        return imageObject;
    }

    private MediaObject getWebpageObj(ShareContent shareContent) throws Exception {
        Bitmap bitmapDecodeResource;
        if (!shareContent.hasUrl()) {
            return null;
        }
        WebpageObject webpageObject = new WebpageObject();
        webpageObject.identify = UUID.randomUUID().toString();
        boolean zHasTitle = shareContent.hasTitle();
        String content = SDKConfig.FB_APP_NAME;
        webpageObject.title = zHasTitle ? shareContent.getTitle() : SDKConfig.FB_APP_NAME;
        if (shareContent.hasContent()) {
            content = shareContent.getContent();
        }
        webpageObject.description = content;
        if (shareContent.hasImage()) {
            bitmapDecodeResource = Glide.with(this.mActivity).asBitmap().apply((BaseRequestOptions<?>) new RequestOptions().fitCenter()).load(shareContent.getImage()).into(a.b, 320).get();
        } else {
            bitmapDecodeResource = BitmapFactory.decodeResource(this.mActivity.getResources(), R.drawable.cok_icon);
        }
        ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
        bitmapDecodeResource.compress(Bitmap.CompressFormat.JPEG, 80, byteArrayOutputStream);
        webpageObject.thumbData = byteArrayOutputStream.toByteArray();
        webpageObject.actionUrl = shareContent.getUrl();
        return webpageObject;
    }

    private WeiboMultiMessage wrapMultiRequest(ShareContent shareContent) throws Exception {
        WeiboMultiMessage weiboMultiMessage = new WeiboMultiMessage();
        weiboMultiMessage.textObject = getTextObj(shareContent);
        weiboMultiMessage.imageObject = getImageObj(shareContent);
        weiboMultiMessage.mediaObject = getWebpageObj(shareContent);
        return weiboMultiMessage;
    }

    public void onWbShareSuccess() {
        try {
            SDKLog.d(TAG, "onWbShareSuccess");
            ShareContent shareContent = this.mShareContent;
            if (shareContent != null) {
                notifyShareResult(shareContent, 1);
            }
            this.mShareContent = null;
        } catch (Exception e) {
            Log.e(TAG, "onResponse", e);
        }
    }

    public void onWbShareCancel() {
        try {
            SDKLog.d(TAG, "onWbShareCancel");
            ShareContent shareContent = this.mShareContent;
            if (shareContent != null) {
                notifyShareResult(shareContent, 3);
            }
            this.mShareContent = null;
        } catch (Exception e) {
            Log.e(TAG, "onWbShareCancel", e);
        }
    }

    public void onWbShareFail() {
        try {
            SDKLog.d(TAG, "onWbShareFail");
            ShareContent shareContent = this.mShareContent;
            if (shareContent != null) {
                notifyShareResult(shareContent, 2);
            }
            this.mShareContent = null;
        } catch (Exception e) {
            Log.e(TAG, "onWbShareFail", e);
        }
    }

    @Override // com.clash.of.share.BaseShare
    protected boolean isSupport() {
        if (WeiBoSdk.getInstance().getApi() != null) {
            return WeiBoSdk.getInstance().getApi().isWBAppInstalled();
        }
        return false;
    }

    public static boolean isEnable() {
        return ShareManager.isEnable();
    }

    public void shareMessage(String str, String str2) {
        share(new ShareContent(3, str, null, str2));
    }
}
