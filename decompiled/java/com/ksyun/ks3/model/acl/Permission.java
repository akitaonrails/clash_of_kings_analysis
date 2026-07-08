package com.ksyun.ks3.model.acl;

/* JADX INFO: loaded from: classes5.dex */
public enum Permission {
    FullControl("FULL_CONTROL", "x-kss-grant-full-control"),
    Read("READ", "x-kss-grant-read"),
    Write("WRITE", "x-kss-grant-write");

    private String headerName;
    private String permissionString;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static Permission[] valuesCustom() {
        Permission[] permissionArrValuesCustom = values();
        int length = permissionArrValuesCustom.length;
        Permission[] permissionArr = new Permission[length];
        System.arraycopy(permissionArrValuesCustom, 0, permissionArr, 0, length);
        return permissionArr;
    }

    Permission(String str, String str2) {
        this.permissionString = str;
        this.headerName = str2;
    }

    public String getHeaderName() {
        return this.headerName;
    }

    @Override // java.lang.Enum
    public String toString() {
        return this.permissionString;
    }

    public static Permission getInstance(String str) {
        Permission permission = FullControl;
        if (str.equals(permission.toString())) {
            return permission;
        }
        Permission permission2 = Read;
        if (str.equals(permission2.toString())) {
            return permission2;
        }
        Permission permission3 = Write;
        if (str.equals(permission3.toString())) {
            return permission3;
        }
        return null;
    }
}
