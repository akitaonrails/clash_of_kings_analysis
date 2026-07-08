package com.ksyun.ks3.model;

import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes5.dex */
public class ObjectListing {
    private String bucketName;
    private String delimiter;
    private boolean isTruncated;
    private String marker;
    private int maxKeys;
    private String nextMarker;
    private String prefix;
    private List<Ks3ObjectSummary> objectSummaries = new ArrayList();
    private List<String> commonPrefixes = new ArrayList();

    public String toString() {
        return "ObjectListing[bucket=" + this.bucketName + ";nextMarker=" + this.nextMarker + ";isTruncated=" + this.isTruncated + ";prefix=" + this.prefix + ";marker=" + this.marker + ";maxKeys=" + this.maxKeys + ";delimiter=" + this.delimiter + ";commonPrefixs=" + this.commonPrefixes + ";objectSummaries=" + this.objectSummaries + "]";
    }

    public List<Ks3ObjectSummary> getObjectSummaries() {
        return this.objectSummaries;
    }

    public void setObjectSummaries(List<Ks3ObjectSummary> list) {
        this.objectSummaries = list;
    }

    public List<String> getCommonPrefixes() {
        return this.commonPrefixes;
    }

    public void setCommonPrefixes(List<String> list) {
        this.commonPrefixes = list;
    }

    public String getNextMarker() {
        return this.nextMarker;
    }

    public void setNextMarker(String str) {
        this.nextMarker = str;
    }

    public String getBucketName() {
        return this.bucketName;
    }

    public void setBucketName(String str) {
        this.bucketName = str;
    }

    public String getPrefix() {
        return this.prefix;
    }

    public void setPrefix(String str) {
        this.prefix = str;
    }

    public String getMarker() {
        return this.marker;
    }

    public void setMarker(String str) {
        this.marker = str;
    }

    public int getMaxKeys() {
        return this.maxKeys;
    }

    public void setMaxKeys(int i) {
        this.maxKeys = i;
    }

    public String getDelimiter() {
        return this.delimiter;
    }

    public void setDelimiter(String str) {
        this.delimiter = str;
    }

    public boolean isTruncated() {
        return this.isTruncated;
    }

    public void setTruncated(boolean z) {
        this.isTruncated = z;
    }
}
