package net.sf.json.groovy;

import groovy.lang.Closure;
import groovy.lang.GString;
import groovy.lang.GroovyObjectSupport;
import groovy.lang.MissingMethodException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Stack;
import net.sf.json.JSON;
import net.sf.json.JSONArray;
import net.sf.json.JSONException;
import net.sf.json.JSONObject;
import net.sf.json.JSONSerializer;
import org.apache.commons.lang.exception.NestableRuntimeException;

/* JADX INFO: loaded from: classes6.dex */
public class JsonGroovyBuilder extends GroovyObjectSupport {
    private static final String JSON = "json";
    private JSON current;
    private Stack stack = new Stack();
    private Map properties = new HashMap();

    public Object getProperty(String str) {
        if (!this.stack.isEmpty()) {
            Object objPeek = this.stack.peek();
            if (objPeek instanceof JSONObject) {
                JSONObject jSONObject = (JSONObject) objPeek;
                if (jSONObject.containsKey(str)) {
                    return jSONObject.get(str);
                }
                return _getProperty(str);
            }
            return _getProperty(str);
        }
        return _getProperty(str);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: groovy.lang.MissingMethodException */
    /* JADX WARN: Removed duplicated region for block: B:39:0x009a  */
    /* JADX WARN: Removed duplicated region for block: B:40:0x00a7  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public java.lang.Object invokeMethod(java.lang.String r4, java.lang.Object r5) throws groovy.lang.MissingMethodException {
        /*
            Method dump skipped, instruction units count: 201
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: net.sf.json.groovy.JsonGroovyBuilder.invokeMethod(java.lang.String, java.lang.Object):java.lang.Object");
    }

    public void setProperty(String str, Object obj) {
        if (obj instanceof GString) {
            obj = obj.toString();
            try {
                obj = JSONSerializer.toJSON(obj);
            } catch (JSONException unused) {
            }
        } else if (obj instanceof Closure) {
            obj = createObject((Closure) obj);
        } else if (obj instanceof Map) {
            obj = createObject((Map) obj);
        } else if (obj instanceof List) {
            obj = createArray((List) obj);
        }
        append(str, obj);
    }

    private Object _getProperty(String str) {
        if (this.properties.containsKey(str)) {
            return this.properties.get(str);
        }
        return super.getProperty(str);
    }

    private void append(String str, Object obj) {
        if (!this.stack.isEmpty()) {
            JSON json = (JSON) this.stack.peek();
            this.current = json;
            _append(str, obj, json);
            return;
        }
        this.properties.put(str, obj);
    }

    private void _append(String str, Object obj, JSON json) {
        if (json instanceof JSONObject) {
            ((JSONObject) json).accumulate(str, obj);
        } else if (json instanceof JSONArray) {
            ((JSONArray) json).element(obj);
        }
    }

    private JSON createArray(List list) {
        JSONArray jSONArray = new JSONArray();
        this.stack.push(jSONArray);
        for (Object objCreateArray : list) {
            if (objCreateArray instanceof Closure) {
                objCreateArray = createObject((Closure) objCreateArray);
            } else if (objCreateArray instanceof Map) {
                objCreateArray = createObject((Map) objCreateArray);
            } else if (objCreateArray instanceof List) {
                objCreateArray = createArray((List) objCreateArray);
            }
            jSONArray.element(objCreateArray);
        }
        this.stack.pop();
        return jSONArray;
    }

    private JSON createObject(Closure closure) {
        JSONObject jSONObject = new JSONObject();
        this.stack.push(jSONObject);
        closure.setDelegate(this);
        closure.call();
        this.stack.pop();
        return jSONObject;
    }

    private JSON createObject(Map map) {
        JSONObject jSONObject = new JSONObject();
        this.stack.push(jSONObject);
        for (Map.Entry entry : map.entrySet()) {
            String strValueOf = String.valueOf(entry.getKey());
            Object value = entry.getValue();
            if (value instanceof Closure) {
                value = createObject((Closure) value);
            } else if (value instanceof Map) {
                value = createObject((Map) value);
            } else if (value instanceof List) {
                value = createArray((List) value);
            }
            jSONObject.element(strValueOf, value);
        }
        this.stack.pop();
        return jSONObject;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: groovy.lang.MissingMethodException */
    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private JSON createObject(String str, Object obj) throws NestableRuntimeException, MissingMethodException {
        Object[] objArr = (Object[]) obj;
        if (objArr.length == 0) {
            throw new MissingMethodException(str, getClass(), objArr);
        }
        if (objArr.length == 1) {
            Object obj2 = objArr[0];
            if (obj2 instanceof Closure) {
                return createObject((Closure) obj2);
            }
            if (obj2 instanceof Map) {
                return createObject((Map) obj2);
            }
            if (obj2 instanceof List) {
                return createArray((List) obj2);
            }
            throw new JSONException("Unsupported type");
        }
        JSONArray jSONArray = new JSONArray();
        this.stack.push(jSONArray);
        for (Object obj3 : objArr) {
            if (obj3 instanceof Closure) {
                append(str, createObject((Closure) obj3));
            } else if (obj3 instanceof Map) {
                append(str, createObject((Map) obj3));
            } else if (obj3 instanceof List) {
                append(str, createArray((List) obj3));
            } else {
                _append(str, obj3, (JSON) this.stack.peek());
            }
        }
        this.stack.pop();
        return jSONArray;
    }
}
