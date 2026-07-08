package com.ksyun.ks3.services;

import com.ksyun.ks3.auth.AuthEvent;

/* JADX INFO: loaded from: classes5.dex */
public abstract class Ks3AuthHandler {
    public boolean isNeedCalculateAuth = true;

    public abstract void onFailure(AuthEvent authEvent);

    public abstract void onSuccess(AuthEvent authEvent);

    public void onSuccessEvent(AuthEvent authEvent) {
        onSuccess(authEvent);
    }

    public void onFailureEvent(AuthEvent authEvent) {
        onFailure(authEvent);
    }
}
