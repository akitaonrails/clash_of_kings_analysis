package com.parse;

/* JADX INFO: loaded from: classes5.dex */
enum PushType {
    NONE("none"),
    PPNS("ppns"),
    GCM("gcm");

    private final String pushType;

    PushType(String str) {
        this.pushType = str;
    }

    static PushType fromString(String str) {
        if ("none".equals(str)) {
            return NONE;
        }
        if ("ppns".equals(str)) {
            return PPNS;
        }
        if ("gcm".equals(str)) {
            return GCM;
        }
        return null;
    }

    @Override // java.lang.Enum
    public String toString() {
        return this.pushType;
    }
}
