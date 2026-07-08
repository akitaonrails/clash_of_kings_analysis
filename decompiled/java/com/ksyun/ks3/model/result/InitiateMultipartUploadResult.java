package com.ksyun.ks3.model.result;

/* JADX INFO: loaded from: classes5.dex */
public class InitiateMultipartUploadResult {
    private String bucket;
    private String key;
    private String uploadId;

    public String getBucket() {
        return this.bucket;
    }

    public void setBucket(String str) {
        this.bucket = str;
    }

    public String getKey() {
        return this.key;
    }

    public void setKey(String str) {
        this.key = str;
    }

    public String getUploadId() {
        return this.uploadId;
    }

    public void setUploadId(String str) {
        this.uploadId = str;
    }

    public String toString() {
        return "InitiateMultipartUploadResult[bucket=" + this.bucket + ";key=" + this.key + ";uploadId=" + this.uploadId + "]";
    }
}
