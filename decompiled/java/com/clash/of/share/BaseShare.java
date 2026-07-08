package com.clash.of.share;

import android.app.Activity;
import android.app.AlertDialog;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.LanguageManager;
import org.hcg.stac.empire.sns.FBUtil;

/* JADX INFO: loaded from: classes.dex */
public abstract class BaseShare implements IShare {
    private static final String TAG = "BaseShare";
    protected Activity mActivity;

    protected abstract int getDefaultType();

    protected abstract void handlerNotSupport(ShareContent shareContent);

    protected abstract boolean isSupport();

    protected abstract void shareInner(ShareContent shareContent);

    public void init(Activity activity) {
        Log.d(TAG, "init");
        this.mActivity = activity;
    }

    public void destroy() {
        Log.d(TAG, "destroy");
        this.mActivity = null;
    }

    @Override // com.clash.of.share.IShare
    public void share(ShareContent shareContent) {
        shareOnShareThread(shareContent);
    }

    private void shareOnShareThread(final ShareContent shareContent) {
        ShareManager.sExecutor.execute(new Runnable() { // from class: com.clash.of.share.BaseShare.1
            @Override // java.lang.Runnable
            public void run() {
                BaseShare.this.shareInner(shareContent);
            }
        });
    }

    private boolean needNotify(ShareContent shareContent) {
        if (shareContent == null) {
            return false;
        }
        int type = shareContent.getType();
        return type == 1 || type == 2 || type == 4 || type == 3;
    }

    protected void notifyShareResult(ShareContent shareContent, int i) {
        Log.d(TAG, "notifyShareResult");
        try {
            if (!checkShareContent(shareContent)) {
                throw new IllegalArgumentException("Share content is null!!!");
            }
            if (needNotify(shareContent)) {
                FBUtil.nativeFbDialogResult(i);
            }
            if (shareContent.hasListener()) {
                shareContent.getListener().onShareResult(shareContent.getType(), i);
            } else {
                JniController.getInstance().excuteJNIVoidMethod("notifyShareResult", new Object[]{Integer.valueOf(i), Integer.valueOf(shareContent == null ? getDefaultType() : shareContent.getType())});
            }
        } catch (Exception e) {
            Log.e(TAG, "notifyShareResult", e);
        }
    }

    protected void showUnSupportDialog(final String str) {
        runOnUiThread(new Runnable() { // from class: com.clash.of.share.BaseShare.2
            @Override // java.lang.Runnable
            public void run() {
                if (BaseShare.this.mActivity == null || BaseShare.this.mActivity.isFinishing()) {
                    return;
                }
                new AlertDialog.Builder(BaseShare.this.mActivity).setMessage(LanguageManager.getLangByKey(str)).show();
            }
        });
    }

    protected boolean isHttp(String str) {
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        return str.startsWith("http") || str.startsWith("https");
    }

    protected void runOnUiThread(Runnable runnable) {
        new Handler(Looper.getMainLooper()).post(runnable);
    }

    protected boolean checkShareContent(ShareContent shareContent) {
        return (shareContent == null || shareContent.isEmpty()) ? false : true;
    }

    protected static void checkActivity(Activity activity) {
        if (activity == null || activity.isFinishing()) {
            throw new IllegalArgumentException("Activity is null or finish!!!");
        }
    }
}
