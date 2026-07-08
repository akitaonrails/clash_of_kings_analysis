package com.ksyun.ks3.model;

import java.util.Date;

/* JADX INFO: loaded from: classes5.dex */
public class Part {
    private String ETag;
    private Date lastModified;
    private int partNumber;
    private long size;

    public String toString() {
        return "Part[partNumber=" + this.partNumber + ";lastModified=" + this.lastModified + ";ETag=" + this.ETag + ";size=" + this.size + "]";
    }

    public int getPartNumber() {
        return this.partNumber;
    }

    public void setPartNumber(int i) {
        this.partNumber = i;
    }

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

    public long getSize() {
        return this.size;
    }

    public void setSize(long j) {
        this.size = j;
    }
}
