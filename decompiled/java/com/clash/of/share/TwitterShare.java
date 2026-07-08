package com.clash.of.share;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.text.TextUtils;
import android.util.Log;
import androidx.core.content.FileProvider;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.BaseRequestOptions;
import com.bumptech.glide.request.RequestOptions;
import com.clash.of.twitter.ImageHelper;
import com.clash.of.twitter.TwitterSdk;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.naver.glink.android.sdk.ui.write.a;
import com.twitter.sdk.android.core.TwitterSession;
import com.twitter.sdk.android.tweetcomposer.ComposerActivity;
import com.twitter.sdk.android.tweetcomposer.TweetComposer;
import com.twitter.sdk.android.tweetcomposer.TweetUploadService;
import java.io.File;
import java.net.URL;

/* JADX INFO: loaded from: classes.dex */
public class TwitterShare extends BaseShare {
    private static final int REQUEST_CODE_TWITTER = 120001;
    private static final String TAG = "TwitterShare";
    private static final String TWITTER_PACKAGE_NAME = "com.twitter.android";
    private ShareContent mCurrentShare;

    @Override // com.clash.of.share.BaseShare
    protected int getDefaultType() {
        return 6;
    }

    @Override // com.clash.of.share.BaseShare
    protected boolean isSupport() {
        return true;
    }

    @Override // com.clash.of.share.BaseShare
    public void init(Activity activity) {
        super.init(activity);
        if (!TwitterSdk.isSupportTwitter()) {
            SDKLog.d(TAG, "twitter is not support");
        } else {
            TwitterSdk.initialize(activity);
        }
    }

    @Override // com.clash.of.share.BaseShare
    public void destroy() {
        super.destroy();
        this.mCurrentShare = null;
    }

    @Override // com.clash.of.share.BaseShare
    protected void shareInner(final ShareContent shareContent) {
        try {
            if (!SwitchManager.isEnable(Constant.TWITTER_SHARE)) {
                Log.d(TAG, "Twitter is disable!!!");
                return;
            }
            if (!TwitterSdk.isSupportTwitter()) {
                SDKLog.d(TAG, "twitter is not support");
            } else {
                if (!checkShareContent(shareContent)) {
                    throw new IllegalArgumentException("Share content is null!!!");
                }
                if (isInstallApp(this.mActivity)) {
                    TwitterSdk.wakeUpSession(new TwitterSdk.Callback() { // from class: com.clash.of.share.TwitterShare.1
                        @Override // com.clash.of.twitter.TwitterSdk.Callback
                        public void success(final TwitterSession twitterSession) {
                            Log.d(TwitterShare.TAG, "Twitter login success");
                            ShareManager.sExecutor.execute(new Runnable() { // from class: com.clash.of.share.TwitterShare.1.1
                                @Override // java.lang.Runnable
                                public void run() {
                                    TwitterShare.this.shareAfterLogin(twitterSession, shareContent);
                                }
                            });
                        }

                        @Override // com.clash.of.twitter.TwitterSdk.Callback
                        public void failure() {
                            Log.d(TwitterShare.TAG, "Twitter login failure");
                            TwitterShare.this.notifyShareResult(shareContent, 2);
                        }
                    });
                } else {
                    handlerNotSupport(shareContent);
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "shareInner", e);
            notifyShareResult(shareContent, 2);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void shareAfterLogin(TwitterSession twitterSession, ShareContent shareContent) {
        if (isInstallApp(this.mActivity)) {
            shareForApp(shareContent);
        } else {
            handlerNotSupport(shareContent);
        }
    }

    private void shareForApp(final ShareContent shareContent) {
        Log.d(TAG, "shareForApp");
        if (!TwitterSdk.isSupportTwitter()) {
            SDKLog.d(TAG, "twitter is not support");
            return;
        }
        try {
            final TweetComposer.Builder shareContentForApp = getShareContentForApp(shareContent);
            this.mCurrentShare = shareContent;
            runOnUiThread(new Runnable() { // from class: com.clash.of.share.TwitterShare.2
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        BaseShare.checkActivity(TwitterShare.this.mActivity);
                        TwitterShare.this.mActivity.startActivityForResult(shareContentForApp.createIntent(), TwitterShare.REQUEST_CODE_TWITTER);
                    } catch (Exception e) {
                        Log.e(TwitterShare.TAG, "shareInner", e);
                        TwitterShare.this.notifyShareResult(shareContent, 2);
                    }
                }
            });
        } catch (Exception e) {
            Log.e(TAG, "shareInner", e);
            notifyShareResult(shareContent, 2);
        }
    }

    private void shareForComposer(TwitterSession twitterSession, final ShareContent shareContent) {
        Log.d(TAG, "shareForComposer");
        if (!TwitterSdk.isSupportTwitter()) {
            SDKLog.d(TAG, "twitter is not support");
            return;
        }
        try {
            final ComposerActivity.Builder shareContent2 = getShareContent(twitterSession, shareContent);
            this.mCurrentShare = shareContent;
            runOnUiThread(new Runnable() { // from class: com.clash.of.share.TwitterShare.3
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        BaseShare.checkActivity(TwitterShare.this.mActivity);
                        TwitterShare.this.mActivity.startActivity(shareContent2.createIntent());
                    } catch (Exception e) {
                        Log.e(TwitterShare.TAG, "shareInner", e);
                        TwitterShare.this.notifyShareResult(shareContent, 2);
                    }
                }
            });
        } catch (Exception e) {
            Log.e(TAG, "shareInner", e);
            notifyShareResult(shareContent, 2);
        }
    }

    public boolean onActivityResult(int i, int i2, Intent intent) {
        Log.d(TAG, "onActivityResult requestCode:" + i + ", resultCode:" + i2);
        if (REQUEST_CODE_TWITTER != i) {
            return false;
        }
        ShareContent shareContent = this.mCurrentShare;
        if (i2 == -1) {
            notifyShareResult(shareContent, 1);
        } else {
            notifyShareResult(shareContent, 2);
        }
        this.mCurrentShare = null;
        return true;
    }

    private ComposerActivity.Builder getShareContent(TwitterSession twitterSession, ShareContent shareContent) throws Exception {
        ComposerActivity.Builder builder = new ComposerActivity.Builder(this.mActivity);
        builder.session(twitterSession);
        StringBuffer stringBuffer = new StringBuffer();
        if (shareContent.hasTitle()) {
            stringBuffer.append(shareContent.getTitle());
        }
        if (shareContent.hasContent()) {
            if (stringBuffer.length() > 0) {
                stringBuffer.append(' ');
            }
            stringBuffer.append(shareContent.getContent());
        }
        if (shareContent.hasUrl()) {
            if (stringBuffer.length() > 0) {
                stringBuffer.append(' ');
            }
            stringBuffer.append(shareContent.getUrl());
        }
        builder.text(stringBuffer.toString());
        if (shareContent.hasImage()) {
            builder.image(queryImageUri(shareContent.getImage(), false));
        }
        return builder;
    }

    private TweetComposer.Builder getShareContentForApp(ShareContent shareContent) throws Exception {
        TweetComposer.Builder builder = new TweetComposer.Builder(this.mActivity);
        if (shareContent.hasTitle() || shareContent.hasContent()) {
            builder.text(shareContent.hasTitle() ? shareContent.getTitle() : shareContent.getContent());
        }
        if (shareContent.hasUrl()) {
            builder.url(new URL(shareContent.getUrl()));
        }
        if (shareContent.hasImage()) {
            builder.image(queryImageUri(shareContent.getImage(), true));
        }
        return builder;
    }

    private Uri queryImageUri(String str, boolean z) throws Exception {
        Uri uriFromFile;
        Context applicationContext = this.mActivity.getApplicationContext();
        if (isHttp(str)) {
            String strSaveImageToFile = ImageHelper.saveImageToFile(applicationContext, Glide.with(applicationContext).asBitmap().apply((BaseRequestOptions<?>) new RequestOptions().fitCenter()).load(str).into(a.f480a, com.naver.glink.android.sdk.ui.b.a.c).get());
            if (TextUtils.isEmpty(strSaveImageToFile)) {
                throw new IllegalArgumentException("Share imageUrl: " + str + " not found!!!");
            }
            str = strSaveImageToFile;
        }
        Log.d(TAG, "imageUrl:" + str);
        File file = new File(str);
        if (!file.exists()) {
            throw new IllegalArgumentException("Share image file not exists!!!");
        }
        if (z) {
            uriFromFile = FileProvider.getUriForFile(applicationContext, applicationContext.getPackageName() + ".fileprovider", file);
        } else {
            uriFromFile = Uri.fromFile(file);
        }
        if (uriFromFile == null) {
            throw new IllegalArgumentException("Share image uri not found!!!");
        }
        Log.d(TAG, "imageUri:" + uriFromFile.toString());
        return uriFromFile;
    }

    @Override // com.clash.of.share.BaseShare
    protected void handlerNotSupport(ShareContent shareContent) {
        showUnSupportDialog("4100046");
        notifyShareResult(shareContent, 2);
    }

    private boolean isInstallApp(Context context) {
        try {
            return context.getPackageManager().getPackageInfo(TWITTER_PACKAGE_NAME, 0) != null;
        } catch (PackageManager.NameNotFoundException unused) {
            return false;
        }
    }

    public void notifyShareResult(Context context, Intent intent) {
        int i;
        if (context == null || intent == null || TextUtils.isEmpty(intent.getAction())) {
            Log.d(TAG, "TwitterReceiver onReceive is null!!!");
            return;
        }
        Log.d(TAG, "notifyShareResult action:" + intent.getAction());
        if (TweetUploadService.UPLOAD_SUCCESS.equals(intent.getAction())) {
            i = 1;
        } else {
            i = TweetUploadService.UPLOAD_FAILURE.equals(intent.getAction()) ? 2 : 3;
        }
        notifyShareResult(this.mCurrentShare, i);
        this.mCurrentShare = null;
    }
}
