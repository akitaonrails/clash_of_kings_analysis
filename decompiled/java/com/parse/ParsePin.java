package com.parse;

import java.util.List;

/* JADX INFO: loaded from: classes5.dex */
@ParseClassName("_Pin")
class ParsePin extends ParseObject {
    static final String KEY_NAME = "_name";
    private static final String KEY_OBJECTS = "_objects";

    @Override // com.parse.ParseObject
    boolean needsDefaultACL() {
        return false;
    }

    public String getName() {
        return getString(KEY_NAME);
    }

    public void setName(String str) {
        put(KEY_NAME, str);
    }

    public List<ParseObject> getObjects() {
        return getList(KEY_OBJECTS);
    }

    public void setObjects(List<ParseObject> list) {
        put(KEY_OBJECTS, list);
    }
}
