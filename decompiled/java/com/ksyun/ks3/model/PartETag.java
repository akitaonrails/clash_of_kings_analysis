package com.ksyun.ks3.model;

import com.ksyun.ks3.util.StringUtils;

/* JADX INFO: loaded from: classes5.dex */
public class PartETag {
    private String eTag;
    private int partNumber;

    public int getPartNumber() {
        return this.partNumber;
    }

    public void setPartNumber(int i) {
        this.partNumber = i;
    }

    public String geteTag() {
        return this.eTag;
    }

    public void seteTag(String str) {
        this.eTag = str;
    }

    public PartETag() {
    }

    public PartETag(int i, String str) {
        this.partNumber = i;
        this.eTag = str;
    }

    public String toString() {
        return StringUtils.object2string(this);
    }

    public boolean equals(Object obj) {
        if (!(obj instanceof PartETag)) {
            return false;
        }
        PartETag partETag = (PartETag) obj;
        return this.partNumber == partETag.partNumber && this.eTag.equals(partETag.geteTag());
    }

    public int hashCode() {
        return this.eTag.hashCode() + this.partNumber;
    }
}
