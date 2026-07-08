package com.elex.chatservice.gswitch.impl;

/* JADX INFO: loaded from: classes3.dex */
public interface SwitchInterface {
    void init();

    public static class Factory {
        public static SwitchInterface create(String[] strArr) {
            return new SwitchV3Impl(strArr);
        }
    }
}
