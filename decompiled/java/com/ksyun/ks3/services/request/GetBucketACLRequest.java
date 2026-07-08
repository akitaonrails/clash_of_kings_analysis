package com.ksyun.ks3.services.request;

import com.ksyun.ks3.auth.ValidateUtil;
import com.ksyun.ks3.exception.Ks3ClientException;
import com.ksyun.ks3.model.HttpMethod;

/* JADX INFO: loaded from: classes5.dex */
public class GetBucketACLRequest extends Ks3HttpRequest {
    private static final long serialVersionUID = 1509787613917335360L;
    String acl;

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    protected void setupRequest() throws Ks3ClientException {
        setHttpMethod(HttpMethod.GET);
        addParams("acl", this.acl);
    }

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    protected void validateParams() throws Ks3ClientException {
        if (ValidateUtil.validateBucketName(getBucketname()) == null) {
            throw new Ks3ClientException("bucket name is not correct");
        }
    }

    public GetBucketACLRequest(String str) {
        setBucketname(str);
    }
}
