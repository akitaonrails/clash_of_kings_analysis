package com.ksyun.ks3.services.request;

import android.util.Log;
import android.util.Xml;
import com.ksyun.ks3.auth.ValidateUtil;
import com.ksyun.ks3.exception.Ks3ClientException;
import com.ksyun.ks3.model.HttpHeaders;
import com.ksyun.ks3.model.HttpMethod;
import com.ksyun.ks3.model.Part;
import com.ksyun.ks3.model.PartETag;
import com.ksyun.ks3.model.result.ListPartsResult;
import com.ksyun.ks3.util.Constants;
import com.ksyun.ks3.util.StringUtils;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import org.xmlpull.v1.XmlSerializer;

/* JADX INFO: loaded from: classes5.dex */
public class CompleteMultipartUploadRequest extends Ks3HttpRequest {
    private static final long serialVersionUID = -7600788989122388243L;
    private String callBackBody;
    private Map<String, String> callBackHeaders;
    private String callBackUrl;
    private List<PartETag> partETags;
    private String uploadId;

    public CompleteMultipartUploadRequest(String str, String str2, String str3, List<PartETag> list) {
        this.partETags = new ArrayList();
        setBucketname(str);
        setObjectkey(str2);
        this.uploadId = str3;
        if (list != null) {
            this.partETags = list;
        }
    }

    public CompleteMultipartUploadRequest(ListPartsResult listPartsResult) {
        this.partETags = new ArrayList();
        if (listPartsResult != null) {
            setBucketname(listPartsResult.getBucketname());
            setObjectkey(listPartsResult.getKey());
            this.uploadId = listPartsResult.getUploadId();
            for (Part part : listPartsResult.getParts()) {
                PartETag partETag = new PartETag();
                partETag.seteTag(part.getETag());
                partETag.setPartNumber(part.getPartNumber());
                this.partETags.add(partETag);
            }
        }
    }

    public CompleteMultipartUploadRequest(String str, String str2) {
        this.partETags = new ArrayList();
        super.setBucketname(str);
        super.setObjectkey(str2);
    }

    public void setCallBack(String str, String str2, Map<String, String> map) {
        this.callBackUrl = str;
        this.callBackBody = str2;
        this.callBackHeaders = map;
    }

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    protected void setupRequest() throws Ks3ClientException {
        try {
            XmlSerializer xmlSerializerNewSerializer = Xml.newSerializer();
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            xmlSerializerNewSerializer.setOutput(byteArrayOutputStream, "UTF-8");
            xmlSerializerNewSerializer.startDocument("UTF-8", true);
            xmlSerializerNewSerializer.startTag(null, "CompleteMultipartUpload");
            for (PartETag partETag : this.partETags) {
                xmlSerializerNewSerializer.startTag(null, "Part").startTag(null, "PartNumber").text(String.valueOf(partETag.getPartNumber())).endTag(null, "PartNumber").startTag(null, "ETag").text(partETag.geteTag()).endTag(null, "ETag").endTag(null, "Part");
            }
            xmlSerializerNewSerializer.endTag(null, "CompleteMultipartUpload");
            xmlSerializerNewSerializer.endDocument();
            byte[] byteArray = byteArrayOutputStream.toByteArray();
            setRequestBody(new ByteArrayInputStream(byteArray));
            addHeader(HttpHeaders.ContentLength, String.valueOf(byteArray.length));
            setHttpMethod(HttpMethod.POST);
            addParams("uploadId", this.uploadId);
            if (!StringUtils.isBlank(this.callBackUrl) && !StringUtils.isBlank(this.callBackBody)) {
                addHeader(HttpHeaders.XKssCallBackUrl, this.callBackUrl);
                addHeader(HttpHeaders.XKssCallBackBody, this.callBackBody);
                Map<String, String> map = this.callBackHeaders;
                if (map != null && map.size() > 0) {
                    for (Map.Entry<String, String> entry : this.callBackHeaders.entrySet()) {
                        String key = entry.getKey();
                        String value = entry.getValue();
                        if (StringUtils.isBlank(key) || !key.startsWith(Constants.CALL_BACK_CUSTOM_PREFIX) || StringUtils.isBlank(value)) {
                            Log.e(Constants.LOG_TAG, "the header:" + key + "-" + value + " is not correct ,this head will be ignored");
                        } else {
                            addHeader(key, value);
                        }
                    }
                    return;
                }
                Log.d(Constants.LOG_TAG, "the callbackheaders is null");
                return;
            }
            Log.d(Constants.LOG_TAG, "the callbacurl or callbackbody is null , ignore set the callback");
        } catch (IOException e) {
            throw new Ks3ClientException(e);
        } catch (IllegalStateException e2) {
            throw new Ks3ClientException(e2);
        }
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
        if (this.partETags == null) {
            throw new Ks3ClientException("partETags can not be null");
        }
    }

    public String getUploadId() {
        return this.uploadId;
    }

    public void setUploadId(String str) {
        this.uploadId = str;
    }

    public List<PartETag> getPartETags() {
        return this.partETags;
    }

    public void setPartETags(List<PartETag> list) {
        this.partETags = list;
    }

    public String getCallBackUrl() {
        return this.callBackUrl;
    }

    public void setCallBackUrl(String str) {
        this.callBackUrl = str;
    }

    public String getCallBackBody() {
        return this.callBackBody;
    }

    public void setCallBackBody(String str) {
        this.callBackBody = str;
    }
}
