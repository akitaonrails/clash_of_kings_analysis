package com.parse;

import com.parse.ParseObject;
import com.parse.ParseQuery;
import java.lang.ref.WeakReference;
import java.util.Collections;
import java.util.HashSet;
import java.util.Iterator;
import java.util.Set;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
public class ParseRelation<T extends ParseObject> {
    private String key;
    private Set<ParseObject> knownObjects;
    private final Object mutex;
    private WeakReference<ParseObject> parent;
    private String parentClassName;
    private String parentObjectId;
    private String targetClass;

    ParseRelation(ParseObject parseObject, String str) {
        this.mutex = new Object();
        this.knownObjects = new HashSet();
        this.parent = new WeakReference<>(parseObject);
        this.parentObjectId = parseObject.getObjectId();
        this.parentClassName = parseObject.getClassName();
        this.key = str;
        this.targetClass = null;
    }

    ParseRelation(String str) {
        this.mutex = new Object();
        this.knownObjects = new HashSet();
        this.parent = null;
        this.parentObjectId = null;
        this.parentClassName = null;
        this.key = null;
        this.targetClass = str;
    }

    ParseRelation(JSONObject jSONObject, ParseDecoder parseDecoder) {
        this.mutex = new Object();
        this.knownObjects = new HashSet();
        this.parent = null;
        this.parentObjectId = null;
        this.parentClassName = null;
        this.key = null;
        this.targetClass = jSONObject.optString("className", null);
        JSONArray jSONArrayOptJSONArray = jSONObject.optJSONArray("objects");
        if (jSONArrayOptJSONArray != null) {
            for (int i = 0; i < jSONArrayOptJSONArray.length(); i++) {
                this.knownObjects.add((ParseObject) parseDecoder.decode(jSONArrayOptJSONArray.optJSONObject(i)));
            }
        }
    }

    void ensureParentAndKey(ParseObject parseObject, String str) {
        synchronized (this.mutex) {
            if (this.parent == null) {
                this.parent = new WeakReference<>(parseObject);
                this.parentObjectId = parseObject.getObjectId();
                this.parentClassName = parseObject.getClassName();
            }
            if (this.key == null) {
                this.key = str;
            }
            if (this.parent.get() != parseObject) {
                throw new IllegalStateException("Internal error. One ParseRelation retrieved from two different ParseObjects.");
            }
            if (!this.key.equals(str)) {
                throw new IllegalStateException("Internal error. One ParseRelation retrieved from two different keys.");
            }
        }
    }

    public void add(T t) {
        synchronized (this.mutex) {
            ParseRelationOperation parseRelationOperation = new ParseRelationOperation(Collections.singleton(t), null);
            this.targetClass = parseRelationOperation.getTargetClass();
            getParent().performOperation(this.key, parseRelationOperation);
            this.knownObjects.add(t);
        }
    }

    public void remove(T t) {
        synchronized (this.mutex) {
            ParseRelationOperation parseRelationOperation = new ParseRelationOperation(null, Collections.singleton(t));
            this.targetClass = parseRelationOperation.getTargetClass();
            getParent().performOperation(this.key, parseRelationOperation);
            this.knownObjects.remove(t);
        }
    }

    public ParseQuery<T> getQuery() {
        ParseQuery.State.Builder<T> builder;
        ParseQuery<T> parseQuery;
        synchronized (this.mutex) {
            String str = this.targetClass;
            if (str == null) {
                builder = new ParseQuery.State.Builder(this.parentClassName).redirectClassNameForKey(this.key);
            } else {
                builder = new ParseQuery.State.Builder<>(str);
            }
            builder.whereRelatedTo(getParent(), this.key);
            parseQuery = new ParseQuery<>(builder);
        }
        return parseQuery;
    }

    JSONObject encodeToJSON(ParseEncoder parseEncoder) throws JSONException {
        JSONObject jSONObject;
        synchronized (this.mutex) {
            jSONObject = new JSONObject();
            jSONObject.put("__type", "Relation");
            jSONObject.put("className", this.targetClass);
            JSONArray jSONArray = new JSONArray();
            Iterator<ParseObject> it = this.knownObjects.iterator();
            while (it.hasNext()) {
                try {
                    jSONArray.put(parseEncoder.encodeRelatedObject(it.next()));
                } catch (Exception unused) {
                }
            }
            jSONObject.put("objects", jSONArray);
        }
        return jSONObject;
    }

    String getTargetClass() {
        String str;
        synchronized (this.mutex) {
            str = this.targetClass;
        }
        return str;
    }

    void setTargetClass(String str) {
        synchronized (this.mutex) {
            this.targetClass = str;
        }
    }

    void addKnownObject(ParseObject parseObject) {
        synchronized (this.mutex) {
            this.knownObjects.add(parseObject);
        }
    }

    void removeKnownObject(ParseObject parseObject) {
        synchronized (this.mutex) {
            this.knownObjects.remove(parseObject);
        }
    }

    boolean hasKnownObject(ParseObject parseObject) {
        boolean zContains;
        synchronized (this.mutex) {
            zContains = this.knownObjects.contains(parseObject);
        }
        return zContains;
    }

    ParseObject getParent() {
        WeakReference<ParseObject> weakReference = this.parent;
        if (weakReference == null) {
            return null;
        }
        if (weakReference.get() == null) {
            return ParseObject.createWithoutData(this.parentClassName, this.parentObjectId);
        }
        return this.parent.get();
    }

    String getKey() {
        return this.key;
    }

    Set<ParseObject> getKnownObjects() {
        return this.knownObjects;
    }
}
