package com.parse;

import java.util.HashMap;
import java.util.Iterator;
import java.util.UUID;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class ParseOperationSet extends HashMap<String, ParseFieldOperation> {
    private static final String REST_KEY_IS_SAVE_EVENTUALLY = "__isSaveEventually";
    private static final String REST_KEY_UUID = "__uuid";
    private static final long serialVersionUID = 1;
    private boolean isSaveEventually;
    private final String uuid;

    public ParseOperationSet() {
        this(UUID.randomUUID().toString());
    }

    public ParseOperationSet(ParseOperationSet parseOperationSet) {
        super(parseOperationSet);
        this.isSaveEventually = false;
        this.uuid = parseOperationSet.getUUID();
        this.isSaveEventually = parseOperationSet.isSaveEventually;
    }

    private ParseOperationSet(String str) {
        this.isSaveEventually = false;
        this.uuid = str;
    }

    public String getUUID() {
        return this.uuid;
    }

    public void setIsSaveEventually(boolean z) {
        this.isSaveEventually = z;
    }

    public boolean isSaveEventually() {
        return this.isSaveEventually;
    }

    public void mergeFrom(ParseOperationSet parseOperationSet) {
        for (String str : parseOperationSet.keySet()) {
            ParseFieldOperation parseFieldOperationMergeWithPrevious = parseOperationSet.get(str);
            ParseFieldOperation parseFieldOperation = get(str);
            if (parseFieldOperation != null) {
                parseFieldOperationMergeWithPrevious = parseFieldOperation.mergeWithPrevious(parseFieldOperationMergeWithPrevious);
            }
            put(str, parseFieldOperationMergeWithPrevious);
        }
    }

    public JSONObject toRest(ParseEncoder parseEncoder) throws JSONException {
        JSONObject jSONObject = new JSONObject();
        for (String str : keySet()) {
            jSONObject.put(str, ((ParseFieldOperation) get(str)).encode(parseEncoder));
        }
        jSONObject.put(REST_KEY_UUID, this.uuid);
        if (this.isSaveEventually) {
            jSONObject.put(REST_KEY_IS_SAVE_EVENTUALLY, true);
        }
        return jSONObject;
    }

    public static ParseOperationSet fromRest(JSONObject jSONObject, ParseDecoder parseDecoder) throws JSONException {
        ParseFieldOperation parseSetOperation;
        Iterator<String> itKeys = jSONObject.keys();
        String[] strArr = new String[jSONObject.length()];
        int i = 0;
        while (itKeys.hasNext()) {
            strArr[i] = itKeys.next();
            i++;
        }
        JSONObject jSONObject2 = new JSONObject(jSONObject, strArr);
        String str = (String) jSONObject2.remove(REST_KEY_UUID);
        ParseOperationSet parseOperationSet = str == null ? new ParseOperationSet() : new ParseOperationSet(str);
        boolean zOptBoolean = jSONObject2.optBoolean(REST_KEY_IS_SAVE_EVENTUALLY);
        jSONObject2.remove(REST_KEY_IS_SAVE_EVENTUALLY);
        parseOperationSet.setIsSaveEventually(zOptBoolean);
        Iterator<String> itKeys2 = jSONObject2.keys();
        while (itKeys2.hasNext()) {
            String next = itKeys2.next();
            Object objDecode = parseDecoder.decode(jSONObject2.get(next));
            if (next.equals("ACL")) {
                objDecode = ParseACL.createACLFromJSONObject(jSONObject2.getJSONObject(next), parseDecoder);
            }
            if (objDecode instanceof ParseFieldOperation) {
                parseSetOperation = (ParseFieldOperation) objDecode;
            } else {
                parseSetOperation = new ParseSetOperation(objDecode);
            }
            parseOperationSet.put(next, parseSetOperation);
        }
        return parseOperationSet;
    }
}
