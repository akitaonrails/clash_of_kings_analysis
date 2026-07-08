package com.parse;

import android.util.Base64;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import org.jboss.netty.handler.codec.http.HttpHeaders;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class ParseDecoder {
    private static final ParseDecoder INSTANCE = new ParseDecoder();

    public static ParseDecoder get() {
        return INSTANCE;
    }

    protected ParseDecoder() {
    }

    List<Object> convertJSONArrayToList(JSONArray jSONArray) {
        ArrayList arrayList = new ArrayList();
        for (int i = 0; i < jSONArray.length(); i++) {
            arrayList.add(decode(jSONArray.opt(i)));
        }
        return arrayList;
    }

    Map<String, Object> convertJSONObjectToMap(JSONObject jSONObject) {
        HashMap map = new HashMap();
        Iterator<String> itKeys = jSONObject.keys();
        while (itKeys.hasNext()) {
            String next = itKeys.next();
            map.put(next, decode(jSONObject.opt(next)));
        }
        return map;
    }

    protected ParseObject decodePointer(String str, String str2) {
        return ParseObject.createWithoutData(str, str2);
    }

    public Object decode(Object obj) {
        if (obj instanceof JSONArray) {
            return convertJSONArrayToList((JSONArray) obj);
        }
        if (!(obj instanceof JSONObject)) {
            return obj;
        }
        JSONObject jSONObject = (JSONObject) obj;
        if (jSONObject.optString("__op", null) != null) {
            try {
                return ParseFieldOperations.decode(jSONObject, this);
            } catch (JSONException e) {
                throw new RuntimeException(e);
            }
        }
        String strOptString = jSONObject.optString("__type", null);
        if (strOptString == null) {
            return convertJSONObjectToMap(jSONObject);
        }
        if (strOptString.equals("Date")) {
            return ParseDateFormat.getInstance().parse(jSONObject.optString("iso"));
        }
        if (strOptString.equals("Bytes")) {
            return Base64.decode(jSONObject.optString(HttpHeaders.Values.BASE64), 2);
        }
        if (strOptString.equals("Pointer")) {
            return decodePointer(jSONObject.optString("className"), jSONObject.optString("objectId"));
        }
        if (strOptString.equals("File")) {
            return new ParseFile(jSONObject, this);
        }
        if (strOptString.equals("GeoPoint")) {
            try {
                return new ParseGeoPoint(jSONObject.getDouble("latitude"), jSONObject.getDouble("longitude"));
            } catch (JSONException e2) {
                throw new RuntimeException(e2);
            }
        }
        if (strOptString.equals("Object")) {
            return ParseObject.fromJSON(jSONObject, null, true, this);
        }
        if (strOptString.equals("Relation")) {
            return new ParseRelation(jSONObject, this);
        }
        if (strOptString.equals("OfflineObject")) {
            throw new RuntimeException("An unexpected offline pointer was encountered.");
        }
        return null;
    }
}
