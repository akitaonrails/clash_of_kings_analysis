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
import java.util.ArrayList;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes5.dex */
public class PutObjectACLRequest extends Ks3HttpRequest {
    private static final long serialVersionUID = -3435643015981671237L;
    private AccessControlList accessControlList;
    private CannedAccessControlList cannedAcl;

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    protected void setupRequest() throws Ks3ClientException {
        setHttpMethod(HttpMethod.PUT);
        addParams("acl", "");
        if (getCannedAcl() != null) {
            addHeader(HttpHeaders.CannedAcl, getCannedAcl().toString());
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
        if (ValidateUtil.validateBucketName(getBucketname()) == null) {
            throw new Ks3ClientException("bucket name is not correct");
        }
        if (StringUtils.isBlank(getObjectkey())) {
            throw new Ks3ClientException("object can not be null");
        }
        AccessControlList accessControlList = this.accessControlList;
        if (accessControlList == null && this.cannedAcl == null) {
            throw new Ks3ClientException("acl and cannedAcl can not both null");
        }
        if (accessControlList == null || getAccessControlList().getGrants() == null) {
            return;
        }
        for (Grant grant : this.accessControlList.getGrants()) {
            if (grant.getPermission() == null) {
                throw new Ks3ClientException("grant :" + grant.getGrantee() + ",permission can not be null");
            }
        }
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

    public PutObjectACLRequest(String str, String str2) {
        setBucketname(str);
        setObjectkey(str2);
    }

    public PutObjectACLRequest(String str, String str2, AccessControlList accessControlList) {
        setBucketname(str);
        setObjectkey(str2);
        setAccessControlList(accessControlList);
    }

    public PutObjectACLRequest(String str, String str2, CannedAccessControlList cannedAccessControlList) {
        setBucketname(str);
        setObjectkey(str2);
        setCannedAcl(cannedAccessControlList);
    }

    public PutObjectACLRequest(String str, String str2, AccessControlList accessControlList, CannedAccessControlList cannedAccessControlList) {
        setBucketname(str);
        setObjectkey(str2);
        setAccessControlList(accessControlList);
        setCannedAcl(cannedAccessControlList);
    }
}
