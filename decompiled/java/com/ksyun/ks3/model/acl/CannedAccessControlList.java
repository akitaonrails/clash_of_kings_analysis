package com.ksyun.ks3.model.acl;

/* JADX INFO: loaded from: classes5.dex */
public enum CannedAccessControlList {
    Private("private"),
    PublicRead("public-read"),
    PublicReadWrite("public-read-write");

    private final String cannedAclHeader;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static CannedAccessControlList[] valuesCustom() {
        CannedAccessControlList[] cannedAccessControlListArrValuesCustom = values();
        int length = cannedAccessControlListArrValuesCustom.length;
        CannedAccessControlList[] cannedAccessControlListArr = new CannedAccessControlList[length];
        System.arraycopy(cannedAccessControlListArrValuesCustom, 0, cannedAccessControlListArr, 0, length);
        return cannedAccessControlListArr;
    }

    CannedAccessControlList(String str) {
        this.cannedAclHeader = str;
    }

    @Override // java.lang.Enum
    public String toString() {
        return this.cannedAclHeader;
    }
}
