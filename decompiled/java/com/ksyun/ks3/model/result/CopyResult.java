package com.ksyun.ks3.model.result;

import com.ksyun.ks3.util.StringUtils;
import java.util.Date;

/* JADX INFO: loaded from: classes5.dex */
public class CopyResult {
    private String ETag;
    private Date lastModified;

    public Date getLastModified() {
        return this.lastModified;
    }

    public void setLastModified(Date date) {
        this.lastModified = date;
    }

    public String getETag() {
        return this.ETag;
    }

    public void setETag(String str) {
        this.ETag = str;
    }

    public String toString() {
        return StringUtils.object2string(this);
    }
}
