package com.ksyun.ks3.model.acl;

import com.facebook.share.internal.ShareConstants;

/* JADX INFO: loaded from: classes5.dex */
public enum GranteeUri implements Grantee {
    AllUsers("http://acs.ksyun.com/groups/global/AllUsers"),
    AuthenticatedUsers("http://acs.amazonaws.com/groups/global/AuthenticatedUsers"),
    LogDelivery("http://acs.amazonaws.com/groups/s3/LogDelivery");

    private String uri;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static GranteeUri[] valuesCustom() {
        GranteeUri[] granteeUriArrValuesCustom = values();
        int length = granteeUriArrValuesCustom.length;
        GranteeUri[] granteeUriArr = new GranteeUri[length];
        System.arraycopy(granteeUriArrValuesCustom, 0, granteeUriArr, 0, length);
        return granteeUriArr;
    }

    GranteeUri(String str) {
        this.uri = str;
    }

    @Override // com.ksyun.ks3.model.acl.Grantee
    public String getTypeIdentifier() {
        return ShareConstants.MEDIA_URI;
    }

    @Override // com.ksyun.ks3.model.acl.Grantee
    public void setIdentifier(String str) {
        this.uri = str;
    }

    @Override // com.ksyun.ks3.model.acl.Grantee
    public String getIdentifier() {
        return this.uri;
    }

    public String getUri() {
        return this.uri;
    }

    public void setUri(String str) {
        this.uri = str;
    }

    public static GranteeUri parse(String str) {
        for (GranteeUri granteeUri : valuesCustom()) {
            if (granteeUri.uri.equals(str)) {
                return granteeUri;
            }
        }
        return null;
    }

    @Override // java.lang.Enum
    public String toString() {
        return "GranteeUri[uri=" + this.uri + "]";
    }
}
