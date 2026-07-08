package com.ksyun.ks3.model.result;

/* JADX INFO: loaded from: classes5.dex */
public class CompleteMultipartUploadResult {
    private String bucket;
    private String eTag;
    private String key;
    private String location;

    public String toString() {
        return "CompleteMultipartUploadResult[location=" + this.location + ";bucket=" + this.bucket + ";key=" + this.key + ";eTag=" + this.eTag + "]";
    }

    public String getLocation() {
        return this.location;
    }

    public void setLocation(String str) {
        this.location = str;
    }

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

    public String geteTag() {
        return this.eTag;
    }

    public void seteTag(String str) {
        this.eTag = str;
    }
}
