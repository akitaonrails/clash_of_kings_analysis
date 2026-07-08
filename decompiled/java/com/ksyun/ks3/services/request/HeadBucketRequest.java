package com.ksyun.ks3.services.request;

import com.ksyun.ks3.auth.ValidateUtil;
import com.ksyun.ks3.exception.Ks3ClientException;
import com.ksyun.ks3.model.HttpMethod;

/* JADX INFO: loaded from: classes5.dex */
public class HeadBucketRequest extends Ks3HttpRequest {
    private static final long serialVersionUID = -3575015587209514328L;

    public HeadBucketRequest(String str) {
        super.setBucketname(str);
    }

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    public void setBucketname(String str) {
        super.setBucketname(str);
    }

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    protected void setupRequest() throws Ks3ClientException {
        setHttpMethod(HttpMethod.HEAD);
    }

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    protected void validateParams() throws Ks3ClientException {
        if (ValidateUtil.validateBucketName(getBucketname()) == null) {
            throw new Ks3ClientException("bucket name is not correct");
        }
    }
}
