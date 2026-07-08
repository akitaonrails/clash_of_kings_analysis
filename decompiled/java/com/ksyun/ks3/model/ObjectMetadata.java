package com.ksyun.ks3.model;

import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public class ObjectMetadata {
    public static final String userMetaPrefix = "x-kss-meta-";
    private Map<String, String> userMetadata = new HashMap();
    private Map<Meta, String> metadata = new HashMap();

    public Object getContentType() {
        return null;
    }

    public void setContentLength(long j) {
    }

    public enum Meta {
        ContentType(HttpHeaders.ContentType),
        CacheControl(HttpHeaders.CacheControl),
        ContentLength(HttpHeaders.ContentLength),
        ContentDisposition(HttpHeaders.ContentDisposition),
        ContentEncoding(HttpHeaders.ContentEncoding),
        Expires(HttpHeaders.Expires),
        LastModified(HttpHeaders.LastModified),
        Etag(HttpHeaders.ETag),
        ContentMD5(HttpHeaders.ContentMD5);

        private HttpHeaders header;

        /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
        public static Meta[] valuesCustom() {
            Meta[] metaArrValuesCustom = values();
            int length = metaArrValuesCustom.length;
            Meta[] metaArr = new Meta[length];
            System.arraycopy(metaArrValuesCustom, 0, metaArr, 0, length);
            return metaArr;
        }

        public HttpHeaders getHeader() {
            return this.header;
        }

        Meta(HttpHeaders httpHeaders) {
            this.header = httpHeaders;
        }

        @Override // java.lang.Enum
        public String toString() {
            return this.header.toString();
        }
    }

    public String toString() {
        return "ObjectMetadata[metadata=" + this.metadata + ";userMetadata=" + this.userMetadata + "]";
    }

    public Map<Meta, String> getMetadata() {
        return this.metadata;
    }

    public void setContentType(String str) {
        this.metadata.put(Meta.ContentType, str);
    }

    public void setCacheControl(String str) {
        this.metadata.put(Meta.CacheControl, str);
    }

    public void setContentDisposition(String str) {
        this.metadata.put(Meta.ContentDisposition, str);
    }

    public void setContentEncoding(String str) {
        this.metadata.put(Meta.ContentEncoding, str);
    }

    public void setExpires(String str) {
        this.metadata.put(Meta.Expires, str);
    }

    public void setContentLength(String str) {
        this.metadata.put(Meta.ContentLength, str);
    }

    public long getContentLength() {
        Long lValueOf = Long.valueOf(this.metadata.get(Meta.ContentLength));
        if (lValueOf == null) {
            return 0L;
        }
        return lValueOf.longValue();
    }

    public String getContentMD5() {
        return this.metadata.get(Meta.ContentMD5);
    }

    public String getContentEtag() {
        return this.metadata.get(Meta.Etag);
    }

    public void addOrEditUserMeta(String str, String str2) {
        if (!str.startsWith(userMetaPrefix)) {
            throw new IllegalArgumentException("key should be start with:x-kss-meta-");
        }
        this.userMetadata.put(str, str2);
    }

    public void addOrEditMeta(Meta meta, String str) {
        this.metadata.put(meta, str);
    }

    public Map<String, String> getUserMetadata() {
        return this.userMetadata;
    }
}
