package com.ksyun.ks3.services.request;

import com.ksyun.ks3.auth.ValidateUtil;
import com.ksyun.ks3.exception.Ks3ClientException;
import com.ksyun.ks3.model.HttpMethod;
import com.ksyun.ks3.util.StringUtils;

/* JADX INFO: loaded from: classes5.dex */
public class ListPartsRequest extends Ks3HttpRequest {
    private static final long serialVersionUID = -4078058209726379593L;
    private String encodingType;
    private Integer maxParts;
    private Integer partNumberMarker;
    private String uploadId;

    public ListPartsRequest(String str, String str2, String str3) {
        this.maxParts = 1000;
        this.partNumberMarker = -1;
        super.setBucketname(str);
        super.setObjectkey(str2);
        setUploadId(str3);
    }

    public ListPartsRequest(String str, String str2, String str3, int i) {
        this(str, str2, str3);
        setMaxParts(Integer.valueOf(i));
    }

    public ListPartsRequest(String str, String str2, String str3, int i, int i2) {
        this(str, str2, str3, i);
        setPartNumberMarker(Integer.valueOf(i2));
    }

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    protected void setupRequest() throws Ks3ClientException {
        setHttpMethod(HttpMethod.GET);
        addParams("max-parts", String.valueOf(this.maxParts));
        addParams("uploadId", this.uploadId);
        Integer num = this.partNumberMarker;
        if (num != null && num.intValue() >= 0) {
            addParams("part-number-marker", String.valueOf(this.partNumberMarker));
        }
        if (StringUtils.isBlank(this.encodingType)) {
            return;
        }
        addParams("encoding-type", this.encodingType);
    }

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    protected void validateParams() throws Ks3ClientException {
        if (ValidateUtil.validateBucketName(getBucketname()) == null) {
            throw new Ks3ClientException("bucket name is not correct");
        }
        if (StringUtils.isBlank(getObjectkey())) {
            throw new Ks3ClientException("object key can not be null");
        }
        if (StringUtils.isBlank(this.uploadId)) {
            throw new Ks3ClientException("uploadId can not be null");
        }
        Integer num = this.maxParts;
        if (num != null) {
            if (num.intValue() > 1000 || this.maxParts.intValue() < 1) {
                throw new Ks3ClientException("maxParts should between 1 and 1000");
            }
        }
    }

    public String getUploadId() {
        return this.uploadId;
    }

    public void setUploadId(String str) {
        this.uploadId = str;
    }

    public Integer getMaxParts() {
        return this.maxParts;
    }

    public void setMaxParts(Integer num) {
        this.maxParts = num;
    }

    public Integer getPartNumberMarker() {
        return this.partNumberMarker;
    }

    public void setPartNumberMarker(Integer num) {
        this.partNumberMarker = num;
    }

    public String getEncodingType() {
        return this.encodingType;
    }

    public void setEncodingType(String str) {
        this.encodingType = str;
    }
}
