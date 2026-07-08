package com.thetransactioncompany.jsonrpc2.util;

import com.thetransactioncompany.jsonrpc2.JSONRPC2Error;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import kotlin.text.Typography;

/* JADX INFO: loaded from: classes3.dex */
public class NamedParamsRetriever extends ParamsRetriever {
    private Map<String, Object> params;

    private static void throwMissingParameterException(String... strArr) throws JSONRPC2Error {
        if (strArr.length == 1) {
            throw JSONRPC2Error.INVALID_PARAMS.appendMessage(": Missing \"" + strArr[0] + "\" parameter");
        }
        StringBuilder sb = new StringBuilder();
        for (String str : strArr) {
            if (sb.length() > 0) {
                sb.append(',');
            }
            sb.append(Typography.quote);
            sb.append(str);
            sb.append(Typography.quote);
        }
        throw JSONRPC2Error.INVALID_PARAMS.appendMessage(": Missing " + sb.toString() + " parameters");
    }

    private static void throwNullParameterException(String str) throws JSONRPC2Error {
        throw JSONRPC2Error.INVALID_PARAMS.appendMessage(": Parameter \"" + str + "\" must not be null");
    }

    private static void throwEnumParameterException(String str, String[] strArr) throws JSONRPC2Error {
        StringBuilder sb = new StringBuilder(": Enumerated parameter \"" + str + "\" must have values ");
        for (int i = 0; i < strArr.length; i++) {
            if (i > 0 && i == strArr.length - 1) {
                sb.append(" or ");
            } else if (i > 0) {
                sb.append(", ");
            }
            sb.append(Typography.quote);
            sb.append(strArr[i]);
            sb.append(Typography.quote);
        }
        throw JSONRPC2Error.INVALID_PARAMS.appendMessage(sb.toString());
    }

    private static <T extends Enum<T>> void throwEnumParameterException(String str, Class<T> cls) throws JSONRPC2Error {
        StringBuilder sb = new StringBuilder(": Enumerated parameter \"" + str + "\" must have values ");
        T[] enumConstants = cls.getEnumConstants();
        for (int i = 0; i < enumConstants.length; i++) {
            if (i > 0 && i == enumConstants.length - 1) {
                sb.append(" or ");
            } else if (i > 0) {
                sb.append(", ");
            }
            sb.append(Typography.quote);
            sb.append(enumConstants[i].toString());
            sb.append(Typography.quote);
        }
        throw JSONRPC2Error.INVALID_PARAMS.appendMessage(sb.toString());
    }

    private static JSONRPC2Error newUnexpectedParameterTypeException(String str) {
        return JSONRPC2Error.INVALID_PARAMS.appendMessage(": Parameter \"" + str + "\" has an unexpected JSON type");
    }

    private static JSONRPC2Error newArrayException(String str) {
        return JSONRPC2Error.INVALID_PARAMS.appendMessage(": Parameter \"" + str + "\" caused an array exception");
    }

    public NamedParamsRetriever(Map<String, Object> map) {
        this.params = null;
        if (map == null) {
            throw new IllegalArgumentException("The parameters map must not be null");
        }
        this.params = map;
    }

    public Map<String, Object> getParams() {
        return this.params;
    }

    @Override // com.thetransactioncompany.jsonrpc2.util.ParamsRetriever
    public int size() {
        return this.params.size();
    }

    public boolean hasParam(String str) {
        return this.params.containsKey(str);
    }

    @Deprecated
    public boolean hasParameter(String str) {
        return hasParam(str);
    }

    public boolean hasParams(String[] strArr) {
        return hasParams(strArr, null);
    }

    @Deprecated
    public boolean hasParameters(String[] strArr) {
        return hasParams(strArr);
    }

    public boolean hasParams(String[] strArr, String[] strArr2) {
        Map map = (Map) ((HashMap) this.params).clone();
        for (String str : strArr) {
            if (!map.containsKey(str)) {
                return false;
            }
            map.remove(str);
        }
        if (strArr2 != null) {
            for (String str2 : strArr2) {
                if (map.containsKey(str2)) {
                    map.remove(str2);
                }
            }
        }
        return map.size() == 0;
    }

    @Deprecated
    public boolean hasParameters(String[] strArr, String[] strArr2) {
        return hasParams(strArr, strArr2);
    }

    public String[] getNames() {
        Set<String> setKeySet = this.params.keySet();
        return (String[]) setKeySet.toArray(new String[setKeySet.size()]);
    }

    public void ensureParams(String[] strArr) throws JSONRPC2Error {
        ensureParameters(strArr, null);
    }

    @Deprecated
    public void ensureParameters(String[] strArr) throws JSONRPC2Error {
        ensureParams(strArr);
    }

    public void ensureParams(String[] strArr, String[] strArr2) throws JSONRPC2Error {
        if (hasParameters(strArr, strArr2)) {
            return;
        }
        throwMissingParameterException(strArr);
    }

    @Deprecated
    public void ensureParameters(String[] strArr, String[] strArr2) throws JSONRPC2Error {
        ensureParams(strArr, strArr2);
    }

    public void ensureParam(String str) throws JSONRPC2Error {
        if (hasParameter(str)) {
            return;
        }
        throwMissingParameterException(str);
    }

    @Deprecated
    public void ensureParameter(String str) throws JSONRPC2Error {
        ensureParam(str);
    }

    public <T> void ensureParam(String str, Class<T> cls) throws JSONRPC2Error {
        ensureParameter(str, cls, false);
    }

    @Deprecated
    public <T> void ensureParameter(String str, Class<T> cls) throws JSONRPC2Error {
        ensureParam(str, cls);
    }

    public <T> void ensureParam(String str, Class<T> cls, boolean z) throws JSONRPC2Error {
        ensureParameter(str);
        Object obj = this.params.get(str);
        if (obj == null) {
            if (z) {
                return;
            } else {
                throwNullParameterException(str);
            }
        }
        if (!cls.isAssignableFrom(obj.getClass())) {
            throw newUnexpectedParameterTypeException(str);
        }
    }

    @Deprecated
    public <T> void ensureParameter(String str, Class<T> cls, boolean z) throws JSONRPC2Error {
        ensureParam(str, cls, z);
    }

    public Object get(String str) throws JSONRPC2Error {
        ensureParameter(str);
        return this.params.get(str);
    }

    public <T> T get(String str, Class<T> cls) throws JSONRPC2Error {
        return (T) get(str, cls, false);
    }

    public <T> T get(String str, Class<T> cls, boolean z) throws JSONRPC2Error {
        ensureParameter(str, cls, z);
        try {
            return (T) this.params.get(str);
        } catch (ClassCastException unused) {
            throw newUnexpectedParameterTypeException(str);
        }
    }

    public <T> T getOpt(String str, Class<T> cls, T t) throws JSONRPC2Error {
        return (T) getOpt(str, cls, false, t);
    }

    public <T> T getOpt(String str, Class<T> cls, boolean z, T t) throws JSONRPC2Error {
        if (!hasParameter(str)) {
            return t;
        }
        ensureParameter(str, cls, z);
        try {
            return (T) this.params.get(str);
        } catch (ClassCastException unused) {
            throw newUnexpectedParameterTypeException(str);
        }
    }

    public String getString(String str) throws JSONRPC2Error {
        return getString(str, false);
    }

    public String getString(String str, boolean z) throws JSONRPC2Error {
        return (String) get(str, String.class, z);
    }

    public String getOptString(String str, String str2) throws JSONRPC2Error {
        return getOptString(str, false, str2);
    }

    public String getOptString(String str, boolean z, String str2) throws JSONRPC2Error {
        return (String) getOpt(str, String.class, z, str2);
    }

    public String getEnumString(String str, String[] strArr) throws JSONRPC2Error {
        return getEnumString(str, strArr, false);
    }

    public String getEnumString(String str, String[] strArr, boolean z) throws JSONRPC2Error {
        String enumStringMatch = getEnumStringMatch((String) get(str, String.class), strArr, z);
        if (enumStringMatch == null) {
            throwEnumParameterException(str, strArr);
        }
        return enumStringMatch;
    }

    public String getOptEnumString(String str, String[] strArr, String str2) throws JSONRPC2Error {
        return getOptEnumString(str, strArr, str2, false);
    }

    public String getOptEnumString(String str, String[] strArr, String str2, boolean z) throws JSONRPC2Error {
        String str3 = (String) getOpt(str, String.class, str2);
        if (str2 == null && str3 == null) {
            return null;
        }
        String enumStringMatch = getEnumStringMatch(str3, strArr, z);
        if (enumStringMatch == null) {
            throwEnumParameterException(str, strArr);
        }
        return enumStringMatch;
    }

    public <T extends Enum<T>> T getEnum(String str, Class<T> cls) throws JSONRPC2Error {
        return (T) getEnum(str, cls, false);
    }

    public <T extends Enum<T>> T getEnum(String str, Class<T> cls, boolean z) throws JSONRPC2Error {
        T t = (T) getEnumStringMatch((String) get(str, String.class), cls, z);
        if (t == null) {
            throwEnumParameterException(str, cls);
        }
        return t;
    }

    public <T extends Enum<T>> T getOptEnum(String str, Class<T> cls, T t) throws JSONRPC2Error {
        return (T) getOptEnum(str, cls, t, false);
    }

    public <T extends Enum<T>> T getOptEnum(String str, Class<T> cls, T t, boolean z) throws JSONRPC2Error {
        String str2;
        if (t != null) {
            str2 = (String) getOpt(str, String.class, t.toString());
        } else {
            str2 = (String) getOpt(str, String.class, null);
        }
        if (t == null && str2 == null) {
            return null;
        }
        T t2 = (T) getEnumStringMatch(str2, cls, z);
        if (t2 == null) {
            throwEnumParameterException(str, cls);
        }
        return t2;
    }

    public boolean getBoolean(String str) throws JSONRPC2Error {
        return ((Boolean) get(str, Boolean.class)).booleanValue();
    }

    public boolean getOptBoolean(String str, boolean z) throws JSONRPC2Error {
        return ((Boolean) getOpt(str, Boolean.class, Boolean.valueOf(z))).booleanValue();
    }

    public int getInt(String str) throws JSONRPC2Error {
        return ((Number) get(str, Number.class)).intValue();
    }

    public int getOptInt(String str, int i) throws JSONRPC2Error {
        return ((Number) getOpt(str, Number.class, Integer.valueOf(i))).intValue();
    }

    public long getLong(String str) throws JSONRPC2Error {
        return ((Number) get(str, Number.class)).longValue();
    }

    public long getOptLong(String str, long j) throws JSONRPC2Error {
        return ((Number) getOpt(str, Number.class, Long.valueOf(j))).longValue();
    }

    public float getFloat(String str) throws JSONRPC2Error {
        return ((Number) get(str, Number.class)).floatValue();
    }

    public float getOptFloat(String str, float f) throws JSONRPC2Error {
        return ((Number) getOpt(str, Number.class, Float.valueOf(f))).floatValue();
    }

    public double getDouble(String str) throws JSONRPC2Error {
        return ((Number) get(str, Number.class)).doubleValue();
    }

    public double getOptDouble(String str, double d) throws JSONRPC2Error {
        return ((Number) getOpt(str, Number.class, Double.valueOf(d))).doubleValue();
    }

    public List<Object> getList(String str) throws JSONRPC2Error {
        return getList(str, false);
    }

    public List<Object> getList(String str, boolean z) throws JSONRPC2Error {
        return (List) get(str, List.class, z);
    }

    public List<Object> getOptList(String str, List<Object> list) throws JSONRPC2Error {
        return getOptList(str, false, list);
    }

    public List<Object> getOptList(String str, boolean z, List<Object> list) throws JSONRPC2Error {
        return (List) getOpt(str, List.class, z, list);
    }

    public String[] getStringArray(String str) throws JSONRPC2Error {
        return getStringArray(str, false);
    }

    public String[] getStringArray(String str, boolean z) throws JSONRPC2Error {
        List<Object> list = getList(str, z);
        if (list == null) {
            return null;
        }
        try {
            return (String[]) list.toArray(new String[list.size()]);
        } catch (ArrayStoreException unused) {
            throw newArrayException(str);
        }
    }

    public String[] getOptStringArray(String str, String[] strArr) throws JSONRPC2Error {
        return getOptStringArray(str, false, strArr);
    }

    public String[] getOptStringArray(String str, boolean z, String[] strArr) throws JSONRPC2Error {
        return !hasParameter(str) ? strArr : getStringArray(str, z);
    }

    public Map<String, Object> getMap(String str) throws JSONRPC2Error {
        return getMap(str, false);
    }

    public Map<String, Object> getMap(String str, boolean z) throws JSONRPC2Error {
        try {
            return (Map) get(str, Map.class, z);
        } catch (ClassCastException unused) {
            throw newUnexpectedParameterTypeException(str);
        }
    }

    public Map<String, Object> getOptMap(String str, Map<String, Object> map) throws JSONRPC2Error {
        return getOptMap(str, false, map);
    }

    public Map<String, Object> getOptMap(String str, boolean z, Map<String, Object> map) throws JSONRPC2Error {
        try {
            return (Map) getOpt(str, Map.class, z, map);
        } catch (ClassCastException unused) {
            throw newUnexpectedParameterTypeException(str);
        }
    }
}
