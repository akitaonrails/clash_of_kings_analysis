package net.aihelp.core.net.http.callback;

import net.aihelp.utils.TLog;

/* JADX INFO: loaded from: classes6.dex */
public abstract class ReqCallback<T> extends BaseCallback<T> {
    @Override // net.aihelp.core.net.http.callback.BaseCallback
    public void onAsyncFailure(String str, int i, String str2) {
    }

    @Override // net.aihelp.core.net.http.callback.BaseCallback
    public void onAsyncReqSuccess(T t) {
    }

    @Override // net.aihelp.core.net.http.callback.BaseCallback
    public void onReqSuccess(T t) {
    }

    @Override // net.aihelp.core.net.http.callback.BaseCallback
    public void onFailure(String str, int i, String str2) {
        TLog.e("ReqCallback onFailure: " + str + ", errorMsg: " + str2);
    }
}
