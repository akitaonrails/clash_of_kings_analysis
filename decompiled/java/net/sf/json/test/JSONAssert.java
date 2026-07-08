package net.sf.json.test;

import com.amazonaws.services.s3.internal.Constants;
import java.util.Iterator;
import junit.framework.Assert;
import net.sf.ezmorph.object.IdentityObjectMorpher;
import net.sf.json.JSON;
import net.sf.json.JSONArray;
import net.sf.json.JSONException;
import net.sf.json.JSONFunction;
import net.sf.json.JSONNull;
import net.sf.json.JSONObject;
import net.sf.json.JSONSerializer;
import net.sf.json.util.JSONUtils;
import org.apache.commons.lang.exception.NestableRuntimeException;

/* JADX INFO: loaded from: classes6.dex */
public class JSONAssert extends Assert {
    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(JSON json, JSON json2) throws NestableRuntimeException {
        assertEquals((String) null, json, json2);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(JSONArray jSONArray, JSONArray jSONArray2) throws NestableRuntimeException {
        assertEquals((String) null, jSONArray, jSONArray2);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(JSONArray jSONArray, String str) throws NestableRuntimeException {
        assertEquals((String) null, jSONArray, str);
    }

    public static void assertEquals(JSONFunction jSONFunction, String str) {
        assertEquals((String) null, jSONFunction, str);
    }

    public static void assertEquals(JSONNull jSONNull, String str) {
        assertEquals((String) null, jSONNull, str);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(JSONObject jSONObject, JSONObject jSONObject2) throws NestableRuntimeException {
        assertEquals((String) null, jSONObject, jSONObject2);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(JSONObject jSONObject, String str) throws NestableRuntimeException {
        assertEquals((String) null, jSONObject, str);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(String str, JSON json, JSON json2) throws NestableRuntimeException {
        String string = str == null ? "" : new StringBuffer().append(str).append(": ").toString();
        if (json == null) {
            Assert.fail(new StringBuffer().append(string).append("expected was null").toString());
        }
        if (json2 == null) {
            Assert.fail(new StringBuffer().append(string).append("actual was null").toString());
        }
        if (json == json2 || json.equals(json2)) {
            return;
        }
        if (json instanceof JSONArray) {
            if (json2 instanceof JSONArray) {
                assertEquals(string, (JSONArray) json, (JSONArray) json2);
                return;
            } else {
                Assert.fail(new StringBuffer().append(string).append("actual is not a JSONArray").toString());
                return;
            }
        }
        if (json instanceof JSONObject) {
            if (json2 instanceof JSONObject) {
                assertEquals(string, (JSONObject) json, (JSONObject) json2);
                return;
            } else {
                Assert.fail(new StringBuffer().append(string).append("actual is not a JSONObject").toString());
                return;
            }
        }
        if (!(json instanceof JSONNull) || (json2 instanceof JSONNull)) {
            return;
        }
        Assert.fail(new StringBuffer().append(string).append("actual is not a JSONNull").toString());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(String str, JSONArray jSONArray) throws NestableRuntimeException {
        assertEquals((String) null, str, jSONArray);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(String str, JSONArray jSONArray, JSONArray jSONArray2) throws NestableRuntimeException {
        String string = str == null ? "" : new StringBuffer().append(str).append(": ").toString();
        if (jSONArray == null) {
            Assert.fail(new StringBuffer().append(string).append("expected array was null").toString());
        }
        if (jSONArray2 == null) {
            Assert.fail(new StringBuffer().append(string).append("actual array was null").toString());
        }
        if (jSONArray == jSONArray2 || jSONArray.equals(jSONArray2)) {
            return;
        }
        if (jSONArray2.size() != jSONArray.size()) {
            Assert.fail(new StringBuffer().append(string).append("arrays sizes differed, expected.length()=").append(jSONArray.size()).append(" actual.length()=").append(jSONArray2.size()).toString());
        }
        int size = jSONArray.size();
        for (int i = 0; i < size; i++) {
            Object obj = jSONArray.get(i);
            Object obj2 = jSONArray2.get(i);
            if (JSONNull.getInstance().equals(obj)) {
                if (!JSONNull.getInstance().equals(obj2)) {
                    Assert.fail(new StringBuffer().append(string).append("arrays first differed at element [").append(i).append("];").toString());
                }
            } else if (JSONNull.getInstance().equals(obj2)) {
                Assert.fail(new StringBuffer().append(string).append("arrays first differed at element [").append(i).append("];").toString());
            }
            boolean z = obj instanceof JSONArray;
            if (z && (obj2 instanceof JSONArray)) {
                assertEquals(new StringBuffer().append(string).append("arrays first differed at element ").append(i).append(";").toString(), (JSONArray) obj, (JSONArray) obj2);
            } else {
                boolean z2 = obj instanceof String;
                if (z2 && (obj2 instanceof JSONFunction)) {
                    assertEquals(new StringBuffer().append(string).append("arrays first differed at element [").append(i).append("];").toString(), (String) obj, (JSONFunction) obj2);
                } else {
                    boolean z3 = obj instanceof JSONFunction;
                    if (z3 && (obj2 instanceof String)) {
                        assertEquals(new StringBuffer().append(string).append("arrays first differed at element [").append(i).append("];").toString(), (JSONFunction) obj, (String) obj2);
                    } else if ((obj instanceof JSONObject) && (obj2 instanceof JSONObject)) {
                        assertEquals(new StringBuffer().append(string).append("arrays first differed at element [").append(i).append("];").toString(), (JSONObject) obj, (JSONObject) obj2);
                    } else if (z && (obj2 instanceof JSONArray)) {
                        assertEquals(new StringBuffer().append(string).append("arrays first differed at element [").append(i).append("];").toString(), (JSONArray) obj, (JSONArray) obj2);
                    } else if (z3 && (obj2 instanceof JSONFunction)) {
                        Assert.assertEquals(new StringBuffer().append(string).append("arrays first differed at element [").append(i).append("];").toString(), (JSONFunction) obj, (JSONFunction) obj2);
                    } else if (z2) {
                        Assert.assertEquals(new StringBuffer().append(string).append("arrays first differed at element [").append(i).append("];").toString(), (String) obj, String.valueOf(obj2));
                    } else if (obj2 instanceof String) {
                        Assert.assertEquals(new StringBuffer().append(string).append("arrays first differed at element [").append(i).append("];").toString(), String.valueOf(obj), (String) obj2);
                    } else {
                        IdentityObjectMorpher morpherFor = JSONUtils.getMorpherRegistry().getMorpherFor(obj.getClass());
                        IdentityObjectMorpher morpherFor2 = JSONUtils.getMorpherRegistry().getMorpherFor(obj2.getClass());
                        if (morpherFor != null && morpherFor != IdentityObjectMorpher.getInstance()) {
                            Assert.assertEquals(new StringBuffer().append(string).append("arrays first differed at element [").append(i).append("];").toString(), obj, JSONUtils.getMorpherRegistry().morph(obj.getClass(), obj2));
                        } else if (morpherFor2 != null && morpherFor2 != IdentityObjectMorpher.getInstance()) {
                            Assert.assertEquals(new StringBuffer().append(string).append("arrays first differed at element [").append(i).append("];").toString(), JSONUtils.getMorpherRegistry().morph(obj.getClass(), obj), obj2);
                        } else {
                            Assert.assertEquals(new StringBuffer().append(string).append("arrays first differed at element [").append(i).append("];").toString(), obj, obj2);
                        }
                    }
                }
            }
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(String str, JSONArray jSONArray, String str2) throws NestableRuntimeException {
        try {
            assertEquals(str, jSONArray, JSONArray.fromObject(str2));
        } catch (JSONException unused) {
            Assert.fail(new StringBuffer().append(str == null ? "" : new StringBuffer().append(str).append(": ").toString()).append("actual is not a JSONArray").toString());
        }
    }

    public static void assertEquals(String str, JSONFunction jSONFunction) {
        assertEquals((String) null, str, jSONFunction);
    }

    public static void assertEquals(String str, JSONFunction jSONFunction, String str2) {
        String string = str == null ? "" : new StringBuffer().append(str).append(": ").toString();
        if (jSONFunction == null) {
            Assert.fail(new StringBuffer().append(string).append("expected function was null").toString());
        }
        if (str2 == null) {
            Assert.fail(new StringBuffer().append(string).append("actual string was null").toString());
        }
        try {
            Assert.assertEquals(string, jSONFunction, JSONFunction.parse(str2));
        } catch (JSONException unused) {
            Assert.fail(new StringBuffer().append(string).append(JSONUtils.SINGLE_QUOTE).append(str2).append("' is not a function").toString());
        }
    }

    public static void assertEquals(String str, JSONNull jSONNull) {
        assertEquals((String) null, str, jSONNull);
    }

    public static void assertEquals(String str, JSONNull jSONNull, String str2) {
        String string = str == null ? "" : new StringBuffer().append(str).append(": ").toString();
        if (str2 == null) {
            Assert.fail(new StringBuffer().append(string).append("actual string was null").toString());
        } else if (jSONNull == null) {
            Assert.assertEquals(string, Constants.NULL_VERSION_ID, str2);
        } else {
            Assert.assertEquals(string, jSONNull.toString(), str2);
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(String str, JSONObject jSONObject) throws NestableRuntimeException {
        assertEquals((String) null, str, jSONObject);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(String str, JSONObject jSONObject, JSONObject jSONObject2) throws NestableRuntimeException {
        String string = str == null ? "" : new StringBuffer().append(str).append(": ").toString();
        if (jSONObject == null) {
            Assert.fail(new StringBuffer().append(string).append("expected object was null").toString());
        }
        if (jSONObject2 == null) {
            Assert.fail(new StringBuffer().append(string).append("actual object was null").toString());
        }
        if (jSONObject == jSONObject2) {
            return;
        }
        if (jSONObject.isNullObject()) {
            if (jSONObject2.isNullObject()) {
                return;
            } else {
                Assert.fail(new StringBuffer().append(string).append("actual is not a null JSONObject").toString());
            }
        } else if (jSONObject2.isNullObject()) {
            Assert.fail(new StringBuffer().append(string).append("actual is a null JSONObject").toString());
        }
        Assert.assertEquals(new StringBuffer().append(string).append("names sizes differed, expected.names().length()=").append(jSONObject.names().size()).append(" actual.names().length()=").append(jSONObject2.names().size()).toString(), jSONObject.names().size(), jSONObject2.names().size());
        Iterator itKeys = jSONObject.keys();
        while (itKeys.hasNext()) {
            String str2 = (String) itKeys.next();
            Object objOpt = jSONObject.opt(str2);
            Object objOpt2 = jSONObject2.opt(str2);
            if (JSONNull.getInstance().equals(objOpt)) {
                if (!JSONNull.getInstance().equals(objOpt2)) {
                    Assert.fail(new StringBuffer().append(string).append("objects differed at key [").append(str2).append("];").toString());
                }
            } else if (JSONNull.getInstance().equals(objOpt2)) {
                Assert.fail(new StringBuffer().append(string).append("objects differed at key [").append(str2).append("];").toString());
            }
            boolean z = objOpt instanceof String;
            if (z && (objOpt2 instanceof JSONFunction)) {
                assertEquals(new StringBuffer().append(string).append("objects differed at key [").append(str2).append("];").toString(), (String) objOpt, (JSONFunction) objOpt2);
            } else {
                boolean z2 = objOpt instanceof JSONFunction;
                if (z2 && (objOpt2 instanceof String)) {
                    assertEquals(new StringBuffer().append(string).append("objects differed at key [").append(str2).append("];").toString(), (JSONFunction) objOpt, (String) objOpt2);
                } else if ((objOpt instanceof JSONObject) && (objOpt2 instanceof JSONObject)) {
                    assertEquals(new StringBuffer().append(string).append("objects differed at key [").append(str2).append("];").toString(), (JSONObject) objOpt, (JSONObject) objOpt2);
                } else if ((objOpt instanceof JSONArray) && (objOpt2 instanceof JSONArray)) {
                    assertEquals(new StringBuffer().append(string).append("objects differed at key [").append(str2).append("];").toString(), (JSONArray) objOpt, (JSONArray) objOpt2);
                } else if (z2 && (objOpt2 instanceof JSONFunction)) {
                    Assert.assertEquals(new StringBuffer().append(string).append("objects differed at key [").append(str2).append("];").toString(), (JSONFunction) objOpt, (JSONFunction) objOpt2);
                } else if (z) {
                    Assert.assertEquals(new StringBuffer().append(string).append("objects differed at key [").append(str2).append("];").toString(), (String) objOpt, String.valueOf(objOpt2));
                } else if (objOpt2 instanceof String) {
                    Assert.assertEquals(new StringBuffer().append(string).append("objects differed at key [").append(str2).append("];").toString(), String.valueOf(objOpt), (String) objOpt2);
                } else {
                    IdentityObjectMorpher morpherFor = JSONUtils.getMorpherRegistry().getMorpherFor(objOpt.getClass());
                    IdentityObjectMorpher morpherFor2 = JSONUtils.getMorpherRegistry().getMorpherFor(objOpt2.getClass());
                    if (morpherFor != null && morpherFor != IdentityObjectMorpher.getInstance()) {
                        Assert.assertEquals(new StringBuffer().append(string).append("objects differed at key [").append(str2).append("];").toString(), objOpt, JSONUtils.getMorpherRegistry().morph(objOpt.getClass(), objOpt2));
                    } else if (morpherFor2 != null && morpherFor2 != IdentityObjectMorpher.getInstance()) {
                        Assert.assertEquals(new StringBuffer().append(string).append("objects differed at key [").append(str2).append("];").toString(), JSONUtils.getMorpherRegistry().morph(objOpt.getClass(), objOpt), objOpt2);
                    } else {
                        Assert.assertEquals(new StringBuffer().append(string).append("objects differed at key [").append(str2).append("];").toString(), objOpt, objOpt2);
                    }
                }
            }
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(String str, JSONObject jSONObject, String str2) throws NestableRuntimeException {
        try {
            assertEquals(str, jSONObject, JSONObject.fromObject(str2));
        } catch (JSONException unused) {
            Assert.fail(new StringBuffer().append(str == null ? "" : new StringBuffer().append(str).append(": ").toString()).append("actual is not a JSONObject").toString());
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(String str, String str2, JSONArray jSONArray) throws NestableRuntimeException {
        try {
            assertEquals(str, JSONArray.fromObject(str2), jSONArray);
        } catch (JSONException unused) {
            Assert.fail(new StringBuffer().append(str == null ? "" : new StringBuffer().append(str).append(": ").toString()).append("expected is not a JSONArray").toString());
        }
    }

    public static void assertEquals(String str, String str2, JSONFunction jSONFunction) {
        String string = str == null ? "" : new StringBuffer().append(str).append(": ").toString();
        if (str2 == null) {
            Assert.fail(new StringBuffer().append(string).append("expected string was null").toString());
        }
        if (jSONFunction == null) {
            Assert.fail(new StringBuffer().append(string).append("actual function was null").toString());
        }
        try {
            Assert.assertEquals(string, JSONFunction.parse(str2), jSONFunction);
        } catch (JSONException unused) {
            Assert.fail(new StringBuffer().append(string).append(JSONUtils.SINGLE_QUOTE).append(str2).append("' is not a function").toString());
        }
    }

    public static void assertEquals(String str, String str2, JSONNull jSONNull) {
        String string = str == null ? "" : new StringBuffer().append(str).append(": ").toString();
        if (str2 == null) {
            Assert.fail(new StringBuffer().append(string).append("expected was null").toString());
        } else if (jSONNull == null) {
            Assert.assertEquals(string, str2, Constants.NULL_VERSION_ID);
        } else {
            Assert.assertEquals(string, str2, jSONNull.toString());
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertEquals(String str, String str2, JSONObject jSONObject) throws NestableRuntimeException {
        try {
            assertEquals(str, JSONObject.fromObject(str2), jSONObject);
        } catch (JSONException unused) {
            Assert.fail(new StringBuffer().append(str == null ? "" : new StringBuffer().append(str).append(": ").toString()).append("expected is not a JSONObject").toString());
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertJsonEquals(String str, String str2) throws NestableRuntimeException {
        assertJsonEquals(null, str, str2);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void assertJsonEquals(String str, String str2, String str3) throws NestableRuntimeException {
        JSON json;
        String string = str == null ? "" : new StringBuffer().append(str).append(": ").toString();
        if (str2 == null) {
            Assert.fail(new StringBuffer().append(string).append("expected was null").toString());
        }
        if (str3 == null) {
            Assert.fail(new StringBuffer().append(string).append("actual was null").toString());
        }
        JSON json2 = null;
        try {
            json = JSONSerializer.toJSON(str2);
        } catch (JSONException unused) {
            Assert.fail(new StringBuffer().append(string).append("expected is not a valid JSON string").toString());
            json = null;
        }
        try {
            json2 = JSONSerializer.toJSON(str3);
        } catch (JSONException unused2) {
            Assert.fail(new StringBuffer().append(string).append("actual is not a valid JSON string").toString());
        }
        assertEquals(string, json, json2);
    }

    public static void assertNotNull(JSON json) {
        assertNotNull(null, json);
    }

    public static void assertNotNull(String str, JSON json) {
        String string = str == null ? "" : new StringBuffer().append(str).append(": ").toString();
        if (json instanceof JSONObject) {
            Assert.assertFalse(new StringBuffer().append(string).append("Object is null").toString(), ((JSONObject) json).isNullObject());
        } else if (JSONNull.getInstance().equals(json)) {
            Assert.fail(new StringBuffer().append(string).append("Object is null").toString());
        }
    }

    public static void assertNull(JSON json) {
        assertNull(null, json);
    }

    public static void assertNull(String str, JSON json) {
        String string = str == null ? "" : new StringBuffer().append(str).append(": ").toString();
        if (json instanceof JSONObject) {
            Assert.assertTrue(new StringBuffer().append(string).append("Object is not null").toString(), ((JSONObject) json).isNullObject());
        } else {
            if (JSONNull.getInstance().equals(json)) {
                return;
            }
            Assert.fail(new StringBuffer().append(string).append("Object is not null").toString());
        }
    }
}
