package net.sf.json.util;

import com.amazonaws.services.s3.internal.Constants;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.google.android.gms.ads.AdError;
import java.math.BigDecimal;
import java.math.BigInteger;
import java.util.Collection;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import net.sf.ezmorph.MorphUtils;
import net.sf.ezmorph.MorpherRegistry;
import net.sf.ezmorph.bean.MorphDynaBean;
import net.sf.ezmorph.bean.MorphDynaClass;
import net.sf.json.JSON;
import net.sf.json.JSONArray;
import net.sf.json.JSONException;
import net.sf.json.JSONFunction;
import net.sf.json.JSONNull;
import net.sf.json.JSONObject;
import net.sf.json.JSONString;
import net.sf.json.JsonConfig;
import net.sf.json.regexp.RegexpUtils;
import org.apache.commons.beanutils.DynaBean;
import org.apache.commons.lang.exception.NestableRuntimeException;

/* JADX INFO: loaded from: classes6.dex */
public final class JSONUtils {
    public static final String DOUBLE_QUOTE = "\"";
    private static final String FUNCTION_BODY_PATTERN = "^function[ ]?\\(.*?\\)[ \n\t]*\\{(.*?)\\}$";
    private static final String FUNCTION_HEADER_PATTERN = "^function[ ]?\\(.*?\\)$";
    private static final String FUNCTION_PARAMS_PATTERN = "^function[ ]?\\((.*?)\\).*";
    private static final String FUNCTION_PATTERN = "^function[ ]?\\(.*?\\)[ \n\t]*\\{.*?\\}$";
    private static final String FUNCTION_PREFIX = "function";
    public static final String SINGLE_QUOTE = "'";
    private static final MorpherRegistry morpherRegistry;

    static {
        MorpherRegistry morpherRegistry2 = new MorpherRegistry();
        morpherRegistry = morpherRegistry2;
        MorphUtils.registerStandardMorphers(morpherRegistry2);
    }

    public static String convertToJavaIdentifier(String str) {
        return convertToJavaIdentifier(str, new JsonConfig());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static String convertToJavaIdentifier(String str, JsonConfig jsonConfig) throws NestableRuntimeException {
        try {
            return jsonConfig.getJavaIdentifierTransformer().transformToJavaIdentifier(str);
        } catch (Exception e) {
            throw new JSONException(e);
        } catch (JSONException e2) {
            throw e2;
        }
    }

    public static String doubleToString(double d) {
        if (Double.isInfinite(d) || Double.isNaN(d)) {
            return Constants.NULL_VERSION_ID;
        }
        String string = Double.toString(d);
        if (string.indexOf(46) <= 0 || string.indexOf(101) >= 0 || string.indexOf(69) >= 0) {
            return string;
        }
        while (string.endsWith("0")) {
            string = string.substring(0, string.length() - 1);
        }
        return string.endsWith(InstructionFileId.DOT) ? string.substring(0, string.length() - 1) : string;
    }

    public static String getFunctionBody(String str) {
        return RegexpUtils.getMatcher(FUNCTION_BODY_PATTERN, true).getGroupIfMatches(str, 1);
    }

    public static String getFunctionParams(String str) {
        return RegexpUtils.getMatcher(FUNCTION_PARAMS_PATTERN, true).getGroupIfMatches(str, 1);
    }

    public static Class getInnerComponentType(Class cls) {
        return !cls.isArray() ? cls : getInnerComponentType(cls.getComponentType());
    }

    public static MorpherRegistry getMorpherRegistry() {
        return morpherRegistry;
    }

    public static Map getProperties(JSONObject jSONObject) {
        HashMap map = new HashMap();
        Iterator itKeys = jSONObject.keys();
        while (itKeys.hasNext()) {
            String str = (String) itKeys.next();
            map.put(str, getTypeClass(jSONObject.get(str)));
        }
        return map;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static Class getTypeClass(Object obj) throws NestableRuntimeException {
        if (isNull(obj)) {
            return Object.class;
        }
        if (isArray(obj)) {
            return List.class;
        }
        if (isFunction(obj)) {
            return JSONFunction.class;
        }
        if (isBoolean(obj)) {
            return Boolean.class;
        }
        if (isNumber(obj)) {
            Number number = (Number) obj;
            if (isInteger(number)) {
                return Integer.class;
            }
            if (isLong(number)) {
                return Long.class;
            }
            if (isFloat(number)) {
                return Float.class;
            }
            if (isBigInteger(number)) {
                return BigInteger.class;
            }
            if (isBigDecimal(number)) {
                return BigDecimal.class;
            }
            if (isDouble(number)) {
                return Double.class;
            }
            throw new JSONException("Unsupported type");
        }
        if (isString(obj)) {
            return String.class;
        }
        if (isObject(obj)) {
            return Object.class;
        }
        throw new JSONException("Unsupported type");
    }

    public static int hashCode(Object obj) {
        if (obj == null) {
            return JSONNull.getInstance().hashCode();
        }
        if ((obj instanceof JSON) || (obj instanceof String) || (obj instanceof JSONFunction)) {
            return obj.hashCode();
        }
        return String.valueOf(obj).hashCode();
    }

    public static boolean isArray(Class cls) {
        return cls != null && (cls.isArray() || Collection.class.isAssignableFrom(cls) || JSONArray.class.isAssignableFrom(cls));
    }

    public static boolean isArray(Object obj) {
        return (obj != null && obj.getClass().isArray()) || (obj instanceof Collection) || (obj instanceof JSONArray);
    }

    public static boolean isBoolean(Class cls) {
        return cls != null && (Boolean.TYPE.isAssignableFrom(cls) || Boolean.class.isAssignableFrom(cls));
    }

    public static boolean isBoolean(Object obj) {
        if (obj instanceof Boolean) {
            return true;
        }
        return obj != null && obj.getClass() == Boolean.TYPE;
    }

    public static boolean isDouble(Class cls) {
        return cls != null && (Double.TYPE.isAssignableFrom(cls) || Double.class.isAssignableFrom(cls));
    }

    public static boolean isFunction(Object obj) {
        if (!(obj instanceof String)) {
            return obj instanceof JSONFunction;
        }
        String str = (String) obj;
        return str.startsWith("function") && RegexpUtils.getMatcher(FUNCTION_PATTERN, true).matches(str);
    }

    public static boolean isFunctionHeader(Object obj) {
        if (!(obj instanceof String)) {
            return false;
        }
        String str = (String) obj;
        return str.startsWith("function") && RegexpUtils.getMatcher(FUNCTION_HEADER_PATTERN, true).matches(str);
    }

    public static boolean isJavaIdentifier(String str) {
        if (str.length() == 0 || !Character.isJavaIdentifierStart(str.charAt(0))) {
            return false;
        }
        for (int i = 1; i < str.length(); i++) {
            if (!Character.isJavaIdentifierPart(str.charAt(i))) {
                return false;
            }
        }
        return true;
    }

    public static boolean isNull(Object obj) {
        if (obj instanceof JSONObject) {
            return ((JSONObject) obj).isNullObject();
        }
        return JSONNull.getInstance().equals(obj);
    }

    public static boolean isNumber(Class cls) {
        return cls != null && (Byte.TYPE.isAssignableFrom(cls) || Short.TYPE.isAssignableFrom(cls) || Integer.TYPE.isAssignableFrom(cls) || Long.TYPE.isAssignableFrom(cls) || Float.TYPE.isAssignableFrom(cls) || Double.TYPE.isAssignableFrom(cls) || Number.class.isAssignableFrom(cls));
    }

    public static boolean isNumber(Object obj) {
        if (obj != null && obj.getClass() == Byte.TYPE) {
            return true;
        }
        if (obj != null && obj.getClass() == Short.TYPE) {
            return true;
        }
        if (obj != null && obj.getClass() == Integer.TYPE) {
            return true;
        }
        if (obj != null && obj.getClass() == Long.TYPE) {
            return true;
        }
        if (obj != null && obj.getClass() == Float.TYPE) {
            return true;
        }
        if (obj == null || obj.getClass() != Double.TYPE) {
            return obj instanceof Number;
        }
        return true;
    }

    public static boolean isObject(Object obj) {
        return !(isNumber(obj) || isString(obj) || isBoolean(obj) || isArray(obj) || isFunction(obj)) || isNull(obj);
    }

    public static boolean isString(Class cls) {
        return cls != null && (String.class.isAssignableFrom(cls) || Character.TYPE.isAssignableFrom(cls) || Character.class.isAssignableFrom(cls));
    }

    public static boolean isString(Object obj) {
        if ((obj instanceof String) || (obj instanceof Character)) {
            return true;
        }
        if (obj != null) {
            return obj.getClass() == Character.TYPE || String.class.isAssignableFrom(obj.getClass());
        }
        return false;
    }

    public static boolean mayBeJSON(String str) {
        return str != null && (Constants.NULL_VERSION_ID.equals(str) || ((str.startsWith("[") && str.endsWith("]")) || (str.startsWith("{") && str.endsWith("}"))));
    }

    public static DynaBean newDynaBean(JSONObject jSONObject) {
        return newDynaBean(jSONObject, new JsonConfig());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static DynaBean newDynaBean(JSONObject jSONObject, JsonConfig jsonConfig) throws NestableRuntimeException {
        Map properties = getProperties(jSONObject);
        Iterator it = properties.entrySet().iterator();
        while (it.hasNext()) {
            String str = (String) ((Map.Entry) it.next()).getKey();
            if (!isJavaIdentifier(str)) {
                String strConvertToJavaIdentifier = convertToJavaIdentifier(str, jsonConfig);
                if (strConvertToJavaIdentifier.compareTo(str) != 0) {
                    properties.put(strConvertToJavaIdentifier, properties.remove(str));
                }
            }
        }
        MorphDynaClass morphDynaClass = new MorphDynaClass(properties);
        try {
            MorphDynaBean morphDynaBeanNewInstance = morphDynaClass.newInstance();
            morphDynaBeanNewInstance.setDynaBeanClass(morphDynaClass);
            return morphDynaBeanNewInstance;
        } catch (Exception e) {
            throw new JSONException(e);
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static String numberToString(Number number) throws NestableRuntimeException {
        if (number == null) {
            throw new JSONException("Null pointer");
        }
        testValidity(number);
        String string = number.toString();
        if (string.indexOf(46) <= 0 || string.indexOf(101) >= 0 || string.indexOf(69) >= 0) {
            return string;
        }
        while (string.endsWith("0")) {
            string = string.substring(0, string.length() - 1);
        }
        return string.endsWith(InstructionFileId.DOT) ? string.substring(0, string.length() - 1) : string;
    }

    /* JADX WARN: Removed duplicated region for block: B:34:0x00de  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static java.lang.String quote(java.lang.String r13) {
        /*
            Method dump skipped, instruction units count: 266
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: net.sf.json.util.JSONUtils.quote(java.lang.String):java.lang.String");
    }

    public static String stripQuotes(String str) {
        if (str.length() < 2) {
            return str;
        }
        if (str.startsWith(SINGLE_QUOTE) && str.endsWith(SINGLE_QUOTE)) {
            return str.substring(1, str.length() - 1);
        }
        return (str.startsWith(DOUBLE_QUOTE) && str.endsWith(DOUBLE_QUOTE)) ? str.substring(1, str.length() - 1) : str;
    }

    public static boolean hasQuotes(String str) {
        if (str == null || str.length() < 2) {
            return false;
        }
        return (str.startsWith(SINGLE_QUOTE) && str.endsWith(SINGLE_QUOTE)) || (str.startsWith(DOUBLE_QUOTE) && str.endsWith(DOUBLE_QUOTE));
    }

    public static boolean isJsonKeyword(String str, JsonConfig jsonConfig) {
        if (str == null) {
            return false;
        }
        return Constants.NULL_VERSION_ID.equals(str) || "true".equals(str) || "false".equals(str) || (jsonConfig.isJavascriptCompliant() && AdError.UNDEFINED_DOMAIN.equals(str));
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static void testValidity(Object obj) throws NestableRuntimeException {
        if (obj != null) {
            if (obj instanceof Double) {
                Double d = (Double) obj;
                if (d.isInfinite() || d.isNaN()) {
                    throw new JSONException("JSON does not allow non-finite numbers");
                }
                return;
            }
            if (obj instanceof Float) {
                Float f = (Float) obj;
                if (f.isInfinite() || f.isNaN()) {
                    throw new JSONException("JSON does not allow non-finite numbers.");
                }
                return;
            }
            if (obj instanceof BigDecimal) {
                return;
            }
            boolean z = obj instanceof BigInteger;
        }
    }

    public static Number transformNumber(Number number) {
        if (number instanceof Float) {
            return new Double(number.toString());
        }
        if (number instanceof Short) {
            return new Integer(number.intValue());
        }
        if (number instanceof Byte) {
            return new Integer(number.intValue());
        }
        if (number instanceof Long) {
            if (number.longValue() <= new Long(2147483647L).longValue() && number.longValue() >= -2147483648L) {
                return new Integer(number.intValue());
            }
        }
        return number;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static String valueToString(Object obj) throws NestableRuntimeException {
        if (obj == null || isNull(obj)) {
            return Constants.NULL_VERSION_ID;
        }
        if (obj instanceof JSONFunction) {
            return ((JSONFunction) obj).toString();
        }
        if (obj instanceof JSONString) {
            try {
                String jSONString = ((JSONString) obj).toJSONString();
                if (jSONString instanceof String) {
                    return jSONString;
                }
                throw new JSONException("Bad value from toJSONString: " + ((Object) jSONString));
            } catch (Exception e) {
                throw new JSONException(e);
            }
        }
        if (obj instanceof Number) {
            return numberToString((Number) obj);
        }
        if ((obj instanceof Boolean) || (obj instanceof JSONObject) || (obj instanceof JSONArray)) {
            return obj.toString();
        }
        return quote(obj.toString());
    }

    public static String valueToString(Object obj, int i, int i2) {
        if (obj == null || isNull(obj)) {
            return Constants.NULL_VERSION_ID;
        }
        if (obj instanceof JSONFunction) {
            return ((JSONFunction) obj).toString();
        }
        if (obj instanceof JSONString) {
            return ((JSONString) obj).toJSONString();
        }
        if (obj instanceof Number) {
            return numberToString((Number) obj);
        }
        if (obj instanceof Boolean) {
            return obj.toString();
        }
        if (obj instanceof JSONObject) {
            return ((JSONObject) obj).toString(i, i2);
        }
        if (obj instanceof JSONArray) {
            return ((JSONArray) obj).toString(i, i2);
        }
        return quote(obj.toString());
    }

    private static boolean isBigDecimal(Number number) {
        if (number instanceof BigDecimal) {
            return true;
        }
        try {
            new BigDecimal(String.valueOf(number));
            return true;
        } catch (NumberFormatException unused) {
            return false;
        }
    }

    private static boolean isBigInteger(Number number) {
        if (number instanceof BigInteger) {
            return true;
        }
        try {
            new BigInteger(String.valueOf(number));
            return true;
        } catch (NumberFormatException unused) {
            return false;
        }
    }

    private static boolean isDouble(Number number) {
        if (number instanceof Double) {
            return true;
        }
        try {
            return !Double.isInfinite(Double.parseDouble(String.valueOf(number)));
        } catch (NumberFormatException unused) {
            return false;
        }
    }

    private static boolean isFloat(Number number) {
        if (number instanceof Float) {
            return true;
        }
        try {
            return !Float.isInfinite(Float.parseFloat(String.valueOf(number)));
        } catch (NumberFormatException unused) {
            return false;
        }
    }

    private static boolean isInteger(Number number) {
        if (number instanceof Integer) {
            return true;
        }
        try {
            Integer.parseInt(String.valueOf(number));
            return true;
        } catch (NumberFormatException unused) {
            return false;
        }
    }

    private static boolean isLong(Number number) {
        if (number instanceof Long) {
            return true;
        }
        try {
            Long.parseLong(String.valueOf(number));
            return true;
        } catch (NumberFormatException unused) {
            return false;
        }
    }

    private JSONUtils() {
    }
}
