package com.elex.chatservice.util;

/* JADX INFO: loaded from: classes3.dex */
public interface IJniCallHelper {
    <T> T excuteJNIMethod(String str, Object[] objArr);

    void excuteJNIVoidMethod(String str, Object[] objArr);
}
