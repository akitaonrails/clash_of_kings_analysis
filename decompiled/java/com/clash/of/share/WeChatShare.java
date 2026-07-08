package com.clash.of.share;

import android.app.Activity;
import android.text.TextUtils;
import android.util.Log;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.BaseRequestOptions;
import com.bumptech.glide.request.RequestOptions;
import com.clash.of.weixin.WeixinUtil;
import com.tencent.mm.opensdk.modelbase.BaseResp;
import com.tencent.mm.opensdk.modelmsg.SendMessageToWX;
import com.tencent.mm.opensdk.modelmsg.WXImageObject;
import com.tencent.mm.opensdk.modelmsg.WXMediaMessage;
import com.tencent.mm.opensdk.modelmsg.WXTextObject;
import com.tencent.mm.opensdk.modelmsg.WXWebpageObject;
import com.tencent.mm.opensdk.openapi.IWXAPI;
import com.tencent.mm.opensdk.openapi.WXAPIFactory;
import java.util.HashMap;
import org.hcg.IF.IF;
import org.hcg.IF.SDKConfig;

/* JADX INFO: loaded from: classes.dex */
public class WeChatShare extends BaseShare {
    private static final String TAG = "WeChatShare";
    public static final int TYPE_SESSION = 0;
    public static final int TYPE_TIMELINE = 1;
    private IWXAPI mApi;
    private String mApiKey = "wx18e5b56e133c99a5";
    private HashMap<String, ShareContent> mShareMap = new HashMap<>();

    private int wrapType(int i) {
        return i == 1 ? 4 : 2;
    }

    @Override // com.clash.of.share.BaseShare
    protected int getDefaultType() {
        return 2;
    }

    protected WeChatShare() {
    }

    public void setApiKey(String str) {
        this.mApiKey = str;
    }

    @Override // com.clash.of.share.BaseShare
    public void init(Activity activity) {
        super.init(activity);
        String apiKey = WeChatKeyManager.getApiKey(activity);
        this.mApiKey = apiKey;
        this.mApi = WXAPIFactory.createWXAPI(activity, apiKey);
    }

    @Override // com.clash.of.share.BaseShare
    public void destroy() {
        super.destroy();
        this.mShareMap.clear();
        this.mApi = null;
    }

    public IWXAPI getApi() {
        return this.mApi;
    }

    @Override // com.clash.of.share.BaseShare
    protected void shareInner(ShareContent shareContent) {
        if (isSupport()) {
            shareMessage(shareContent);
        } else {
            handlerNotSupport(shareContent);
        }
    }

    private void shareMessage(ShareContent shareContent) {
        try {
            if (!checkShareContent(shareContent)) {
                throw new IllegalArgumentException("Share content is null!!!");
            }
            if (this.mApi == null) {
                throw new IllegalArgumentException("IWXAPI is null!!!");
            }
            WXMediaMessage shareContent2 = getShareContent(shareContent);
            Log.d(TAG, "sendMessage content:" + shareContent.toString());
            IF.isSharing = true;
            SendMessageToWX.Req req = new SendMessageToWX.Req();
            req.transaction = ShareManager.buildTransactionId(shareContent.getType());
            req.message = shareContent2;
            if (4 == shareContent.getType()) {
                req.scene = 1;
            } else {
                req.scene = 0;
            }
            Log.d(TAG, "sendMessage transaction:" + req.transaction);
            this.mShareMap.put(req.transaction, shareContent);
            if (this.mApi.sendReq(req)) {
                return;
            }
            this.mShareMap.remove(req.transaction);
            throw new Exception("WeChat sendReq failed!!!");
        } catch (Exception unused) {
            notifyShareResult(shareContent, 2);
        }
    }

    private WXMediaMessage getShareContent(ShareContent shareContent) throws Exception {
        WXMediaMessage wXMediaMessage = new WXMediaMessage();
        wXMediaMessage.title = shareContent.getTitle();
        wXMediaMessage.description = shareContent.getContent();
        if (shareContent.hasUrl()) {
            if (TextUtils.isEmpty(wXMediaMessage.title)) {
                wXMediaMessage.title = SDKConfig.FB_APP_NAME;
            }
            wXMediaMessage.mediaObject = new WXWebpageObject(shareContent.getUrl());
        } else if (shareContent.hasImage()) {
            wXMediaMessage.mediaObject = new WXImageObject(Glide.with(this.mActivity).asBitmap().apply((BaseRequestOptions<?>) new RequestOptions().fitCenter()).load(shareContent.getImage()).into(1000, 1000).get());
        } else if (shareContent.hasTitle()) {
            wXMediaMessage.mediaObject = new WXTextObject(shareContent.getTitle());
        } else {
            wXMediaMessage.mediaObject = new WXTextObject(shareContent.getContent());
        }
        return wXMediaMessage;
    }

    public void onShareResult(BaseResp baseResp) {
        Log.d(TAG, "onShareResult");
        try {
            if (!isEnable()) {
                WeixinUtil.onShareResult(baseResp);
                return;
            }
            if (baseResp == null) {
                throw new IllegalArgumentException("Share resp is null!!!");
            }
            Log.d(TAG, "onShareResult errCode:" + baseResp.errCode + " type: " + baseResp.getType() + " transaction:" + baseResp.transaction);
            onShareResult(baseResp.transaction, baseResp.errCode);
        } catch (Exception e) {
            Log.e(TAG, "onShareResult", e);
        }
    }

    public void onShareResult(String str, int i) {
        try {
            Log.d(TAG, "onShareResult errCode:" + i + " transaction:" + str);
            ShareContent shareContentRemove = this.mShareMap.remove(str);
            if (shareContentRemove == null) {
                throw new IllegalArgumentException("Not match share for callback");
            }
            if (i == -2) {
                notifyShareResult(shareContentRemove, 3);
            } else {
                if (i != 0) {
                    return;
                }
                notifyShareResult(shareContentRemove, 1);
            }
        } catch (Exception e) {
            Log.e(TAG, "onShareResult", e);
        }
    }

    @Override // com.clash.of.share.BaseShare
    protected void handlerNotSupport(ShareContent shareContent) {
        Log.d(TAG, "Not support WeChat share!!!!");
        showUnSupportDialog("132221");
        notifyShareResult(shareContent, 2);
    }

    @Override // com.clash.of.share.BaseShare
    protected boolean isSupport() {
        IWXAPI iwxapi = this.mApi;
        if (iwxapi != null) {
            return iwxapi.isWXAppInstalled();
        }
        return false;
    }

    public static boolean isEnable() {
        return ShareManager.isEnable();
    }

    public void sendMessage(String str, String str2, int i) {
        share(new ShareContent(wrapType(i), str, null, str2));
    }

    public void sendMessage(String str, String str2, String str3, int i) {
        share(new ShareContent(wrapType(i), str, str2, str3, null));
    }
}
