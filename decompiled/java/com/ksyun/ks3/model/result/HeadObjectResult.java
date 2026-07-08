package com.ksyun.ks3.model.result;

import com.ksyun.ks3.model.ObjectMetadata;
import java.util.Date;

/* JADX INFO: loaded from: classes5.dex */
public class HeadObjectResult {
    private String ETag;
    private Date lastmodified;
    private ObjectMetadata objectMetadata = new ObjectMetadata();

    public ObjectMetadata getObjectMetadata() {
        return this.objectMetadata;
    }

    public void setObjectMetadata(ObjectMetadata objectMetadata) {
        this.objectMetadata = objectMetadata;
    }

    public String getETag() {
        return this.ETag;
    }

    public void setETag(String str) {
        this.ETag = str;
    }

    public Date getLastmodified() {
        return this.lastmodified;
    }

    public void setLastmodified(Date date) {
        this.lastmodified = date;
    }

    public String toString() {
        return "HeadObjectResult[ETag=" + this.ETag + ";lastmodified=" + this.lastmodified + ";objectMetadata=" + this.objectMetadata + "]";
    }
}
