package com.elex.chatservice.util;

/* JADX INFO: loaded from: classes3.dex */
public interface IAnalyticTracker {
    void exitToApp();

    String getGameDeviceId();

    String getPublishChannelName();

    void trackException(String str, String str2, String str3, String str4);

    void trackMessage(String str, String... strArr);

    void trackValue(String str, Object... objArr);

    void transportMail(String str, int i);

    void transportMailArray(String str);
}
