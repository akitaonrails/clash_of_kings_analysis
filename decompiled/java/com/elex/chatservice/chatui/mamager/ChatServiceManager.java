package com.elex.chatservice.chatui.mamager;

import android.app.Activity;
import android.os.Looper;
import com.elex.chatservice.chatui.debug.ChatDebugManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.controller.ChatDot;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.ndk.ECGNativeJniWrapper;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import java.util.HashMap;
import java.util.Timer;
import java.util.TimerTask;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;

/* JADX INFO: loaded from: classes.dex */
public class ChatServiceManager {
    private static final String TAG = "ChatServiceManager";
    private static final ExecutorService sExecutor = Executors.newSingleThreadExecutor(ThreadFactoryUtils.threadFactory(TAG));
    private static volatile boolean sInit = false;

    public static void initChatService(final Object obj) {
        SDKLog.d(TAG, "initChatService");
        sExecutor.execute(new Runnable() { // from class: com.elex.chatservice.chatui.mamager.ChatServiceManager$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                ChatServiceManager.initChatServiceInSingleThread(obj);
            }
        });
    }

    public static boolean hasInitChatService() {
        return sInit;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void initChatServiceInSingleThread(Object obj) {
        SDKLog.d(TAG, "initChatServiceInSingleThread");
        try {
            ChatDot.clearTime();
            SwitchManager.init(obj);
            ChatDot.initTimeDot();
            if (!SwitchManager.isInitSuccess()) {
                SDKLog.d(TAG, "initChatServiceInSingleThread switch init failed.");
            } else {
                sInit = true;
                initRxTrueTime();
                SDKLog.d(TAG, "initChatServiceInSingleThread finished");
                try {
                    HashMap map = new HashMap();
                    map.put(RtspHeaders.Values.TIME, Long.valueOf(TimeManager.getInstance().getCurrentTimeMS()));
                    map.put("action", "init");
                    ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_SOCKET_CONNECT_BEGIN_INVOKER, map);
                } catch (Exception unused) {
                }
                WebSocketManager.getInstance().connect();
            }
            ChatDebugManager.debugDB();
            new Timer(ThreadFactoryUtils.timerName(TAG)).schedule(new TimerTask() { // from class: com.elex.chatservice.chatui.mamager.ChatServiceManager.1
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    DBManager.getInstance().deleteOldChatData(ConfigManager.getInstance().getChatSetting().getDeleteOldChatDataTriggerCount(), ConfigManager.getInstance().getChatSetting().getDeleteOldChatDataKeepCount());
                }
            }, 5000L);
        } catch (Exception e) {
            SDKLog.e(TAG, "initChatServiceInSingleThread", e);
        }
    }

    public static void keepScreenOn() {
        SDKLog.d(TAG, "keepScreenOn");
        if (SwitchManager.isDisable(Constant.CHAT_GAME_KEEP_SCREEN)) {
            SDKLog.d(TAG, "keepScreenOn disable!");
            return;
        }
        final Activity activity = ChatServiceController.hostActivity;
        if (activity == null || activity.isFinishing()) {
            SDKLog.d(TAG, "activity is null or finish");
        } else {
            activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.chatui.mamager.ChatServiceManager$$ExternalSyntheticLambda1
                @Override // java.lang.Runnable
                public final void run() {
                    ChatServiceManager.keepScreenOnOnUIThread(activity);
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void keepScreenOnOnUIThread(Activity activity) {
        if (activity != null) {
            try {
                if (!activity.isFinishing()) {
                    activity.getWindow().addFlags(128);
                    SDKLog.d(TAG, "keepScreenOnOnUIThread finish.");
                    return;
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "keepScreenOnOnUIThread err:", e);
                return;
            }
        }
        SDKLog.d(TAG, "activity is null or finish");
    }

    private static void initRxTrueTime() {
        if (SwitchManager.isEnable(Constant.CHAT_OPT_LOG_EVENT_TOGGLE)) {
            SDKLog.d(TAG, "日志开关开启了，进行时间校准");
        } else {
            SDKLog.d(TAG, "日志开关没有开启，不进行时间校准");
        }
    }

    public static boolean isMainThread() {
        try {
            return Looper.myLooper() == Looper.getMainLooper();
        } catch (Exception e) {
            SDKLog.e(TAG, "isMainThread err:", e);
            return false;
        }
    }
}
