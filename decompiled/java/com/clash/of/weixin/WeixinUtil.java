package com.clash.of.weixin;

import android.app.AlertDialog;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.util.Log;
import android.widget.Toast;
import com.clash.of.share.ShareManager;
import com.clash.of.share.WeChatShare;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.image.AsyncImageLoader;
import com.elex.chatservice.image.ImageLoaderListener;
import com.elex.chatservice.model.LanguageManager;
import com.hcg.cok.StorageAdapter;
import com.tencent.mm.opensdk.modelbase.BaseResp;
import com.tencent.mm.opensdk.modelmsg.SendMessageToWX;
import com.tencent.mm.opensdk.modelmsg.WXImageObject;
import com.tencent.mm.opensdk.modelmsg.WXMediaMessage;
import com.tencent.mm.opensdk.modelmsg.WXTextObject;
import com.tencent.mm.opensdk.modelmsg.WXWebpageObject;
import java.io.File;
import net.londatiga.android.R;
import org.hcg.IF.IF;
import org.hcg.IF.SDKConfig;
import org.hcg.stac.empire.sns.FBUtil;

/* JADX INFO: loaded from: classes.dex */
public class WeixinUtil {
    public static int WEIXIN_TYPE = IF.TYPE_WEIXIN;
    private static final String tag = "weixin";

    public static void sendMessageToWeixin(final String str, final String str2, final int i) {
        if (WeChatShare.isEnable()) {
            ShareManager.getWeChatShare().sendMessage(str, str2, i);
            return;
        }
        if (str2 == null) {
            return;
        }
        Log.d("weixin", "sendMessageToWeixin message" + str + "iconURL" + str2);
        IF.getInstance().runOnUiThread(new Runnable() { // from class: com.clash.of.weixin.WeixinUtil.1
            @Override // java.lang.Runnable
            public void run() {
                if (!ShareManager.getWeChatShare().getApi().isWXAppInstalled()) {
                    new AlertDialog.Builder(IF.getContext()).setMessage(LanguageManager.getLangByKey("132221")).show();
                    FBUtil.nativeFbDialogResult(3);
                    return;
                }
                if (str2.length() <= 0) {
                    WXTextObject wXTextObject = new WXTextObject();
                    wXTextObject.text = str;
                    WXMediaMessage wXMediaMessage = new WXMediaMessage();
                    wXMediaMessage.mediaObject = wXTextObject;
                    wXMediaMessage.description = str;
                    WeixinUtil.sendReq(wXMediaMessage, i);
                    return;
                }
                StorageAdapter.getExternalStorageDirectory().getAbsolutePath();
                Log.d("weixin", "weixin tempName=" + str2.substring(str2.lastIndexOf("/") + 1, str2.indexOf(".png")));
                if (str2.indexOf("http") != -1) {
                    try {
                        WXImageObject wXImageObject = new WXImageObject();
                        wXImageObject.imagePath = str2;
                        WXMediaMessage wXMediaMessage2 = new WXMediaMessage();
                        wXMediaMessage2.mediaObject = wXImageObject;
                        WeixinUtil.sendReq(wXMediaMessage2, i);
                        return;
                    } catch (Exception e) {
                        e.printStackTrace();
                        return;
                    }
                }
                if (!new File(str2).exists()) {
                    Toast.makeText(IF.getInstance(), "File not exist", 1).show();
                    return;
                }
                Log.d("weixin", "sendMessageToWeixin loadBitmapFromStore  iconURL" + str2);
                AsyncImageLoader.getInstance().loadBitmapFromStore(str2, new ImageLoaderListener() { // from class: com.clash.of.weixin.WeixinUtil.1.1
                    @Override // com.elex.chatservice.image.ImageLoaderListener
                    public void onImageLoaded(Bitmap bitmap) {
                        if (bitmap == null) {
                            Log.d("weixin", "weixin Bitmap null");
                            return;
                        }
                        WXImageObject wXImageObject2 = new WXImageObject(bitmap);
                        WXMediaMessage wXMediaMessage3 = new WXMediaMessage();
                        wXMediaMessage3.mediaObject = wXImageObject2;
                        wXMediaMessage3.description = str;
                        WeixinUtil.sendReq(wXMediaMessage3, i);
                        Log.d("weixin", "weixin message=" + str + " icon= " + str2);
                    }
                });
            }
        });
    }

    public static void shareHtmlWeiXin(final String str, final String str2, final String str3, final int i) {
        if (WeChatShare.isEnable()) {
            ShareManager.getWeChatShare().sendMessage(str, str2, str3, i);
            return;
        }
        Log.d("weixin", "shareHtmlWeiXin message" + str2 + " html" + str3);
        IF.getInstance().runOnUiThread(new Runnable() { // from class: com.clash.of.weixin.WeixinUtil.2
            @Override // java.lang.Runnable
            public void run() {
                if (!ShareManager.getWeChatShare().getApi().isWXAppInstalled()) {
                    new AlertDialog.Builder(IF.getContext()).setMessage(LanguageManager.getLangByKey("132221")).show();
                    FBUtil.nativeFbDialogResult(3);
                    return;
                }
                try {
                    WXWebpageObject wXWebpageObject = new WXWebpageObject();
                    wXWebpageObject.webpageUrl = str3;
                    WXMediaMessage wXMediaMessage = new WXMediaMessage(wXWebpageObject);
                    String str4 = str;
                    if (str4 != null && !str4.equals("")) {
                        wXMediaMessage.title = str;
                    } else {
                        wXMediaMessage.title = SDKConfig.FB_APP_NAME;
                    }
                    wXMediaMessage.description = str2;
                    wXMediaMessage.setThumbImage(BitmapFactory.decodeResource(IF.getContext().getResources(), R.drawable.cok_icon));
                    WeixinUtil.sendReq(wXMediaMessage, i);
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void sendReq(WXMediaMessage wXMediaMessage, int i) {
        if (ShareManager.getWeChatShare().getApi() != null) {
            IF.isSharing = true;
            SendMessageToWX.Req req = new SendMessageToWX.Req();
            req.transaction = "cok_" + String.valueOf(System.currentTimeMillis());
            req.message = wXMediaMessage;
            if (i == 0) {
                req.scene = 0;
                WEIXIN_TYPE = IF.TYPE_WEIXIN;
            } else {
                req.scene = 1;
                WEIXIN_TYPE = IF.TYPE_WEIXIN_CIRCLE;
            }
            ShareManager.getWeChatShare().getApi().sendReq(req);
        }
    }

    public static void onShareResult(BaseResp baseResp) {
        FBUtil.nativeFbDialogResult(baseResp.errCode);
        int i = baseResp.errCode;
        if (i == -2) {
            JniController.getInstance().excuteJNIVoidMethod("notifyShareResult", new Object[]{Integer.valueOf(IF.REQUEST_CANCEL), Integer.valueOf(WEIXIN_TYPE)});
        } else {
            if (i != 0) {
                return;
            }
            JniController.getInstance().excuteJNIVoidMethod("notifyShareResult", new Object[]{Integer.valueOf(IF.REQUEST_SUCESS), Integer.valueOf(WEIXIN_TYPE)});
        }
    }
}
