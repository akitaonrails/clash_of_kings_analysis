package com.parse;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class ParseAddOperation implements ParseFieldOperation {
    protected final ArrayList<Object> objects;

    public ParseAddOperation(Collection<?> collection) {
        ArrayList<Object> arrayList = new ArrayList<>();
        this.objects = arrayList;
        arrayList.addAll(collection);
    }

    @Override // com.parse.ParseFieldOperation
    public JSONObject encode(ParseEncoder parseEncoder) throws JSONException {
        JSONObject jSONObject = new JSONObject();
        jSONObject.put("__op", "Add");
        jSONObject.put("objects", parseEncoder.encode(this.objects));
        return jSONObject;
    }

    @Override // com.parse.ParseFieldOperation
    public ParseFieldOperation mergeWithPrevious(ParseFieldOperation parseFieldOperation) {
        if (parseFieldOperation == null) {
            return this;
        }
        if (parseFieldOperation instanceof ParseDeleteOperation) {
            return new ParseSetOperation(this.objects);
        }
        if (parseFieldOperation instanceof ParseSetOperation) {
            Object value = ((ParseSetOperation) parseFieldOperation).getValue();
            if (value instanceof JSONArray) {
                ArrayList<Object> arrayListJsonArrayAsArrayList = ParseFieldOperations.jsonArrayAsArrayList((JSONArray) value);
                arrayListJsonArrayAsArrayList.addAll(this.objects);
                return new ParseSetOperation(new JSONArray((Collection) arrayListJsonArrayAsArrayList));
            }
            if (value instanceof List) {
                ArrayList arrayList = new ArrayList((List) value);
                arrayList.addAll(this.objects);
                return new ParseSetOperation(arrayList);
            }
            throw new IllegalArgumentException("You can only add an item to a List or JSONArray.");
        }
        if (parseFieldOperation instanceof ParseAddOperation) {
            ArrayList arrayList2 = new ArrayList(((ParseAddOperation) parseFieldOperation).objects);
            arrayList2.addAll(this.objects);
            return new ParseAddOperation(arrayList2);
        }
        throw new IllegalArgumentException("Operation is invalid after previous operation.");
    }

    @Override // com.parse.ParseFieldOperation
    public Object apply(Object obj, String str) {
        if (obj == null) {
            return this.objects;
        }
        if (obj instanceof JSONArray) {
            return new JSONArray((Collection) apply(ParseFieldOperations.jsonArrayAsArrayList((JSONArray) obj), str));
        }
        if (obj instanceof List) {
            ArrayList arrayList = new ArrayList((List) obj);
            arrayList.addAll(this.objects);
            return arrayList;
        }
        throw new IllegalArgumentException("Operation is invalid after previous operation.");
    }
}
