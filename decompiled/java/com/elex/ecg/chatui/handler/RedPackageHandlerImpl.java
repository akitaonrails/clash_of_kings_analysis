package com.elex.ecg.chatui.handler;

import android.app.Activity;
import android.content.Context;
import android.content.DialogInterface;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import android.view.View;
import com.elex.chatservice.chatui.dialog.CustomDialog;
import com.elex.chatservice.chatui.handler.RedPackageHandler;
import com.elex.chatservice.chatui.mamager.RedPackageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.view.dialog.DialogHelper;
import com.elex.ecg.chatui.dialog.RedPackageDialog;
import com.elex.ecg.chatui.helper.GameAction;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.skin.R;

/* JADX INFO: loaded from: classes3.dex */
public class RedPackageHandlerImpl implements RedPackageHandler {
    private Context mCurrentContext;
    private MsgItem mCurrentItem;
    private Handler mHandler = new Handler(Looper.myLooper());
    private RedPackageDialog mRedPackageDialog;
    private CustomDialog mTipDialog;

    @Override // com.elex.chatservice.chatui.handler.RedPackageHandler
    public boolean handleOnClick(Context context, MsgItem msgItem) {
        if (msgItem == null || !msgItem.isRedPackageMessage()) {
            return false;
        }
        this.mCurrentItem = msgItem;
        this.mCurrentContext = context;
        if (RedPackageManager.getInstance().isCrossServerNow()) {
            showTipDialog(context, msgItem);
            return true;
        }
        if (msgItem.messageState == 0 || msgItem.isSelfMsg()) {
            GameAction.viewRedPackage(msgItem);
            return true;
        }
        showRedPackageDialog(context, msgItem);
        return true;
    }

    @Override // com.elex.chatservice.chatui.handler.RedPackageHandler
    public boolean handleStatus(String str, int i) {
        if (TextUtils.isEmpty(str) || i <= 0) {
            hideRedPackageDialog();
            MsgItem msgItem = this.mCurrentItem;
            if (msgItem != null) {
                GameAction.pickRedPackage(msgItem);
            }
            return true;
        }
        MsgItem msgItem2 = this.mCurrentItem;
        if (msgItem2 == null) {
            return false;
        }
        if (msgItem2.attachmentId.equals(str) && this.mCurrentItem.messageState == 1 && i != 1) {
            showRedPackageDialog(this.mCurrentContext, this.mCurrentItem);
            this.mCurrentItem.updateMessageState(i);
            return false;
        }
        hideRedPackageDialog();
        GameAction.pickRedPackage(this.mCurrentItem);
        return false;
    }

    @Override // com.elex.chatservice.chatui.handler.RedPackageHandler
    public void onClear() {
        hideTipDialog();
        hideRedPackageDialog();
        this.mCurrentContext = null;
        this.mCurrentItem = null;
    }

    private void showRedPackageDialog(final Context context, final MsgItem msgItem) {
        this.mHandler.post(new Runnable() { // from class: com.elex.ecg.chatui.handler.RedPackageHandlerImpl.1
            @Override // java.lang.Runnable
            public void run() {
                RedPackageHandlerImpl.this.showRedPackageDialogOnUIThread(context, msgItem);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showRedPackageDialogOnUIThread(Context context, final MsgItem msgItem) {
        hideRedPackageDialogOnUIThread();
        RedPackageDialog redPackageDialog = new RedPackageDialog(context, R.style.EcgFullScreenDialog);
        this.mRedPackageDialog = redPackageDialog;
        redPackageDialog.setCancelable(true);
        if (context instanceof Activity) {
            this.mRedPackageDialog.setOwnerActivity((Activity) context);
        }
        this.mRedPackageDialog.setOnDismissListener(new DialogInterface.OnDismissListener() { // from class: com.elex.ecg.chatui.handler.RedPackageHandlerImpl.2
            @Override // android.content.DialogInterface.OnDismissListener
            public void onDismiss(DialogInterface dialogInterface) {
                MsgItem msgItem2 = msgItem;
                if (msgItem2 == null || msgItem2.messageState != 4) {
                    return;
                }
                msgItem.sendState = 1;
            }
        });
        this.mRedPackageDialog.showRedPackage(msgItem);
    }

    private void hideRedPackageDialog() {
        this.mHandler.post(new Runnable() { // from class: com.elex.ecg.chatui.handler.RedPackageHandlerImpl.3
            @Override // java.lang.Runnable
            public void run() {
                RedPackageHandlerImpl.this.hideRedPackageDialogOnUIThread();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void hideRedPackageDialogOnUIThread() {
        DialogHelper.dialogDismissSafe(this.mRedPackageDialog);
        this.mRedPackageDialog = null;
    }

    private void showTipDialog(final Context context, final MsgItem msgItem) {
        this.mHandler.post(new Runnable() { // from class: com.elex.ecg.chatui.handler.RedPackageHandlerImpl.4
            @Override // java.lang.Runnable
            public void run() {
                RedPackageHandlerImpl.this.showTipDialogOnUIThread(context, msgItem);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showTipDialogOnUIThread(Context context, MsgItem msgItem) {
        hideTipDialogOnUIThread();
        CustomDialog customDialog = new CustomDialog(context);
        this.mTipDialog = customDialog;
        customDialog.setCancelable(false);
        this.mTipDialog.show();
        this.mTipDialog.setTitle(null, LanguageManager.getLangKey(LanguageKey.KEY_CROSS_SERVICE_TIP));
        this.mTipDialog.setLeftButton(false);
        this.mTipDialog.setRightButton(LanguageManager.getLangKey("confirm"), true, new View.OnClickListener() { // from class: com.elex.ecg.chatui.handler.RedPackageHandlerImpl.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                RedPackageHandlerImpl.this.hideTipDialogOnUIThread();
            }
        });
    }

    private void hideTipDialog() {
        this.mHandler.post(new Runnable() { // from class: com.elex.ecg.chatui.handler.RedPackageHandlerImpl.6
            @Override // java.lang.Runnable
            public void run() {
                RedPackageHandlerImpl.this.hideTipDialogOnUIThread();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void hideTipDialogOnUIThread() {
        DialogHelper.dialogDismissSafe(this.mTipDialog);
        this.mTipDialog = null;
    }
}
