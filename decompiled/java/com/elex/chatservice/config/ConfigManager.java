package com.elex.chatservice.config;

import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.config.impl.ConfigInterface;
import com.elex.chatservice.controller.ChatDot;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.net.URLManager;
import java.util.ArrayList;
import java.util.Iterator;

/* JADX INFO: loaded from: classes.dex */
public class ConfigManager {
    private static final String TAG = "ConfigManager";
    public static final String[] URLS = {"https://api-config.middle.elexapp.com/api/v1global_config", "https://api-config.service.cok.chat/api/v1global_config", "https://cok-chat.elex.com:9443/api/v1global_config"};
    private final AutoTranslateConfig autoTranslateConfig;
    private final ChatSetting chatSetting;
    private volatile boolean hasInit;
    private volatile boolean isInitResult;
    private ArrayList<Listener> listeners;
    private final UserSetting userSetting;

    public interface Listener {
        void onAfter();

        void onBefore();
    }

    private static class Instance {
        public static final ConfigManager instance = new ConfigManager();

        private Instance() {
        }
    }

    public static ConfigManager getInstance() {
        return Instance.instance;
    }

    private ConfigManager() {
        this.listeners = new ArrayList<>();
        this.chatSetting = new ChatSetting();
        this.userSetting = new UserSetting();
        this.autoTranslateConfig = new AutoTranslateConfig();
    }

    public ChatSetting getChatSetting() {
        return this.chatSetting;
    }

    public void setChatSetting(ChatSetting chatSetting) {
        this.chatSetting.copy(chatSetting);
    }

    public UserSetting getUserSetting() {
        return this.userSetting;
    }

    public AutoTranslateConfig getAutoTranslateConfig() {
        return this.autoTranslateConfig;
    }

    public void setAutoTranslateConfig(AutoTranslateConfig autoTranslateConfig) {
        this.autoTranslateConfig.copy(autoTranslateConfig);
    }

    public boolean hasInit() {
        return this.hasInit;
    }

    public void init() {
        this.hasInit = false;
        onBefore();
        initConfig();
        this.hasInit = true;
        onAfter();
    }

    public void setInitResult(boolean z) {
        this.isInitResult = z;
    }

    public boolean isInitResult() {
        return this.isInitResult;
    }

    private void initConfig() {
        long jCurrentTimeMillis = System.currentTimeMillis();
        if (SwitchManager.isEnable(Constant.ECG_CHAT_GOOGLE_TO_ALI)) {
            ConfigInterface.Factory.create(URLManager.getInstance().getURLS()).initConfig();
        } else {
            ConfigInterface.Factory.create(URLS).initConfig();
        }
        ChatDot.dotMethodCostTime(ChatDot.METHOD_GLOBAL_CONFIG, jCurrentTimeMillis);
    }

    public void addSingleListener(Listener listener) {
        this.listeners.add(listener);
    }

    private void onBefore() {
        try {
            synchronized (ConfigManager.class) {
                for (Listener listener : this.listeners) {
                    if (listener != null) {
                        listener.onBefore();
                    }
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "onBefore:", e);
        }
    }

    private void onAfter() {
        try {
            if (this.isInitResult) {
                synchronized (ConfigManager.class) {
                    Iterator<Listener> it = this.listeners.iterator();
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
