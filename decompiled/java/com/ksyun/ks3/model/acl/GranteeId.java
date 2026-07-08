package com.ksyun.ks3.model.acl;

/* JADX INFO: loaded from: classes5.dex */
public class GranteeId implements Grantee {
    private String displayName;
    private String id;

    @Override // com.ksyun.ks3.model.acl.Grantee
    public String getTypeIdentifier() {
        return "id";
    }

    @Override // com.ksyun.ks3.model.acl.Grantee
    public void setIdentifier(String str) {
        this.id = str;
    }

    @Override // com.ksyun.ks3.model.acl.Grantee
    public String getIdentifier() {
        return this.id;
    }

    public String getDisplayName() {
        return this.displayName;
    }

    public void setDisplayName(String str) {
        this.displayName = str;
    }

    public String toString() {
        return "GranteeId[id=" + this.id + ";displayName=" + this.displayName + "]";
    }
}
