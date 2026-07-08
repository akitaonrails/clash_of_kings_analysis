package org.cocos2dx.lib;

import android.app.AlertDialog;
import android.content.DialogInterface;
import android.os.Handler;
import android.os.Message;
import android.widget.Toast;
import java.lang.ref.WeakReference;
import org.cocos2dx.ext.Native;
import org.hcg.IF.IF;

/* JADX INFO: loaded from: classes7.dex */
public class Cocos2dxHandler extends Handler {
    public static final int CHOOSE_PICTURE = 72001;
    public static final int CHOOSE_VIDEO = 72004;
    public static final int CLIP_CHOOSED_PICTURE = 720003;
    public static final int CLIP_TAKEN_PICTURE = 72002;
    public static final int HADNLER_GET_APKCODE = 66666;
    public static final int HADNLER_RESET_FRONTIMAGE = 99999;
    public static final int HANDLER_SHOW_DIALOG = 1;
    public static final int HANDLER_SHOW_DIALOG_WITH_LISTENER = 33233;
    public static final int HANDLER_SHOW_EDITBOX_DIALOG = 2;
    public static final int HANDLER_SHOW_TOAST = 71001;
    public static final int TAKE_PICTURE = 72000;
    private WeakReference<Cocos2dxActivity> mActivity;

    public Cocos2dxHandler(Cocos2dxActivity cocos2dxActivity) {
        this.mActivity = new WeakReference<>(cocos2dxActivity);
    }

    @Override // android.os.Handler
    public void handleMessage(Message message) {
        int i = message.what;
        if (i == 1) {
            showDialog(message);
            return;
        }
        if (i != 2) {
            switch (i) {
                case HANDLER_SHOW_DIALOG_WITH_LISTENER /* 33233 */:
                    showDialogWithListener(message);
                    break;
                case HADNLER_GET_APKCODE /* 66666 */:
                    Native.nativeAPKCode(IF.getInstance());
                    break;
                case HANDLER_SHOW_TOAST /* 71001 */:
                    Toast.makeText(IF.getInstance(), (String) message.obj, 1).show();
                    break;
                case HADNLER_RESET_FRONTIMAGE /* 99999 */:
                    this.mActivity.get().removeFrontImage();
                    break;
            }
            return;
        }
        showEditBoxDialog(message);
    }

    private void showDialog(Message message) {
        Cocos2dxActivity cocos2dxActivity = this.mActivity.get();
        DialogMessage dialogMessage = (DialogMessage) message.obj;
        new AlertDialog.Builder(cocos2dxActivity).setTitle(dialogMessage.titile).setMessage(dialogMessage.message).setPositiveButton("OK", new DialogInterface.OnClickListener() { // from class: org.cocos2dx.lib.Cocos2dxHandler.1
            @Override // android.content.DialogInterface.OnClickListener
            public void onClick(DialogInterface dialogInterface, int i) {
            }
        }).setCancelable(false).create().show();
    }

    private void showDialogWithListener(Message message) {
        Cocos2dxActivity cocos2dxActivity = this.mActivity.get();
        DialogMessageWithListener dialogMessageWithListener = (DialogMessageWithListener) message.obj;
        AlertDialog.Builder builder = new AlertDialog.Builder(cocos2dxActivity);
        builder.setTitle(dialogMessageWithListener.titile);
        builder.setMessage(dialogMessageWithListener.message);
        builder.setPositiveButton("OK", dialogMessageWithListener.posListener);
        if (dialogMessageWithListener.negListener != null) {
            builder.setNegativeButton("Cancel", dialogMessageWithListener.negListener);
        }
        builder.setCancelable(false);
        builder.create().show();
    }

    private void showEditBoxDialog(Message message) {
        EditBoxMessage editBoxMessage = (EditBoxMessage) message.obj;
        new Cocos2dxEditBoxDialog(this.mActivity.get(), editBoxMessage.title, editBoxMessage.content, editBoxMessage.inputMode, editBoxMessage.inputFlag, editBoxMessage.returnType, editBoxMessage.maxLength).show();
    }

    public static class DialogMessage {
        public String message;
        public String titile;

        public DialogMessage(String str, String str2) {
            this.titile = str;
            this.message = str2;
        }
    }

    public static class DialogMessageWithListener {
        public String message;
        public DialogInterface.OnClickListener negListener;
        public DialogInterface.OnClickListener posListener;
        public String titile;

        public DialogMessageWithListener(String str, String str2, DialogInterface.OnClickListener onClickListener, DialogInterface.OnClickListener onClickListener2) {
            this.titile = str;
            this.message = str2;
            this.posListener = onClickListener;
            this.negListener = onClickListener2;
        }
    }

    public static class EditBoxMessage {
        public String content;
        public int inputFlag;
        public int inputMode;
        public int maxLength;
        public int returnType;
        public String title;

        public EditBoxMessage(String str, String str2, int i, int i2, int i3, int i4) {
            this.content = str2;
            this.title = str;
            this.inputMode = i;
            this.inputFlag = i2;
            this.returnType = i3;
            this.maxLength = i4;
        }
    }
}
