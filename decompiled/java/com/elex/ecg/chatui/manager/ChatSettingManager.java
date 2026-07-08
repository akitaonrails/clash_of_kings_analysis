package com.elex.ecg.chatui.manager;

import com.elex.ecg.chatui.viewmodel.IChatSettingView;
import com.elex.ecg.chatui.viewmodel.impl.AlliancePushSettingView;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ChatSettingManager {
    private static volatile ChatSettingManager sInstance;

    public static ChatSettingManager getInstance() {
        if (sInstance == null) {
            synchronized (ChatSettingManager.class) {
                if (sInstance == null) {
                    sInstance = new ChatSettingManager();
                }
            }
        }
        return sInstance;
    }

    private ChatSettingManager() {
    }

    public List<IChatSettingView> getChatSettings(String str, int i) {
        ArrayList arrayList = new ArrayList();
        if (i == 4) {
            arrayList.add(new AlliancePushSettingView(ConfigManager.isAlliancePush()));
        }
        return arrayList;
    }

    public void checkAlliancePushSetting(boolean z) {
        ConfigManager.setAlliancePush(z);
    }
}
