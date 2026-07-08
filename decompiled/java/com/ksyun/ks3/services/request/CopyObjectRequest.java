package com.ksyun.ks3.services.request;

import android.text.TextUtils;
import com.ksyun.ks3.auth.ValidateUtil;
import com.ksyun.ks3.exception.Ks3ClientException;
import com.ksyun.ks3.model.HttpHeaders;
import com.ksyun.ks3.model.HttpMethod;
import com.ksyun.ks3.model.acl.AccessControlList;
import com.ksyun.ks3.model.acl.CannedAccessControlList;
import com.ksyun.ks3.model.acl.Grant;
import com.ksyun.ks3.model.acl.Permission;
import com.ksyun.ks3.util.StringUtils;
import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.util.ArrayList;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes5.dex */
public class CopyObjectRequest extends Ks3HttpRequest {
    private static final long serialVersionUID = -2905675368285940188L;
    private AccessControlList accessControlList;
    private CannedAccessControlList cannedAcl;
    private String sourceBucket;
    private String sourceKey;

    public CopyObjectRequest(String str, String str2, String str3, String str4) {
        super.setBucketname(str);
        super.setObjectkey(str2);
        setSourceBucket(str3);
        setSourceKey(str4);
    }

    public CopyObjectRequest(String str, String str2, String str3, String str4, CannedAccessControlList cannedAccessControlList) {
        this(str, str2, str3, str4);
        setCannedAcl(cannedAccessControlList);
    }

    public CopyObjectRequest(String str, String str2, String str3, String str4, AccessControlList accessControlList) {
        this(str, str2, str3, str4);
        setAccessControlList(accessControlList);
    }

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    protected void setupRequest() throws Ks3ClientException {
        setHttpMethod(HttpMethod.PUT);
        try {
            addHeader(HttpHeaders.XKssCopySource, "/" + getSourceBucket() + "/" + URLEncoder.encode(getSourceKey(), "UTF-8"));
        } catch (UnsupportedEncodingException e) {
            e.printStackTrace();
        }
        if (this.cannedAcl != null) {
            addHeader(HttpHeaders.CannedAcl.toString(), this.cannedAcl.toString());
        }
        if (this.accessControlList != null) {
            ArrayList arrayList = new ArrayList();
            ArrayList arrayList2 = new ArrayList();
            ArrayList arrayList3 = new ArrayList();
            for (Grant grant : this.accessControlList.getGrants()) {
                if (grant.getPermission().equals(Permission.FullControl)) {
                    arrayList.add("id=\"" + grant.getGrantee().getIdentifier() + JSONUtils.DOUBLE_QUOTE);
                } else if (grant.getPermission().equals(Permission.Read)) {
                    arrayList2.add("id=\"" + grant.getGrantee().getIdentifier() + JSONUtils.DOUBLE_QUOTE);
                } else if (grant.getPermission().equals(Permission.Write)) {
                    arrayList3.add("id=\"" + grant.getGrantee().getIdentifier() + JSONUtils.DOUBLE_QUOTE);
                }
            }
            if (arrayList.size() > 0) {
                addHeader(HttpHeaders.GrantFullControl, TextUtils.join(",", arrayList));
            }
            if (arrayList2.size() > 0) {
                addHeader(HttpHeaders.GrantRead, TextUtils.join(",", arrayList2));
            }
            if (arrayList3.size() > 0) {
                addHeader(HttpHeaders.GrantWrite, TextUtils.join(",", arrayList3));
            }
        }
    }

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    protected void validateParams() throws Ks3ClientException {
        if (ValidateUtil.validateBucketName(this.sourceBucket) == null) {
            throw new Ks3ClientException("source-bucket name is not correct");
        }
        if (StringUtils.isBlank(this.sourceKey)) {
            throw new Ks3ClientException("sourceKey can not be null");
        }
        if (ValidateUtil.validateBucketName(getBucketname()) == null) {
            throw new Ks3ClientException("destination-bucket name is not correct");
        }
        if (StringUtils.isBlank(getObjectkey())) {
            throw new Ks3ClientException("destinationObject can not be null");
        }
    }

    public String getSourceBucket() {
        return this.sourceBucket;
    }

    public void setSourceBucket(String str) {
        this.sourceBucket = str;
    }

    public String getSourceKey() {
        return this.sourceKey;
    }

    public void setSourceKey(String str) {
        this.sourceKey = str;
    }

    public CannedAccessControlList getCannedAcl() {
        return this.cannedAcl;
    }

    public void setCannedAcl(CannedAccessControlList cannedAccessControlList) {
        this.cannedAcl = cannedAccessControlList;
    }

    public AccessControlList getAccessControlList() {
        return this.accessControlList;
    }

    public void setAccessControlList(AccessControlList accessControlList) {
        this.accessControlList = accessControlList;
    }
}
