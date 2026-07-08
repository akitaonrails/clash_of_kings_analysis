package com.parse;

import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
class KnownParseObjectDecoder extends ParseDecoder {
    private Map<String, ParseObject> fetchedObjects;

    public KnownParseObjectDecoder(Map<String, ParseObject> map) {
        this.fetchedObjects = map;
    }

    @Override // com.parse.ParseDecoder
    protected ParseObject decodePointer(String str, String str2) {
        Map<String, ParseObject> map = this.fetchedObjects;
        if (map != null && map.containsKey(str2)) {
            return this.fetchedObjects.get(str2);
        }
        return super.decodePointer(str, str2);
    }
}
