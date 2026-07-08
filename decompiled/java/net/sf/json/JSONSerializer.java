package net.sf.json;

import com.amazonaws.services.s3.internal.Constants;
import net.sf.json.util.JSONTokener;
import net.sf.json.util.JSONUtils;
import org.apache.commons.lang.exception.NestableRuntimeException;

/* JADX INFO: loaded from: classes6.dex */
public class JSONSerializer {
    public static Object toJava(JSON json) {
        return toJava(json, new JsonConfig());
    }

    public static Object toJava(JSON json, JsonConfig jsonConfig) {
        if (JSONUtils.isNull(json)) {
            return null;
        }
        if (json instanceof JSONArray) {
            if (jsonConfig.getArrayMode() == 2) {
                return JSONArray.toArray((JSONArray) json, jsonConfig);
            }
            return JSONArray.toCollection((JSONArray) json, jsonConfig);
        }
        return JSONObject.toBean((JSONObject) json, jsonConfig);
    }

    public static JSON toJSON(Object obj) {
        return toJSON(obj, new JsonConfig());
    }

    public static JSON toJSON(Object obj, JsonConfig jsonConfig) {
        if (obj == null) {
            return JSONNull.getInstance();
        }
        if (obj instanceof JSONString) {
            return toJSON((JSONString) obj, jsonConfig);
        }
        if (obj instanceof String) {
            return toJSON((String) obj, jsonConfig);
        }
        if (JSONUtils.isArray(obj)) {
            return JSONArray.fromObject(obj, jsonConfig);
        }
        try {
            return JSONObject.fromObject(obj, jsonConfig);
        } catch (JSONException unused) {
            if (obj instanceof JSONTokener) {
                ((JSONTokener) obj).reset();
            }
            return JSONArray.fromObject(obj, jsonConfig);
        }
    }

    private static JSON toJSON(JSONString jSONString, JsonConfig jsonConfig) {
        return toJSON(jSONString.toJSONString(), jsonConfig);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private static JSON toJSON(String str, JsonConfig jsonConfig) throws NestableRuntimeException {
        if (str.startsWith("[")) {
            return JSONArray.fromObject(str, jsonConfig);
        }
        if (str.startsWith("{")) {
            return JSONObject.fromObject(str, jsonConfig);
        }
        if (Constants.NULL_VERSION_ID.equals(str)) {
            return JSONNull.getInstance();
        }
        throw new JSONException("Invalid JSON String");
    }
}
