package com.ksyun.ks3.model.result;

import com.ksyun.ks3.model.Owner;
import com.ksyun.ks3.model.Part;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes5.dex */
public class ListPartsResult {
    private String bucketname;
    private String encodingType;
    private boolean isTruncated;
    private String key;
    private String maxParts;
    private String nextPartNumberMarker;
    private String partNumberMarker;
    private String uploadId;
    private Owner initiator = new Owner();
    private Owner owner = new Owner();
    private List<Part> parts = new ArrayList();

    public String toString() {
        return "ListPartsResult[bucket=" + this.bucketname + ";key=" + this.key + ";uploadId=" + this.uploadId + ";partNumberMarker=" + this.partNumberMarker + ";nextPartNumberMarker=" + this.nextPartNumberMarker + ";maxParts=" + this.maxParts + ";isTruncated=" + this.isTruncated + ";initiator=" + this.initiator + ";owner=" + this.owner + "]";
    }

    public String getBucketname() {
        return this.bucketname;
    }

    public void setBucketname(String str) {
        this.bucketname = str;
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

    public String getPartNumberMarker() {
        return this.partNumberMarker;
    }

    public void setPartNumberMarker(String str) {
        this.partNumberMarker = str;
    }

    public String getNextPartNumberMarker() {
        return this.nextPartNumberMarker;
    }

    public void setNextPartNumberMarker(String str) {
        this.nextPartNumberMarker = str;
    }

    public String getMaxParts() {
        return this.maxParts;
    }

    public void setMaxParts(String str) {
        this.maxParts = str;
    }

    public boolean isTruncated() {
        return this.isTruncated;
    }

    public void setTruncated(boolean z) {
        this.isTruncated = z;
    }

    public Owner getInitiator() {
        return this.initiator;
    }

    public void setInitiator(Owner owner) {
        this.initiator = owner;
    }

    public Owner getOwner() {
        return this.owner;
    }

    public void setOwner(Owner owner) {
        this.owner = owner;
    }

    public List<Part> getParts() {
        return this.parts;
    }

    public void setParts(List<Part> list) {
        this.parts = list;
    }

    public String getEncodingType() {
        return this.encodingType;
    }

    public void setEncodingType(String str) {
        this.encodingType = str;
    }
}
