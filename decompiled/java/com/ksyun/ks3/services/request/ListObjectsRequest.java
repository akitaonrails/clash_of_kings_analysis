package com.ksyun.ks3.services.request;

import com.ksyun.ks3.auth.ValidateUtil;
import com.ksyun.ks3.exception.Ks3ClientException;
import com.ksyun.ks3.model.HttpHeaders;
import com.ksyun.ks3.model.HttpMethod;
import com.ksyun.ks3.util.StringUtils;
import org.apache.http.protocol.HTTP;

/* JADX INFO: loaded from: classes5.dex */
public class ListObjectsRequest extends Ks3HttpRequest {
    private static final long serialVersionUID = 7624709560043939375L;
    private String delimiter;
    private String encodingType;
    private String marker;
    private Integer maxKeys;
    private String prefix;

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

    public String getDelimiter() {
        return this.delimiter;
    }

    public void setDelimiter(String str) {
        this.delimiter = str;
    }

    public Integer getMaxKeys() {
        return this.maxKeys;
    }

    public void setMaxKeys(Integer num) {
        this.maxKeys = num;
    }

    public ListObjectsRequest(String str) {
        this(str, null, null, null, null);
    }

    public ListObjectsRequest(String str, String str2) {
        this(str, str2, null, null, null);
    }

    public ListObjectsRequest(String str, String str2, String str3, String str4, Integer num) {
        setBucketname(str);
        this.prefix = str2;
        this.marker = str3;
        this.delimiter = str4;
        this.maxKeys = num;
    }

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    protected void setupRequest() throws Ks3ClientException {
        setHttpMethod(HttpMethod.GET);
        addParams("prefix", this.prefix);
        addParams("marker", this.marker);
        addParams("delimiter", this.delimiter);
        Integer num = this.maxKeys;
        if (num != null) {
            addParams("max-keys", num.toString());
        }
        if (!StringUtils.isBlank(this.encodingType)) {
            addParams("encoding-type", this.encodingType);
        }
        addHeader(HttpHeaders.ContentType, HTTP.PLAIN_TEXT_TYPE);
    }

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    protected void validateParams() throws Ks3ClientException {
        if (ValidateUtil.validateBucketName(getBucketname()) == null) {
            throw new Ks3ClientException("bucket name is not correct");
        }
        Integer num = this.maxKeys;
        if (num != null) {
            if (num.intValue() > 1000 || this.maxKeys.intValue() < 1) {
                throw new Ks3ClientException("maxKeys should between 1 and 1000");
            }
        }
    }

    public String getEncodingType() {
        return this.encodingType;
    }

    public void setEncodingType(String str) {
        this.encodingType = str;
    }
}
