package com.ksyun.ks3.services.handler;

import com.loopj.android.http.AsyncHttpResponseHandler;
import com.loopj.android.http.ResponseHandlerInterface;
import org.apache.http.Header;
import org.apache.http.HttpResponse;

/* JADX INFO: loaded from: classes5.dex */
public abstract class Ks3HttpResponceHandler extends AsyncHttpResponseHandler {
    public void onFailure(int i, Header[] headerArr, byte[] bArr, Throwable th) {
    }

    public final void onPostProcessResponse(ResponseHandlerInterface responseHandlerInterface, HttpResponse httpResponse) {
    }

    public final void onPreProcessResponse(ResponseHandlerInterface responseHandlerInterface, HttpResponse httpResponse) {
    }

    public final void onRetry(int i) {
    }

    public void onSuccess(int i, Header[] headerArr, byte[] bArr) {
    }
}
