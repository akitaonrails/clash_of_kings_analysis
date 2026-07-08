package com.parse;

import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class ParseAddUniqueOperation implements ParseFieldOperation {
    protected final LinkedHashSet<Object> objects;

    public ParseAddUniqueOperation(Collection<?> collection) {
        LinkedHashSet<Object> linkedHashSet = new LinkedHashSet<>();
        this.objects = linkedHashSet;
        linkedHashSet.addAll(collection);
    }

    @Override // com.parse.ParseFieldOperation
    public JSONObject encode(ParseEncoder parseEncoder) throws JSONException {
        JSONObject jSONObject = new JSONObject();
        jSONObject.put("__op", "AddUnique");
        jSONObject.put("objects", parseEncoder.encode(new ArrayList(this.objects)));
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
            if ((value instanceof JSONArray) || (value instanceof List)) {
                return new ParseSetOperation(apply(value, null));
            }
            throw new IllegalArgumentException("You can only add an item to a List or JSONArray.");
        }
        if (parseFieldOperation instanceof ParseAddUniqueOperation) {
            return new ParseAddUniqueOperation((List) apply(new ArrayList(((ParseAddUniqueOperation) parseFieldOperation).objects), null));
        }
        throw new IllegalArgumentException("Operation is invalid after previous operation.");
    }

    @Override // com.parse.ParseFieldOperation
    public Object apply(Object obj, String str) {
        if (obj == null) {
            return new ArrayList(this.objects);
        }
        if (obj instanceof JSONArray) {
            return new JSONArray((Collection) apply(ParseFieldOperations.jsonArrayAsArrayList((JSONArray) obj), str));
        }
        if (obj instanceof List) {
            ArrayList arrayList = new ArrayList((List) obj);
            HashMap map = new HashMap();
            for (int i = 0; i < arrayList.size(); i++) {
                if (arrayList.get(i) instanceof ParseObject) {
                    map.put(((ParseObject) arrayList.get(i)).getObjectId(), Integer.valueOf(i));
                }
            }
            for (Object obj2 : this.objects) {
                if (obj2 instanceof ParseObject) {
                    String objectId = ((ParseObject) obj2).getObjectId();
                    if (objectId != null && map.containsKey(objectId)) {
                        arrayList.set(((Integer) map.get(objectId)).intValue(), obj2);
                    } else if (!arrayList.contains(obj2)) {
                        arrayList.add(obj2);
                    }
                } else if (!arrayList.contains(obj2)) {
                    arrayList.add(obj2);
                }
            }
            return arrayList;
        }
        throw new IllegalArgumentException("Operation is invalid after previous operation.");
    }
}
