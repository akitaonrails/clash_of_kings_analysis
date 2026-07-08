package com.elex.chatservice.chatui.message;

import android.app.Activity;
import android.os.Handler;
import android.os.Looper;
import android.os.Message;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;
import com.elex.chatservice.ndk.ECGNativeJniWrapper;
import com.elex.chatservice.view.dialog.DialogHelper;

/* JADX INFO: loaded from: classes.dex */
public class MessageClickManager {
    private static final String TAG = "MessageClickManager";
    private static final int WHAT_MESSAGE_WAIT_TIMEOUT = 200000;
    private String mCurrentParam;
    private Handler mHandler;
    private String mWebParamCache;

    public static class Instance {
        private static final MessageClickManager instance = new MessageClickManager();
    }

    public static MessageClickManager getInstance() {
        return Instance.instance;
    }

    private MessageClickManager() {
        this.mHandler = new Handler(Looper.getMainLooper()) { // from class: com.elex.chatservice.chatui.message.MessageClickManager.1
            @Override // android.os.Handler
            public void handleMessage(Message message) {
                super.handleMessage(message);
                if (message.what == MessageClickManager.WHAT_MESSAGE_WAIT_TIMEOUT) {
                    MessageClickManager.this.onHandlerGameWaitClickTimeout((String) message.obj);
                }
            }
        };
    }

    public String getWebViewParam() {
        if (TextUtils.isEmpty(this.mWebParamCache)) {
            this.mWebParamCache = ECGNativeJniAdapter.getWebViewActivityCenterPlayerParam();
        }
        return this.mWebParamCache;
    }

    public void handlerGameWaitClick(String str) {
        try {
            SDKLog.d(TAG, "onHandlerGameWaitClick param:" + str);
            this.mHandler.removeMessages(WHAT_MESSAGE_WAIT_TIMEOUT);
            this.mCurrentParam = str;
            int messageWaitGameTime = ConfigManager.getInstance().getChatSetting().getMessageWaitGameTime();
            Message messageObtainMessage = this.mHandler.obtainMessage(WHAT_MESSAGE_WAIT_TIMEOUT);
            messageObtainMessage.obj = str;
            this.mHandler.sendMessageDelayed(messageObtainMessage, messageWaitGameTime * 1000);
            ECGNativeJniWrapper.commonMessageClick(str);
        } catch (Exception unused) {
            SDKLog.e(TAG, "onHandlerGameWaitClick");
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onHandlerGameWaitClickTimeout(String str) {
        SDKLog.d(TAG, "onHandlerGameWaitClickTimeout param:" + str);
        onHandlerGameWaitClickResultOnMainThread(str, false, null);
    }

    public void onHandlerGameWaitClickResult(final String str, final boolean z, final String str2) {
        this.mHandler.post(new Runnable() { // from class: com.elex.chatservice.chatui.message.MessageClickManager.2
            @Override // java.lang.Runnable
            public void run() {
                MessageClickManager.this.onHandlerGameWaitClickResultOnMainThread(str, z, str2);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onHandlerGameWaitClickResultOnMainThread(String str, boolean z, String str2) {
        Activity currentActivity;
        SDKLog.d(TAG, "onHandlerGameWaitClickResultOnMainThread clickParam: " + str + ", shouldCloseChat: " + z + ", alertStr: " + str2);
        String str3 = this.mCurrentParam;
        if (str3 == null || !str3.equals(str)) {
            return;
        }
        try {
            currentActivity = ChatServiceController.getCurrentActivity();
        } catch (Exception e) {
            SDKLog.e(TAG, "onHandlerGameWaitClickResultOnMainThread err:", e);
        }
        if (currentActivity != null && !currentActivity.isFinishing()) {
            if (z) {
                ChatServiceController.showGameActivity(currentActivity, false);
            } else if (!TextUtils.isEmpty(str2)) {
                DialogHelper.showTipDialog(currentActivity, str2, 2000L);
            }
            this.mCurrentParam = null;
        }
    }
}
