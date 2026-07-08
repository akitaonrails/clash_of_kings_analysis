package com.elex.chatservice.config;

import com.elex.chatservice.ndk.ECGNativeJniAdapter;
import com.elex.chatservice.push.PushInfoManager;

/* JADX INFO: loaded from: classes.dex */
public class UserSetting {
    public static final int PUSH_TYPE_CHAT = 8;
    private boolean isAlliancePush = false;

    public boolean isAlliancePush() {
        return this.isAlliancePush;
    }

    public void setAlliancePush(boolean z) {
        setAlliancePush(z, false);
    }

    public void setAlliancePush(boolean z, boolean z2) {
        this.isAlliancePush = z;
        if (z2) {
            ECGNativeJniAdapter.setPushSettingSwitch(8, z);
        }
        PushInfoManager.upload();
    }
}
