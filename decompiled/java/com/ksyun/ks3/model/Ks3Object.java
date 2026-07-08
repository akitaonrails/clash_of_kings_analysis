package com.ksyun.ks3.model;

import java.io.File;

/* JADX INFO: loaded from: classes5.dex */
public class Ks3Object {
    private File file;
    private ObjectMetadata objectMetadata;
    private String redirectLocation;
    private String key = null;
    private String bucketName = null;

    public String toString() {
        return "Ks3Object[bucket=" + this.bucketName + ";key=" + this.key + ";redirectLocation=" + this.redirectLocation + ";objectMetadata=" + this.objectMetadata + "]";
    }

    public String getKey() {
        return this.key;
    }

    public void setKey(String str) {
        this.key = str;
    }

    public String getBucketName() {
        return this.bucketName;
    }

    public void setBucketName(String str) {
        this.bucketName = str;
    }

    public File getFile() {
        return this.file;
    }

    public void setFile(File file) {
        this.file = file;
    }

    public long getFileLength() {
        return this.file.length();
    }

    public String getContentMd5() {
        ObjectMetadata objectMetadata = this.objectMetadata;
        return objectMetadata == null ? "" : objectMetadata.getContentMD5();
    }

    public String getContentETag() {
        ObjectMetadata objectMetadata = this.objectMetadata;
        return objectMetadata == null ? "" : objectMetadata.getContentEtag();
    }

    public String getRedirectLocation() {
        return this.redirectLocation;
    }

    public void setRedirectLocation(String str) {
        this.redirectLocation = str;
    }

    public ObjectMetadata getObjectMetadata() {
        return this.objectMetadata;
    }

    public void setObjectMetadata(ObjectMetadata objectMetadata) {
        this.objectMetadata = objectMetadata;
    }
}
