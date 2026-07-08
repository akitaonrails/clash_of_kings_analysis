package com.parse;

import com.parse.ParseObject;
import java.util.Date;
import java.util.Iterator;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class ParseObjectCurrentCoder extends ParseObjectCoder {
    private static final ParseObjectCurrentCoder INSTANCE = new ParseObjectCurrentCoder();
    private static final String KEY_CLASS_NAME = "classname";
    private static final String KEY_CREATED_AT = "createdAt";
    private static final String KEY_DATA = "data";
    private static final String KEY_OBJECT_ID = "objectId";
    private static final String KEY_OLD_CREATED_AT = "created_at";
    private static final String KEY_OLD_OBJECT_ID = "id";
    private static final String KEY_OLD_POINTERS = "pointers";
    private static final String KEY_OLD_UPDATED_AT = "updated_at";
    private static final String KEY_UPDATED_AT = "updatedAt";

    public static ParseObjectCurrentCoder get() {
        return INSTANCE;
    }

    ParseObjectCurrentCoder() {
    }

    @Override // com.parse.ParseObjectCoder
    public <T extends ParseObject.State> JSONObject encode(T t, ParseOperationSet parseOperationSet, ParseEncoder parseEncoder) {
        if (parseOperationSet != null) {
            throw new IllegalArgumentException("Parameter ParseOperationSet is not null");
        }
        JSONObject jSONObject = new JSONObject();
        JSONObject jSONObject2 = new JSONObject();
        try {
            for (String str : t.keySet()) {
                jSONObject2.put(str, parseEncoder.encode(t.get(str)));
            }
            if (t.createdAt() > 0) {
                jSONObject2.put(KEY_CREATED_AT, ParseDateFormat.getInstance().format(new Date(t.createdAt())));
            }
            if (t.updatedAt() > 0) {
                jSONObject2.put(KEY_UPDATED_AT, ParseDateFormat.getInstance().format(new Date(t.updatedAt())));
            }
            if (t.objectId() != null) {
                jSONObject2.put(KEY_OBJECT_ID, t.objectId());
            }
            jSONObject.put("data", jSONObject2);
            jSONObject.put("classname", t.className());
            return jSONObject;
        } catch (JSONException unused) {
            throw new RuntimeException("could not serialize object to JSON");
        }
    }

    @Override // com.parse.ParseObjectCoder
    public <T extends ParseObject.State.Init<?>> T decode(T t, JSONObject jSONObject, ParseDecoder parseDecoder) {
        String string;
        String string2;
        try {
            if (jSONObject.has("id")) {
                t.objectId(jSONObject.getString("id"));
            }
            if (jSONObject.has(KEY_OLD_CREATED_AT) && (string2 = jSONObject.getString(KEY_OLD_CREATED_AT)) != null) {
                t.createdAt(ParseImpreciseDateFormat.getInstance().parse(string2));
            }
            if (jSONObject.has(KEY_OLD_UPDATED_AT) && (string = jSONObject.getString(KEY_OLD_UPDATED_AT)) != null) {
                t.updatedAt(ParseImpreciseDateFormat.getInstance().parse(string));
            }
            if (jSONObject.has(KEY_OLD_POINTERS)) {
                JSONObject jSONObject2 = jSONObject.getJSONObject(KEY_OLD_POINTERS);
                Iterator<String> itKeys = jSONObject2.keys();
                while (itKeys.hasNext()) {
                    String next = itKeys.next();
                    JSONArray jSONArray = jSONObject2.getJSONArray(next);
                    t.put(next, ParseObject.createWithoutData(jSONArray.optString(0), jSONArray.optString(1)));
                }
            }
            JSONObject jSONObjectOptJSONObject = jSONObject.optJSONObject("data");
            if (jSONObjectOptJSONObject != null) {
                Iterator<String> itKeys2 = jSONObjectOptJSONObject.keys();
                while (itKeys2.hasNext()) {
                    String next2 = itKeys2.next();
                    if (next2.equals(KEY_OBJECT_ID)) {
                        t.objectId(jSONObjectOptJSONObject.getString(next2));
                    } else if (next2.equals(KEY_CREATED_AT)) {
                        t.createdAt(ParseDateFormat.getInstance().parse(jSONObjectOptJSONObject.getString(next2)));
                    } else if (next2.equals(KEY_UPDATED_AT)) {
                        t.updatedAt(ParseDateFormat.getInstance().parse(jSONObjectOptJSONObject.getString(next2)));
                    } else {
                        t.put(next2, parseDecoder.decode(jSONObjectOptJSONObject.get(next2)));
                    }
                }
            }
            return t;
        } catch (JSONException e) {
            throw new RuntimeException(e);
        }
    }
}
