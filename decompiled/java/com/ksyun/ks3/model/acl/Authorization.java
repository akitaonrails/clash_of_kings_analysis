package com.ksyun.ks3.model.acl;

/* JADX INFO: loaded from: classes5.dex */
public class Authorization {
    private String accessKeyId;
    private String accessKeySecret;

    public Authorization(String str, String str2) {
        this.accessKeyId = str;
        this.accessKeySecret = str2;
    }

    public String getAccessKeyId() {
        return this.accessKeyId;
    }

    public void setAccessKeyId(String str) {
        this.accessKeyId = str;
    }

    public String getAccessKeySecret() {
        return this.accessKeySecret;
    }

    public void setAccessKeySecret(String str) {
        this.accessKeySecret = str;
    }
}
