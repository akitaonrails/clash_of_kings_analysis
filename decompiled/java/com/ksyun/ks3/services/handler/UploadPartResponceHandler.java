package com.ksyun.ks3.services.handler;

import com.ksyun.ks3.exception.Ks3Error;
import com.ksyun.ks3.model.HttpHeaders;
import com.ksyun.ks3.model.PartETag;
import com.ksyun.ks3.model.transfer.RequestProgressListener;
import org.apache.http.Header;

/* JADX INFO: loaded from: classes5.dex */
public abstract class UploadPartResponceHandler extends Ks3HttpResponceHandler implements RequestProgressListener {
    public final void onCancel() {
    }

    public abstract void onFailure(int i, Ks3Error ks3Error, Header[] headerArr, String str, Throwable th);

    public final void onFinish() {
    }

    public final void onProgress(int i, int i2) {
    }

    public final void onStart() {
    }

    public abstract void onSuccess(int i, Header[] headerArr, PartETag partETag);

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onSuccess(int i, Header[] headerArr, byte[] bArr) {
        onSuccess(i, headerArr, parse(headerArr));
    }

    @Override // com.ksyun.ks3.services.handler.Ks3HttpResponceHandler
    public final void onFailure(int i, Header[] headerArr, byte[] bArr, Throwable th) {
        onFailure(i, new Ks3Error(i, bArr, th), headerArr, bArr == null ? "" : new String(bArr), th);
    }

    private PartETag parse(Header[] headerArr) {
        PartETag partETag = new PartETag();
        for (Header header : headerArr) {
            if (header.getName().equals(HttpHeaders.ETag.toString())) {
                partETag.seteTag(header.getValue());
            }
        }
        return partETag;
    }
}
