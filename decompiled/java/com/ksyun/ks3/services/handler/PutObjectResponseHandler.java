package com.ksyun.ks3.services.handler;

import com.ksyun.ks3.exception.Ks3Error;
import com.ksyun.ks3.model.transfer.RequestProgressListener;
import org.apache.http.Header;

/* JADX INFO: loaded from: classes5.dex */
public abstract class PutObjectResponseHandler extends Ks3HttpResponceHandler implements RequestProgressListener {
    public final void onProgress(int i, int i2) {
    }

    public abstract void onTaskCancel();

    public abstract void onTaskFailure(int i, Ks3Error ks3Error, Header[] headerArr, String str, Throwable th);

    public abstract void onTaskFinish();

    public abstract void onTaskStart();

    public abstract void onTaskSuccess(int i, Header[] headerArr);

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onSuccess(int i, Header[] headerArr, byte[] bArr) {
        onTaskSuccess(i, headerArr);
    }

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onFailure(int i, Header[] headerArr, byte[] bArr, Throwable th) {
        onTaskFailure(i, new Ks3Error(i, bArr, th), headerArr, bArr == null ? "" : new String(bArr), th);
    }

    public final void onStart() {
        onTaskStart();
    }

    public final void onFinish() {
        onTaskFinish();
    }

    public final void onCancel() {
        onTaskCancel();
    }
}
