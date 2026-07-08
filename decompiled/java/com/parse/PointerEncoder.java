package com.parse;

import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class PointerEncoder extends PointerOrLocalIdEncoder {
    private static final PointerEncoder INSTANCE = new PointerEncoder();

    PointerEncoder() {
    }

    public static PointerEncoder get() {
        return INSTANCE;
    }

    @Override // com.parse.PointerOrLocalIdEncoder, com.parse.ParseEncoder
    public JSONObject encodeRelatedObject(ParseObject parseObject) {
        if (parseObject.getObjectId() == null) {
            throw new IllegalStateException("unable to encode an association with an unsaved ParseObject");
        }
        return super.encodeRelatedObject(parseObject);
    }
}
