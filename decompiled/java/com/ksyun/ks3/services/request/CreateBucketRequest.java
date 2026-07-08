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
import java.util.ArrayList;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes5.dex */
public class CreateBucketRequest extends Ks3HttpRequest {
    private static final long serialVersionUID = 8146889469506538093L;
    private AccessControlList acl = new AccessControlList();
    private CannedAccessControlList cannedAcl;

    public CreateBucketRequest(String str) {
        setBucketname(str);
    }

    public CreateBucketRequest(String str, AccessControlList accessControlList) {
        setBucketname(str);
        setAcl(accessControlList);
    }

    public CreateBucketRequest(String str, CannedAccessControlList cannedAccessControlList) {
        setBucketname(str);
        setCannedAcl(cannedAccessControlList);
    }

    public CannedAccessControlList getCannedAcl() {
        return this.cannedAcl;
    }

    public void setCannedAcl(CannedAccessControlList cannedAccessControlList) {
        this.cannedAcl = cannedAccessControlList;
    }

    public AccessControlList getAcl() {
        return this.acl;
    }

    public void setAcl(AccessControlList accessControlList) {
        this.acl = accessControlList;
    }

    @Override // com.ksyun.ks3.services.request.Ks3HttpRequest
    protected void setupRequest() throws Ks3ClientException {
        setHttpMethod(HttpMethod.PUT);
        if (this.cannedAcl != null) {
            addHeader(HttpHeaders.CannedAcl.toString(), this.cannedAcl.toString());
        }
        if (this.acl != null) {
            ArrayList arrayList = new ArrayList();
            ArrayList arrayList2 = new ArrayList();
            ArrayList arrayList3 = new ArrayList();
            for (Grant grant : this.acl.getGrants()) {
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
    }
}
