package com.elex.chatservice.config.impl;

/* JADX INFO: loaded from: classes.dex */
public interface ConfigInterface {
    void initConfig();

    public static class Factory {
        public static ConfigInterface create(String[] strArr) {
            return new ConfigV3Impl(strArr);
        }
    }
}
