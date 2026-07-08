package com.ksyun.ks3.model.result;

import com.ksyun.ks3.model.Ks3Object;
import com.ksyun.ks3.util.StringUtils;

/* JADX INFO: loaded from: classes5.dex */
public class GetObjectResult {
    private Ks3Object object = new Ks3Object();
    private boolean ifModified = true;
    private boolean ifPreconditionSuccess = true;

    public String toString() {
        return StringUtils.object2string(this);
    }

    public Ks3Object getObject() {
        return this.object;
    }

    public void setObject(Ks3Object ks3Object) {
        this.object = ks3Object;
    }

    public boolean isIfModified() {
        return this.ifModified;
    }

    public void setIfModified(boolean z) {
        this.ifModified = z;
    }

    public boolean isIfPreconditionSuccess() {
        return this.ifPreconditionSuccess;
    }

    public void setIfPreconditionSuccess(boolean z) {
        this.ifPreconditionSuccess = z;
    }
}
