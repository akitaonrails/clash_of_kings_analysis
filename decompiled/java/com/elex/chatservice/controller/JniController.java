package com.elex.chatservice.controller;

import com.elex.chatservice.util.IJniCallHelper;

/* JADX INFO: loaded from: classes.dex */
public class JniController {
    private static JniController _instance;
    public static IJniCallHelper jniHelper;

    private JniController() {
    }

    public static JniController getInstance() {
        if (_instance == null) {
            synchronized (JniController.class) {
                if (_instance == null) {
                    _instance = new JniController();
                }
            }
        }
        return _instance;
    }

    public <T> T excuteJNIMethod(String str, Object[] objArr) {
        IJniCallHelper iJniCallHelper = jniHelper;
        if (iJniCallHelper != null) {
            return (T) iJniCallHelper.excuteJNIMethod(str, objArr);
        }
        return null;
    }

    public void excuteJNIVoidMethod(String str, Object[] objArr) {
        IJniCallHelper iJniCallHelper = jniHelper;
        if (iJniCallHelper != null) {
            iJniCallHelper.excuteJNIVoidMethod(str, objArr);
        }
    }
}
