package com.elex.chatservice.gswitch;

import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.ChatServiceManager;
import com.elex.chatservice.chatui.video.VideoManager;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.controller.ChatDot;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.gswitch.impl.SwitchInterface;
import com.elex.chatservice.net.URLManager;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class SwitchManager {
    private static final String TAG = "SwitchManager";
    private static final String TRUE_VALUE = "true";
    private static volatile boolean sInit;
    private static volatile boolean sInitResult;
    public static final String[] URLS = {"https://api-config.middle.elexapp.com/api/v1", "https://api-config.service.cok.chat/api/v1", "https://cok-chat.elex.com:9443/api/v1"};
    private static final Map<String, Boolean> sNativeSwitch = new ConcurrentHashMap();
    private static final Map<String, Boolean> sChatV1Switch = new ConcurrentHashMap();
    private static ArrayList<Listener> sSingleListeners = new ArrayList<>();

    public interface Listener {
        void onAfter();

        void onBefore();
    }

    public static boolean hasInit() {
        return sInit;
    }

    public static boolean isInitSuccess() {
        return sInitResult;
    }

    public static void setNativeSwitch(String str, boolean z) {
        sNativeSwitch.put(str, Boolean.valueOf(z));
    }

    public static boolean isEnable(String str) {
        try {
        } catch (Exception e) {
            SDKLog.e(TAG, "isEnable err:", e);
        }
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        Map<String, Boolean> map = sNativeSwitch;
        if (map.containsKey(str)) {
            return Boolean.TRUE.equals(map.get(str));
        }
        Map<String, Boolean> map2 = sChatV1Switch;
        if (map2.containsKey(str)) {
            return Boolean.TRUE.equals(map2.get(str));
        }
        return false;
    }

    public static boolean isDisable(String str) {
        return !isEnable(str);
    }

    public static void init(Object obj) {
        sInit = false;
        onBefore();
        initInner(obj);
        initOther();
        onAfter();
        sInit = true;
    }

    private static void initOther() {
        ChatServiceController.shouldShowTipWhenEnterCountryChannel = !((Boolean) JniController.getInstance().excuteJNIMethod("hasInfoOnGameServer", new Object[]{Constant.ECG_CHAT_SHOW_COUNTRY_TIP_KEY})).booleanValue();
        ChatServiceController.shouldShowTipWhenEnterAllianceChannel = !((Boolean) JniController.getInstance().excuteJNIMethod("hasInfoOnGameServer", new Object[]{Constant.ECG_CHAT_SHOW_ALLIANCE_TIP_KEY})).booleanValue();
        SDKLog.d(TAG, "initOther: shouldShowCountryTip:" + ChatServiceController.shouldShowTipWhenEnterCountryChannel + "\n shouldShowAllianceTip:" + ChatServiceController.shouldShowTipWhenEnterAllianceChannel);
    }

    private static void initInner(Object obj) {
        long jCurrentTimeMillis = System.currentTimeMillis();
        initNative(obj);
        initChat();
        ChatDot.dotMethodCostTime(ChatDot.METHOD_SWITCH, jCurrentTimeMillis);
    }

    private static void initNative(Object obj) {
        HashMap map;
        try {
            Map<String, Boolean> map2 = sNativeSwitch;
            map2.clear();
            map2.putAll(Constant.NATIVE_DEFAULT);
            if (obj != null && (obj instanceof HashMap) && (map = (HashMap) obj) != null && !map.isEmpty()) {
                for (Map.Entry entry : map.entrySet()) {
                    Boolean boolValueOf = Boolean.valueOf("true".equalsIgnoreCase((String) entry.getValue()));
                    SDKLog.d(TAG, "key:" + ((String) entry.getKey()) + "value:" + boolValueOf);
                    sNativeSwitch.put((String) entry.getKey(), boolValueOf);
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "initNative err:", e);
        }
    }

    private static void initChat() {
        if (isEnable(Constant.ECG_CHAT_GOOGLE_TO_ALI)) {
            SwitchInterface.Factory.create(URLManager.getInstance().getURLS()).init();
        } else {
            SwitchInterface.Factory.create(URLS).init();
        }
    }

    public static void initChat(JSONObject jSONObject, boolean z) {
        sInitResult = z;
        initChat(jSONObject);
    }

    public static void initChat(JSONObject jSONObject) {
        try {
            Map<String, Boolean> map = sChatV1Switch;
            map.clear();
            map.putAll(Constant.CHAT_DEFAULT);
            if (jSONObject == null) {
                return;
            }
            Iterator<String> itKeys = jSONObject.keys();
            while (itKeys.hasNext()) {
                String next = itKeys.next();
                sChatV1Switch.put(next, Boolean.valueOf(jSONObject.getBoolean(next)));
            }
            JniController.getInstance().excuteJNIMethod("onChatSwitchInitFinished", new Object[]{true});
            VideoManager.getInstance().getSplashManager().setSplashEnable(isDisable(Constant.CHAT_NO_PLAY_LAUNCH_VIDEO));
        } catch (Exception e) {
            SDKLog.e(TAG, "initChat err:", e);
        }
    }

    public static void addSingleListener(Listener listener) {
        sSingleListeners.add(listener);
    }

    private static void onBefore() {
        try {
            synchronized (SwitchManager.class) {
                for (Listener listener : sSingleListeners) {
                    if (listener != null) {
                        listener.onBefore();
                    }
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "onBefore:", e);
        }
    }

    private static void onAfter() {
        try {
            if (sInitResult) {
                ConfigManager.getInstance().init();
                ChatServiceManager.keepScreenOn();
                synchronized (SwitchManager.class) {
                    Iterator<Listener> it = sSingleListeners.iterator();
                    while (it.hasNext()) {
                        Listener next = it.next();
                        if (next != null) {
                            next.onAfter();
                        }
                        it.remove();
                    }
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "onAfter:", e);
        }
    }
}
