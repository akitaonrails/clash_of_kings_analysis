package com.amazonaws.services.kms.model;

import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public enum XksProxyConnectivityType {
    PUBLIC_ENDPOINT("PUBLIC_ENDPOINT"),
    VPC_ENDPOINT_SERVICE("VPC_ENDPOINT_SERVICE");

    private static final Map<String, XksProxyConnectivityType> enumMap;
    private String value;

    static {
        XksProxyConnectivityType xksProxyConnectivityType = PUBLIC_ENDPOINT;
        XksProxyConnectivityType xksProxyConnectivityType2 = VPC_ENDPOINT_SERVICE;
        HashMap map = new HashMap();
        enumMap = map;
        map.put("PUBLIC_ENDPOINT", xksProxyConnectivityType);
        map.put("VPC_ENDPOINT_SERVICE", xksProxyConnectivityType2);
    }

    XksProxyConnectivityType(String str) {
        this.value = str;
    }

    @Override // java.lang.Enum
    public String toString() {
        return this.value;
    }

    public static XksProxyConnectivityType fromValue(String str) {
        if (str == null || str.isEmpty()) {
            throw new IllegalArgumentException("Value cannot be null or empty!");
        }
        Map<String, XksProxyConnectivityType> map = enumMap;
        if (map.containsKey(str)) {
            return map.get(str);
        }
        throw new IllegalArgumentException("Cannot create enum from " + str + " value!");
    }
}
