package net.sf.json;

import com.google.android.gms.ads.AdError;
import java.beans.PropertyDescriptor;
import java.io.IOException;
import java.io.Writer;
import java.lang.annotation.Annotation;
import java.lang.reflect.Array;
import java.lang.reflect.Method;
import java.lang.reflect.ParameterizedType;
import java.lang.reflect.Type;
import java.util.ArrayList;
import java.util.Collection;
import java.util.ConcurrentModificationException;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.ListIterator;
import java.util.Map;
import java.util.NoSuchElementException;
import java.util.Set;
import net.sf.ezmorph.object.IdentityObjectMorpher;
import net.sf.json.processors.JsonValueProcessor;
import net.sf.json.processors.JsonVerifier;
import net.sf.json.util.JSONTokener;
import net.sf.json.util.JSONUtils;
import okhttp3.HttpUrl;
import org.apache.commons.lang.StringUtils;
import org.apache.commons.lang.exception.NestableRuntimeException;

/* JADX INFO: loaded from: classes6.dex */
public final class JSONArray extends AbstractJSON implements JSON, List, Comparable {
    private List elements = new ArrayList();
    private boolean expandElements;

    @Override // net.sf.json.JSON
    public boolean isArray() {
        return true;
    }

    public static JSONArray fromObject(Object obj) {
        return fromObject(obj, new JsonConfig());
    }

    public static JSONArray fromObject(Object obj, JsonConfig jsonConfig) {
        if (obj instanceof JSONString) {
            return _fromJSONString((JSONString) obj, jsonConfig);
        }
        if (obj instanceof JSONArray) {
            return _fromJSONArray((JSONArray) obj, jsonConfig);
        }
        if (obj instanceof Collection) {
            return _fromCollection((Collection) obj, jsonConfig);
        }
        if (obj instanceof JSONTokener) {
            return _fromJSONTokener((JSONTokener) obj, jsonConfig);
        }
        if (obj instanceof String) {
            return _fromString((String) obj, jsonConfig);
        }
        if (obj != null && obj.getClass().isArray()) {
            Class<?> componentType = obj.getClass().getComponentType();
            if (!componentType.isPrimitive()) {
                return _fromArray((Object[]) obj, jsonConfig);
            }
            if (componentType == Boolean.TYPE) {
                return _fromArray((boolean[]) obj, jsonConfig);
            }
            if (componentType == Byte.TYPE) {
                return _fromArray((byte[]) obj, jsonConfig);
            }
            if (componentType == Short.TYPE) {
                return _fromArray((short[]) obj, jsonConfig);
            }
            if (componentType == Integer.TYPE) {
                return _fromArray((int[]) obj, jsonConfig);
            }
            if (componentType == Long.TYPE) {
                return _fromArray((long[]) obj, jsonConfig);
            }
            if (componentType == Float.TYPE) {
                return _fromArray((float[]) obj, jsonConfig);
            }
            if (componentType == Double.TYPE) {
                return _fromArray((double[]) obj, jsonConfig);
            }
            if (componentType == Character.TYPE) {
                return _fromArray((char[]) obj, jsonConfig);
            }
            throw new JSONException("Unsupported type");
        }
        if (JSONUtils.isBoolean(obj) || JSONUtils.isFunction(obj) || JSONUtils.isNumber(obj) || JSONUtils.isNull(obj) || JSONUtils.isString(obj) || (obj instanceof JSON)) {
            fireArrayStartEvent(jsonConfig);
            JSONArray jSONArrayElement = new JSONArray().element(obj, jsonConfig);
            fireElementAddedEvent(0, jSONArrayElement.get(0), jsonConfig);
            fireArrayStartEvent(jsonConfig);
            return jSONArrayElement;
        }
        if (obj instanceof Enum) {
            return _fromArray((Enum) obj, jsonConfig);
        }
        if ((obj instanceof Annotation) || (obj != null && obj.getClass().isAnnotation())) {
            throw new JSONException("Unsupported type");
        }
        if (JSONUtils.isObject(obj)) {
            fireArrayStartEvent(jsonConfig);
            JSONArray jSONArrayElement2 = new JSONArray().element(JSONObject.fromObject(obj, jsonConfig));
            fireElementAddedEvent(0, jSONArrayElement2.get(0), jsonConfig);
            fireArrayStartEvent(jsonConfig);
            return jSONArrayElement2;
        }
        throw new JSONException("Unsupported type");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    /* JADX WARN: Byte code manipulation detected: skipped illegal throws declarations: [net.sf.json.JSONException] */
    public static Class[] getCollectionType(PropertyDescriptor propertyDescriptor, boolean z) throws NestableRuntimeException {
        Type genericReturnType;
        if (z) {
            genericReturnType = propertyDescriptor.getReadMethod().getGenericReturnType();
        } else {
            Method writeMethod = propertyDescriptor.getWriteMethod();
            Type[] genericParameterTypes = writeMethod.getGenericParameterTypes();
            if (1 != genericParameterTypes.length) {
                throw new JSONException("method " + writeMethod + " is not a standard setter");
            }
            genericReturnType = genericParameterTypes[0];
        }
        if (!(genericReturnType instanceof ParameterizedType)) {
            return null;
        }
        Type[] actualTypeArguments = ((ParameterizedType) genericReturnType).getActualTypeArguments();
        int length = actualTypeArguments.length;
        Class[] clsArr = new Class[length];
        for (int i = 0; i < length; i++) {
            clsArr[i] = (Class) actualTypeArguments[i];
        }
        return clsArr;
    }

    public static int[] getDimensions(JSONArray jSONArray) {
        int i = 0;
        if (jSONArray == null || jSONArray.isEmpty()) {
            return new int[]{0};
        }
        ArrayList arrayList = new ArrayList();
        processArrayDimensions(jSONArray, arrayList, 0);
        int[] iArr = new int[arrayList.size()];
        Iterator it = arrayList.iterator();
        while (it.hasNext()) {
            iArr[i] = ((Integer) it.next()).intValue();
            i++;
        }
        return iArr;
    }

    public static Object toArray(JSONArray jSONArray) {
        return toArray(jSONArray, new JsonConfig());
    }

    public static Object toArray(JSONArray jSONArray, Class cls) {
        JsonConfig jsonConfig = new JsonConfig();
        jsonConfig.setRootClass(cls);
        return toArray(jSONArray, jsonConfig);
    }

    public static Object toArray(JSONArray jSONArray, Class cls, Map map) {
        JsonConfig jsonConfig = new JsonConfig();
        jsonConfig.setRootClass(cls);
        jsonConfig.setClassMap(map);
        return toArray(jSONArray, jsonConfig);
    }

    public static Object toArray(JSONArray jSONArray, JsonConfig jsonConfig) {
        Class<?> rootClass = jsonConfig.getRootClass();
        Map classMap = jsonConfig.getClassMap();
        if (jSONArray.size() == 0) {
            if (rootClass == null) {
                rootClass = Object.class;
            }
            return Array.newInstance(rootClass, 0);
        }
        Object objNewInstance = Array.newInstance(rootClass == null ? Object.class : rootClass, getDimensions(jSONArray));
        int size = jSONArray.size();
        for (int i = 0; i < size; i++) {
            Object objMorph = jSONArray.get(i);
            if (JSONUtils.isNull(objMorph)) {
                Array.set(objNewInstance, i, null);
            } else {
                Class<?> cls = objMorph.getClass();
                if (JSONArray.class.isAssignableFrom(cls)) {
                    Array.set(objNewInstance, i, toArray((JSONArray) objMorph, rootClass, classMap));
                } else if (String.class.isAssignableFrom(cls) || Boolean.class.isAssignableFrom(cls) || Character.class.isAssignableFrom(cls) || JSONFunction.class.isAssignableFrom(cls)) {
                    if (rootClass != null && !rootClass.isAssignableFrom(cls)) {
                        objMorph = JSONUtils.getMorpherRegistry().morph(rootClass, objMorph);
                    }
                    Array.set(objNewInstance, i, objMorph);
                } else if (JSONUtils.isNumber((Class) cls)) {
                    if (rootClass != null && (Byte.class.isAssignableFrom(rootClass) || Byte.TYPE.isAssignableFrom(rootClass))) {
                        Array.set(objNewInstance, i, Byte.valueOf(String.valueOf(objMorph)));
                    } else if (rootClass != null && (Short.class.isAssignableFrom(rootClass) || Short.TYPE.isAssignableFrom(rootClass))) {
                        Array.set(objNewInstance, i, Short.valueOf(String.valueOf(objMorph)));
                    } else {
                        Array.set(objNewInstance, i, objMorph);
                    }
                } else if (rootClass != null) {
                    JsonConfig jsonConfigCopy = jsonConfig.copy();
                    jsonConfigCopy.setRootClass(rootClass);
                    jsonConfigCopy.setClassMap(classMap);
                    Array.set(objNewInstance, i, JSONObject.toBean((JSONObject) objMorph, jsonConfigCopy));
                } else {
                    Array.set(objNewInstance, i, JSONObject.toBean((JSONObject) objMorph));
                }
            }
        }
        return objNewInstance;
    }

    public static Object toArray(JSONArray jSONArray, Object obj, JsonConfig jsonConfig) {
        Class<?> cls = obj.getClass();
        if (jSONArray.size() == 0) {
            return Array.newInstance(cls, 0);
        }
        Object objNewInstance = Array.newInstance(cls == null ? Object.class : cls, getDimensions(jSONArray));
        int size = jSONArray.size();
        for (int i = 0; i < size; i++) {
            Object objMorph = jSONArray.get(i);
            if (JSONUtils.isNull(objMorph)) {
                Array.set(objNewInstance, i, null);
            } else {
                Class<?> cls2 = objMorph.getClass();
                if (JSONArray.class.isAssignableFrom(cls2)) {
                    Array.set(objNewInstance, i, toArray((JSONArray) objMorph, obj, jsonConfig));
                } else if (String.class.isAssignableFrom(cls2) || Boolean.class.isAssignableFrom(cls2) || JSONUtils.isNumber((Class) cls2) || Character.class.isAssignableFrom(cls2) || JSONFunction.class.isAssignableFrom(cls2)) {
                    if (cls != null && !cls.isAssignableFrom(cls2)) {
                        objMorph = JSONUtils.getMorpherRegistry().morph(cls, objMorph);
                    }
                    Array.set(objNewInstance, i, objMorph);
                } else {
                    try {
                        Array.set(objNewInstance, i, JSONObject.toBean((JSONObject) objMorph, jsonConfig.getNewBeanInstanceStrategy().newInstance(obj.getClass(), null), jsonConfig));
                    } catch (Exception e) {
                        throw new JSONException(e);
                    } catch (JSONException e2) {
                        throw e2;
                    }
                }
            }
        }
        return objNewInstance;
    }

    public static Collection toCollection(JSONArray jSONArray) {
        return toCollection(jSONArray, new JsonConfig());
    }

    public static Collection toCollection(JSONArray jSONArray, Class cls) {
        JsonConfig jsonConfig = new JsonConfig();
        jsonConfig.setRootClass(cls);
        return toCollection(jSONArray, jsonConfig);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static Collection toCollection(JSONArray jSONArray, JsonConfig jsonConfig) throws NestableRuntimeException {
        Collection hashSet;
        Class collectionType = jsonConfig.getCollectionType();
        if (collectionType.isInterface()) {
            if (collectionType.equals(List.class)) {
                hashSet = new ArrayList();
            } else if (collectionType.equals(Set.class)) {
                hashSet = new HashSet();
            } else {
                throw new JSONException("unknown interface: " + collectionType);
            }
        } else {
            try {
                hashSet = (Collection) collectionType.newInstance();
            } catch (IllegalAccessException e) {
                throw new JSONException(e);
            } catch (InstantiationException e2) {
                throw new JSONException(e2);
            }
        }
        Class rootClass = jsonConfig.getRootClass();
        Map classMap = jsonConfig.getClassMap();
        int size = jSONArray.size();
        for (int i = 0; i < size; i++) {
            Object obj = jSONArray.get(i);
            if (JSONUtils.isNull(obj)) {
                hashSet.add(null);
            } else {
                Class<?> cls = obj.getClass();
                if (JSONArray.class.isAssignableFrom(obj.getClass())) {
                    hashSet.add(toCollection((JSONArray) obj, jsonConfig));
                } else if (String.class.isAssignableFrom(cls) || Boolean.class.isAssignableFrom(cls) || JSONUtils.isNumber((Class) cls) || Character.class.isAssignableFrom(cls) || JSONFunction.class.isAssignableFrom(cls)) {
                    if (!obj.getClass().isAssignableFrom(cls)) {
                        throw new JSONException("can't assign value " + obj + " of type " + obj.getClass() + " to Collection of type " + cls);
                    }
                    hashSet.add(obj);
                } else if (rootClass != null) {
                    JsonConfig jsonConfigCopy = jsonConfig.copy();
                    jsonConfigCopy.setRootClass(rootClass);
                    jsonConfigCopy.setClassMap(classMap);
                    hashSet.add(JSONObject.toBean((JSONObject) obj, jsonConfigCopy));
                } else {
                    hashSet.add(JSONObject.toBean((JSONObject) obj));
                }
            }
        }
        return hashSet;
    }

    public static List toList(JSONArray jSONArray) {
        return toList(jSONArray, new JsonConfig());
    }

    public static List toList(JSONArray jSONArray, Class cls) {
        JsonConfig jsonConfig = new JsonConfig();
        jsonConfig.setRootClass(cls);
        return toList(jSONArray, jsonConfig);
    }

    public static List toList(JSONArray jSONArray, Class cls, Map map) {
        JsonConfig jsonConfig = new JsonConfig();
        jsonConfig.setRootClass(cls);
        jsonConfig.setClassMap(map);
        return toList(jSONArray, jsonConfig);
    }

    public static List toList(JSONArray jSONArray, JsonConfig jsonConfig) {
        if (jSONArray.size() == 0) {
            return new ArrayList();
        }
        Class rootClass = jsonConfig.getRootClass();
        Map classMap = jsonConfig.getClassMap();
        ArrayList arrayList = new ArrayList();
        int size = jSONArray.size();
        for (int i = 0; i < size; i++) {
            Object objMorph = jSONArray.get(i);
            if (JSONUtils.isNull(objMorph)) {
                arrayList.add(null);
            } else {
                Class<?> cls = objMorph.getClass();
                if (JSONArray.class.isAssignableFrom(cls)) {
                    arrayList.add(toList((JSONArray) objMorph, rootClass, classMap));
                } else if (String.class.isAssignableFrom(cls) || Boolean.class.isAssignableFrom(cls) || JSONUtils.isNumber((Class) cls) || Character.class.isAssignableFrom(cls) || JSONFunction.class.isAssignableFrom(cls)) {
                    if (rootClass != null && !rootClass.isAssignableFrom(cls)) {
                        objMorph = JSONUtils.getMorpherRegistry().morph(rootClass, objMorph);
                    }
                    arrayList.add(objMorph);
                } else if (rootClass != null) {
                    JsonConfig jsonConfigCopy = jsonConfig.copy();
                    jsonConfigCopy.setRootClass(rootClass);
                    jsonConfigCopy.setClassMap(classMap);
                    arrayList.add(JSONObject.toBean((JSONObject) objMorph, jsonConfigCopy));
                } else {
                    arrayList.add(JSONObject.toBean((JSONObject) objMorph));
                }
            }
        }
        return arrayList;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static List toList(JSONArray jSONArray, Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        if (jSONArray.size() == 0 || obj == null) {
            return new ArrayList();
        }
        ArrayList arrayList = new ArrayList();
        int size = jSONArray.size();
        for (int i = 0; i < size; i++) {
            Object obj2 = jSONArray.get(i);
            if (JSONUtils.isNull(obj2)) {
                arrayList.add(null);
            } else {
                Class<?> cls = obj2.getClass();
                if (JSONArray.class.isAssignableFrom(cls)) {
                    arrayList.add(toList((JSONArray) obj2, obj, jsonConfig));
                } else if (String.class.isAssignableFrom(cls) || Boolean.class.isAssignableFrom(cls) || JSONUtils.isNumber((Class) cls) || Character.class.isAssignableFrom(cls) || JSONFunction.class.isAssignableFrom(cls)) {
                    arrayList.add(obj2);
                } else {
                    try {
                        arrayList.add(JSONObject.toBean((JSONObject) obj2, jsonConfig.getNewBeanInstanceStrategy().newInstance(obj.getClass(), null), jsonConfig));
                    } catch (Exception e) {
                        throw new JSONException(e);
                    } catch (JSONException e2) {
                        throw e2;
                    }
                }
            }
        }
        return arrayList;
    }

    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r3v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONArray _fromArray(boolean[] zArr, JsonConfig jsonConfig) {
        if (!addInstance(zArr)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsArray(zArr);
            } catch (RuntimeException e) {
                removeInstance(zArr);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(zArr);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireArrayStartEvent(jsonConfig);
        JSONArray jSONArray = new JSONArray();
        for (int i = 0; i < zArr.length; i++) {
            Boolean bool = zArr[i] ? Boolean.TRUE : Boolean.FALSE;
            jSONArray.addValue(bool, jsonConfig);
            fireElementAddedEvent(i, bool, jsonConfig);
        }
        removeInstance(zArr);
        fireArrayEndEvent(jsonConfig);
        return jSONArray;
    }

    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r4v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONArray _fromArray(byte[] bArr, JsonConfig jsonConfig) {
        if (!addInstance(bArr)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsArray(bArr);
            } catch (RuntimeException e) {
                removeInstance(bArr);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(bArr);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireArrayStartEvent(jsonConfig);
        JSONArray jSONArray = new JSONArray();
        for (int i = 0; i < bArr.length; i++) {
            Number numberTransformNumber = JSONUtils.transformNumber(new Byte(bArr[i]));
            jSONArray.addValue(numberTransformNumber, jsonConfig);
            fireElementAddedEvent(i, numberTransformNumber, jsonConfig);
        }
        removeInstance(bArr);
        fireArrayEndEvent(jsonConfig);
        return jSONArray;
    }

    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r4v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONArray _fromArray(char[] cArr, JsonConfig jsonConfig) {
        if (!addInstance(cArr)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsArray(cArr);
            } catch (RuntimeException e) {
                removeInstance(cArr);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(cArr);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireArrayStartEvent(jsonConfig);
        JSONArray jSONArray = new JSONArray();
        for (int i = 0; i < cArr.length; i++) {
            Character ch = new Character(cArr[i]);
            jSONArray.addValue(ch, jsonConfig);
            fireElementAddedEvent(i, ch, jsonConfig);
        }
        removeInstance(cArr);
        fireArrayEndEvent(jsonConfig);
        return jSONArray;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r0v5, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r5v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONArray _fromArray(double[] dArr, JsonConfig jsonConfig) throws NestableRuntimeException {
        if (!addInstance(dArr)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsArray(dArr);
            } catch (RuntimeException e) {
                removeInstance(dArr);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(dArr);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireArrayStartEvent(jsonConfig);
        JSONArray jSONArray = new JSONArray();
        for (int i = 0; i < dArr.length; i++) {
            try {
                Double d = new Double(dArr[i]);
                JSONUtils.testValidity(d);
                jSONArray.addValue(d, jsonConfig);
                fireElementAddedEvent(i, d, jsonConfig);
            } catch (JSONException e3) {
                removeInstance(dArr);
                fireErrorEvent(e3, jsonConfig);
                throw e3;
            }
        }
        removeInstance(dArr);
        fireArrayEndEvent(jsonConfig);
        return jSONArray;
    }

    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r0v5, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r3v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONArray _fromArray(Enum r3, JsonConfig jsonConfig) {
        if (!addInstance(r3)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsArray(r3);
            } catch (RuntimeException e) {
                removeInstance(r3);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(r3);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireArrayStartEvent(jsonConfig);
        JSONArray jSONArray = new JSONArray();
        if (r3 != null) {
            jSONArray.addValue(r3, jsonConfig);
            fireElementAddedEvent(0, jSONArray.get(0), jsonConfig);
            removeInstance(r3);
            fireArrayEndEvent(jsonConfig);
            return jSONArray;
        }
        ?? jSONException2 = new JSONException("enum value is null");
        removeInstance(r3);
        fireErrorEvent(jSONException2, jsonConfig);
        throw jSONException2;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r0v5, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r4v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONArray _fromArray(float[] fArr, JsonConfig jsonConfig) throws NestableRuntimeException {
        if (!addInstance(fArr)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsArray(fArr);
            } catch (RuntimeException e) {
                removeInstance(fArr);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(fArr);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireArrayStartEvent(jsonConfig);
        JSONArray jSONArray = new JSONArray();
        for (int i = 0; i < fArr.length; i++) {
            try {
                Float f = new Float(fArr[i]);
                JSONUtils.testValidity(f);
                jSONArray.addValue(f, jsonConfig);
                fireElementAddedEvent(i, f, jsonConfig);
            } catch (JSONException e3) {
                removeInstance(fArr);
                fireErrorEvent(e3, jsonConfig);
                throw e3;
            }
        }
        removeInstance(fArr);
        fireArrayEndEvent(jsonConfig);
        return jSONArray;
    }

    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r4v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONArray _fromArray(int[] iArr, JsonConfig jsonConfig) {
        if (!addInstance(iArr)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsArray(iArr);
            } catch (RuntimeException e) {
                removeInstance(iArr);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(iArr);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireArrayStartEvent(jsonConfig);
        JSONArray jSONArray = new JSONArray();
        for (int i = 0; i < iArr.length; i++) {
            Integer num = new Integer(iArr[i]);
            jSONArray.addValue(num, jsonConfig);
            fireElementAddedEvent(i, num, jsonConfig);
        }
        removeInstance(iArr);
        fireArrayEndEvent(jsonConfig);
        return jSONArray;
    }

    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r5v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONArray _fromArray(long[] jArr, JsonConfig jsonConfig) {
        if (!addInstance(jArr)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsArray(jArr);
            } catch (RuntimeException e) {
                removeInstance(jArr);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(jArr);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireArrayStartEvent(jsonConfig);
        JSONArray jSONArray = new JSONArray();
        for (int i = 0; i < jArr.length; i++) {
            Number numberTransformNumber = JSONUtils.transformNumber(new Long(jArr[i]));
            jSONArray.addValue(numberTransformNumber, jsonConfig);
            fireElementAddedEvent(i, numberTransformNumber, jsonConfig);
        }
        removeInstance(jArr);
        fireArrayEndEvent(jsonConfig);
        return jSONArray;
    }

    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r0v5, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r3v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r3v5, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONArray _fromArray(Object[] objArr, JsonConfig jsonConfig) {
        if (!addInstance(objArr)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsArray(objArr);
            } catch (RuntimeException e) {
                removeInstance(objArr);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(objArr);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireArrayStartEvent(jsonConfig);
        JSONArray jSONArray = new JSONArray();
        for (int i = 0; i < objArr.length; i++) {
            try {
                jSONArray.addValue(objArr[i], jsonConfig);
                fireElementAddedEvent(i, jSONArray.get(i), jsonConfig);
            } catch (RuntimeException e3) {
                removeInstance(objArr);
                ?? jSONException2 = new JSONException(e3);
                fireErrorEvent(jSONException2, jsonConfig);
                throw jSONException2;
            } catch (JSONException e4) {
                removeInstance(objArr);
                fireErrorEvent(e4, jsonConfig);
                throw e4;
            }
        }
        removeInstance(objArr);
        fireArrayEndEvent(jsonConfig);
        return jSONArray;
    }

    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r4v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONArray _fromArray(short[] sArr, JsonConfig jsonConfig) {
        if (!addInstance(sArr)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsArray(sArr);
            } catch (RuntimeException e) {
                removeInstance(sArr);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(sArr);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireArrayStartEvent(jsonConfig);
        JSONArray jSONArray = new JSONArray();
        for (int i = 0; i < sArr.length; i++) {
            Number numberTransformNumber = JSONUtils.transformNumber(new Short(sArr[i]));
            jSONArray.addValue(numberTransformNumber, jsonConfig);
            fireElementAddedEvent(i, numberTransformNumber, jsonConfig);
        }
        removeInstance(sArr);
        fireArrayEndEvent(jsonConfig);
        return jSONArray;
    }

    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r0v5, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r5v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r5v5, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONArray _fromCollection(Collection collection, JsonConfig jsonConfig) {
        if (!addInstance(collection)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsArray(collection);
            } catch (RuntimeException e) {
                removeInstance(collection);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(collection);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireArrayStartEvent(jsonConfig);
        JSONArray jSONArray = new JSONArray();
        try {
            Iterator it = collection.iterator();
            int i = 0;
            while (it.hasNext()) {
                jSONArray.addValue(it.next(), jsonConfig);
                int i2 = i + 1;
                fireElementAddedEvent(i, jSONArray.get(i), jsonConfig);
                i = i2;
            }
            removeInstance(collection);
            fireArrayEndEvent(jsonConfig);
            return jSONArray;
        } catch (RuntimeException e3) {
            removeInstance(collection);
            ?? jSONException2 = new JSONException(e3);
            fireErrorEvent(jSONException2, jsonConfig);
            throw jSONException2;
        } catch (JSONException e4) {
            removeInstance(collection);
            fireErrorEvent(e4, jsonConfig);
            throw e4;
        }
    }

    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r5v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONArray _fromJSONArray(JSONArray jSONArray, JsonConfig jsonConfig) {
        if (!addInstance(jSONArray)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsArray(jSONArray);
            } catch (RuntimeException e) {
                removeInstance(jSONArray);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(jSONArray);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireArrayStartEvent(jsonConfig);
        JSONArray jSONArray2 = new JSONArray();
        int i = 0;
        for (Object obj : jSONArray) {
            jSONArray2.addValue(obj, jsonConfig);
            fireElementAddedEvent(i, obj, jsonConfig);
            i++;
        }
        removeInstance(jSONArray);
        fireArrayEndEvent(jsonConfig);
        return jSONArray2;
    }

    private static JSONArray _fromJSONString(JSONString jSONString, JsonConfig jsonConfig) {
        return _fromJSONTokener(new JSONTokener(jSONString.toJSONString()), jsonConfig);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    /* JADX WARN: Type inference failed for: r12v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONArray _fromJSONTokener(JSONTokener jSONTokener, JsonConfig jsonConfig) throws NestableRuntimeException {
        int i;
        JSONArray jSONArray = new JSONArray();
        try {
            if (jSONTokener.nextClean() != '[') {
                throw jSONTokener.syntaxError("A JSONArray text must start with '['");
            }
            fireArrayStartEvent(jsonConfig);
            if (jSONTokener.nextClean() == ']') {
                fireArrayEndEvent(jsonConfig);
                return jSONArray;
            }
            jSONTokener.back();
            int i2 = 0;
            while (true) {
                if (jSONTokener.nextClean() == ',') {
                    jSONTokener.back();
                    jSONArray.elements.add(JSONNull.getInstance());
                    i = i2 + 1;
                    fireElementAddedEvent(i2, jSONArray.get(i2), jsonConfig);
                } else {
                    jSONTokener.back();
                    Object objNextValue = jSONTokener.nextValue(jsonConfig);
                    if (!JSONUtils.isFunctionHeader(objNextValue)) {
                        if ((objNextValue instanceof String) && JSONUtils.mayBeJSON((String) objNextValue)) {
                            jSONArray.addValue(JSONUtils.DOUBLE_QUOTE + objNextValue + JSONUtils.DOUBLE_QUOTE, jsonConfig);
                        } else {
                            jSONArray.addValue(objNextValue, jsonConfig);
                        }
                        i = i2 + 1;
                        fireElementAddedEvent(i2, jSONArray.get(i2), jsonConfig);
                    } else {
                        String functionParams = JSONUtils.getFunctionParams((String) objNextValue);
                        StringBuffer stringBuffer = new StringBuffer();
                        int i3 = 0;
                        do {
                            char next = jSONTokener.next();
                            if (next == 0) {
                                break;
                            }
                            if (next == '{') {
                                i3++;
                            }
                            if (next == '}') {
                                i3--;
                            }
                            stringBuffer.append(next);
                        } while (i3 != 0);
                        if (i3 != 0) {
                            throw jSONTokener.syntaxError("Unbalanced '{' or '}' on prop: " + objNextValue);
                        }
                        String string = stringBuffer.toString();
                        jSONArray.addValue(new JSONFunction(functionParams != null ? StringUtils.split(functionParams, ",") : null, string.substring(1, string.length() - 1).trim()), jsonConfig);
                        i = i2 + 1;
                        fireElementAddedEvent(i2, jSONArray.get(i2), jsonConfig);
                    }
                }
                i2 = i;
                char cNextClean = jSONTokener.nextClean();
                if (cNextClean != ',' && cNextClean != ';') {
                    if (cNextClean == ']') {
                        fireArrayEndEvent(jsonConfig);
                        return jSONArray;
                    }
                    throw jSONTokener.syntaxError("Expected a ',' or ']'");
                }
                if (jSONTokener.nextClean() == ']') {
                    fireArrayEndEvent(jsonConfig);
                    return jSONArray;
                }
                jSONTokener.back();
            }
        } catch (JSONException e) {
            fireErrorEvent(e, jsonConfig);
            throw e;
        }
    }

    private static JSONArray _fromString(String str, JsonConfig jsonConfig) {
        return _fromJSONTokener(new JSONTokener(str), jsonConfig);
    }

    private static void processArrayDimensions(JSONArray jSONArray, List list, int i) {
        if (list.size() <= i) {
            list.add(new Integer(jSONArray.size()));
        } else {
            if (jSONArray.size() > ((Integer) list.get(i)).intValue()) {
                list.set(i, new Integer(jSONArray.size()));
            }
        }
        for (Object obj : jSONArray) {
            if (obj instanceof JSONArray) {
                processArrayDimensions((JSONArray) obj, list, i + 1);
            }
        }
    }

    @Override // java.util.List
    public void add(int i, Object obj) {
        add(i, obj, new JsonConfig());
    }

    public void add(int i, Object obj, JsonConfig jsonConfig) {
        this.elements.add(i, processValue(obj, jsonConfig));
    }

    @Override // java.util.List, java.util.Collection
    public boolean add(Object obj) {
        return add(obj, new JsonConfig());
    }

    public boolean add(Object obj, JsonConfig jsonConfig) {
        element(obj, jsonConfig);
        return true;
    }

    @Override // java.util.List, java.util.Collection
    public boolean addAll(Collection collection) {
        return addAll(collection, new JsonConfig());
    }

    public boolean addAll(Collection collection, JsonConfig jsonConfig) {
        if (collection == null || collection.size() == 0) {
            return false;
        }
        Iterator it = collection.iterator();
        while (it.hasNext()) {
            element(it.next(), jsonConfig);
        }
        return true;
    }

    @Override // java.util.List
    public boolean addAll(int i, Collection collection) {
        return addAll(i, collection, new JsonConfig());
    }

    public boolean addAll(int i, Collection collection, JsonConfig jsonConfig) {
        int i2 = 0;
        if (collection == null || collection.size() == 0) {
            return false;
        }
        Iterator it = collection.iterator();
        while (it.hasNext()) {
            this.elements.add(i2 + i, processValue(it.next(), jsonConfig));
            i2++;
        }
        return true;
    }

    @Override // java.util.List, java.util.Collection
    public void clear() {
        this.elements.clear();
    }

    @Override // java.lang.Comparable
    public int compareTo(Object obj) {
        JSONArray jSONArray;
        int size;
        int size2;
        if (obj == null || !(obj instanceof JSONArray) || (size = size()) < (size2 = (jSONArray = (JSONArray) obj).size())) {
            return -1;
        }
        if (size > size2) {
            return 1;
        }
        return equals(jSONArray) ? 0 : -1;
    }

    @Override // java.util.List, java.util.Collection
    public boolean contains(Object obj) {
        return contains(obj, new JsonConfig());
    }

    public boolean contains(Object obj, JsonConfig jsonConfig) {
        return this.elements.contains(processValue(obj, jsonConfig));
    }

    @Override // java.util.List, java.util.Collection
    public boolean containsAll(Collection collection) {
        return containsAll(collection, new JsonConfig());
    }

    public boolean containsAll(Collection collection, JsonConfig jsonConfig) {
        return this.elements.containsAll(fromObject(collection, jsonConfig));
    }

    public JSONArray discard(int i) {
        this.elements.remove(i);
        return this;
    }

    public JSONArray discard(Object obj) {
        this.elements.remove(obj);
        return this;
    }

    public JSONArray element(boolean z) {
        return element(z ? Boolean.TRUE : Boolean.FALSE);
    }

    public JSONArray element(Collection collection) {
        return element(collection, new JsonConfig());
    }

    public JSONArray element(Collection collection, JsonConfig jsonConfig) {
        if (collection instanceof JSONArray) {
            this.elements.add(collection);
            return this;
        }
        return element((Collection) _fromCollection(collection, jsonConfig));
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONArray element(double d) throws NestableRuntimeException {
        Double d2 = new Double(d);
        JSONUtils.testValidity(d2);
        return element(d2);
    }

    public JSONArray element(int i) {
        return element(new Integer(i));
    }

    public JSONArray element(int i, boolean z) {
        return element(i, z ? Boolean.TRUE : Boolean.FALSE);
    }

    public JSONArray element(int i, Collection collection) {
        return element(i, collection, new JsonConfig());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONArray element(int i, Collection collection, JsonConfig jsonConfig) throws NestableRuntimeException {
        if (!(collection instanceof JSONArray)) {
            return element(i, (Collection) _fromCollection(collection, jsonConfig));
        }
        if (i < 0) {
            throw new JSONException("JSONArray[" + i + "] not found.");
        }
        if (i < size()) {
            this.elements.set(i, collection);
        } else {
            while (i != size()) {
                element(JSONNull.getInstance());
            }
            element(collection, jsonConfig);
        }
        return this;
    }

    public JSONArray element(int i, double d) {
        return element(i, new Double(d));
    }

    public JSONArray element(int i, int i2) {
        return element(i, new Integer(i2));
    }

    public JSONArray element(int i, long j) {
        return element(i, new Long(j));
    }

    public JSONArray element(int i, Map map) {
        return element(i, map, new JsonConfig());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONArray element(int i, Map map, JsonConfig jsonConfig) throws NestableRuntimeException {
        if (!(map instanceof JSONObject)) {
            return element(i, (Map) JSONObject.fromObject(map, jsonConfig));
        }
        if (i < 0) {
            throw new JSONException("JSONArray[" + i + "] not found.");
        }
        if (i < size()) {
            this.elements.set(i, map);
        } else {
            while (i != size()) {
                element(JSONNull.getInstance());
            }
            element(map, jsonConfig);
        }
        return this;
    }

    public JSONArray element(int i, Object obj) {
        return element(i, obj, new JsonConfig());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONArray element(int i, Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        JSONUtils.testValidity(obj);
        if (i < 0) {
            throw new JSONException("JSONArray[" + i + "] not found.");
        }
        if (i < size()) {
            this.elements.set(i, processValue(obj, jsonConfig));
        } else {
            while (i != size()) {
                element(JSONNull.getInstance());
            }
            element(obj, jsonConfig);
        }
        return this;
    }

    public JSONArray element(int i, String str) {
        return element(i, str, new JsonConfig());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONArray element(int i, String str, JsonConfig jsonConfig) throws NestableRuntimeException {
        if (i < 0) {
            throw new JSONException("JSONArray[" + i + "] not found.");
        }
        if (i >= size()) {
            while (i != size()) {
                element(JSONNull.getInstance());
            }
            element(str, jsonConfig);
        } else if (str == null) {
            this.elements.set(i, "");
        } else if (JSONUtils.mayBeJSON(str)) {
            try {
                this.elements.set(i, JSONSerializer.toJSON((Object) str, jsonConfig));
            } catch (JSONException unused) {
                this.elements.set(i, JSONUtils.stripQuotes(str));
            }
        } else {
            this.elements.set(i, JSONUtils.stripQuotes(str));
        }
        return this;
    }

    public JSONArray element(JSONNull jSONNull) {
        this.elements.add(jSONNull);
        return this;
    }

    public JSONArray element(JSONObject jSONObject) {
        this.elements.add(jSONObject);
        return this;
    }

    public JSONArray element(long j) {
        return element(JSONUtils.transformNumber(new Long(j)));
    }

    public JSONArray element(Map map) {
        return element(map, new JsonConfig());
    }

    public JSONArray element(Map map, JsonConfig jsonConfig) {
        if (map instanceof JSONObject) {
            this.elements.add(map);
            return this;
        }
        return element(JSONObject.fromObject(map, jsonConfig));
    }

    public JSONArray element(Object obj) {
        return element(obj, new JsonConfig());
    }

    public JSONArray element(Object obj, JsonConfig jsonConfig) {
        return addValue(obj, jsonConfig);
    }

    public JSONArray element(String str) {
        return element(str, new JsonConfig());
    }

    public JSONArray element(String str, JsonConfig jsonConfig) {
        if (str == null) {
            this.elements.add("");
        } else if (JSONUtils.hasQuotes(str)) {
            this.elements.add(str);
        } else if (JSONNull.getInstance().equals(str)) {
            this.elements.add(JSONNull.getInstance());
        } else if (JSONUtils.isJsonKeyword(str, jsonConfig)) {
            if (jsonConfig.isJavascriptCompliant() && AdError.UNDEFINED_DOMAIN.equals(str)) {
                this.elements.add(JSONNull.getInstance());
            } else {
                this.elements.add(str);
            }
        } else if (JSONUtils.mayBeJSON(str)) {
            try {
                this.elements.add(JSONSerializer.toJSON((Object) str, jsonConfig));
            } catch (JSONException unused) {
                this.elements.add(str);
            }
        } else {
            this.elements.add(str);
        }
        return this;
    }

    @Override // java.util.List, java.util.Collection
    public boolean equals(Object obj) {
        if (obj == this) {
            return true;
        }
        if (obj == null || !(obj instanceof JSONArray)) {
            return false;
        }
        JSONArray jSONArray = (JSONArray) obj;
        if (jSONArray.size() != size()) {
            return false;
        }
        int size = size();
        for (int i = 0; i < size; i++) {
            Object obj2 = get(i);
            Object obj3 = jSONArray.get(i);
            if (JSONNull.getInstance().equals(obj2)) {
                if (!JSONNull.getInstance().equals(obj3)) {
                    return false;
                }
            } else {
                if (JSONNull.getInstance().equals(obj3)) {
                    return false;
                }
                boolean z = obj2 instanceof JSONArray;
                if (z && (obj3 instanceof JSONArray)) {
                    if (!((JSONArray) obj3).equals((JSONArray) obj2)) {
                        return false;
                    }
                } else {
                    boolean z2 = obj2 instanceof String;
                    if (z2 && (obj3 instanceof JSONFunction)) {
                        if (!obj2.equals(String.valueOf(obj3))) {
                            return false;
                        }
                    } else {
                        boolean z3 = obj2 instanceof JSONFunction;
                        if (z3 && (obj3 instanceof String)) {
                            if (!obj3.equals(String.valueOf(obj2))) {
                                return false;
                            }
                        } else if ((obj2 instanceof JSONObject) && (obj3 instanceof JSONObject)) {
                            if (!obj2.equals(obj3)) {
                                return false;
                            }
                        } else if (z && (obj3 instanceof JSONArray)) {
                            if (!obj2.equals(obj3)) {
                                return false;
                            }
                        } else if (z3 && (obj3 instanceof JSONFunction)) {
                            if (!obj2.equals(obj3)) {
                                return false;
                            }
                        } else if (z2) {
                            if (!obj2.equals(String.valueOf(obj3))) {
                                return false;
                            }
                        } else if (obj3 instanceof String) {
                            if (!obj3.equals(String.valueOf(obj2))) {
                                return false;
                            }
                        } else {
                            IdentityObjectMorpher morpherFor = JSONUtils.getMorpherRegistry().getMorpherFor(obj2.getClass());
                            IdentityObjectMorpher morpherFor2 = JSONUtils.getMorpherRegistry().getMorpherFor(obj3.getClass());
                            if (morpherFor != null && morpherFor != IdentityObjectMorpher.getInstance()) {
                                if (!obj2.equals(JSONUtils.getMorpherRegistry().morph(obj2.getClass(), obj3))) {
                                    return false;
                                }
                            } else if (morpherFor2 != null && morpherFor2 != IdentityObjectMorpher.getInstance()) {
                                if (!JSONUtils.getMorpherRegistry().morph(obj2.getClass(), obj2).equals(obj3)) {
                                    return false;
                                }
                            } else if (!obj2.equals(obj3)) {
                                return false;
                            }
                        }
                    }
                }
            }
        }
        return true;
    }

    @Override // java.util.List
    public Object get(int i) {
        return this.elements.get(i);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public boolean getBoolean(int i) throws NestableRuntimeException {
        Object obj = get(i);
        if (obj != null) {
            if (obj.equals(Boolean.FALSE)) {
                return false;
            }
            boolean z = obj instanceof String;
            if (z && ((String) obj).equalsIgnoreCase("false")) {
                return false;
            }
            if (obj.equals(Boolean.TRUE)) {
                return true;
            }
            if (z && ((String) obj).equalsIgnoreCase("true")) {
                return true;
            }
        }
        throw new JSONException("JSONArray[" + i + "] is not a Boolean.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public double getDouble(int i) throws NestableRuntimeException {
        Object obj = get(i);
        if (obj != null) {
            try {
                return obj instanceof Number ? ((Number) obj).doubleValue() : Double.parseDouble((String) obj);
            } catch (Exception unused) {
                throw new JSONException("JSONArray[" + i + "] is not a number.");
            }
        }
        throw new JSONException("JSONArray[" + i + "] is not a number.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public int getInt(int i) throws NestableRuntimeException {
        Object obj = get(i);
        if (obj != null) {
            return obj instanceof Number ? ((Number) obj).intValue() : (int) getDouble(i);
        }
        throw new JSONException("JSONArray[" + i + "] is not a number.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONArray getJSONArray(int i) throws NestableRuntimeException {
        Object obj = get(i);
        if (obj != null && (obj instanceof JSONArray)) {
            return (JSONArray) obj;
        }
        throw new JSONException("JSONArray[" + i + "] is not a JSONArray.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONObject getJSONObject(int i) throws NestableRuntimeException {
        Object obj = get(i);
        if (JSONNull.getInstance().equals(obj)) {
            return new JSONObject(true);
        }
        if (obj instanceof JSONObject) {
            return (JSONObject) obj;
        }
        throw new JSONException("JSONArray[" + i + "] is not a JSONObject.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public long getLong(int i) throws NestableRuntimeException {
        Object obj = get(i);
        if (obj != null) {
            return obj instanceof Number ? ((Number) obj).longValue() : (long) getDouble(i);
        }
        throw new JSONException("JSONArray[" + i + "] is not a number.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public String getString(int i) throws NestableRuntimeException {
        Object obj = get(i);
        if (obj != null) {
            return obj.toString();
        }
        throw new JSONException("JSONArray[" + i + "] not found.");
    }

    @Override // java.util.List, java.util.Collection
    public int hashCode() {
        Iterator it = this.elements.iterator();
        int iHashCode = 29;
        while (it.hasNext()) {
            iHashCode += JSONUtils.hashCode(it.next());
        }
        return iHashCode;
    }

    @Override // java.util.List
    public int indexOf(Object obj) {
        return this.elements.indexOf(obj);
    }

    @Override // net.sf.json.JSON, java.util.List, java.util.Collection
    public boolean isEmpty() {
        return this.elements.isEmpty();
    }

    public boolean isExpandElements() {
        return this.expandElements;
    }

    @Override // java.util.List, java.util.Collection, java.lang.Iterable
    public Iterator iterator() {
        return new JSONArrayListIterator();
    }

    public String join(String str) {
        return join(str, false);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public String join(String str, boolean z) throws NestableRuntimeException {
        int size = size();
        StringBuffer stringBuffer = new StringBuffer();
        for (int i = 0; i < size; i++) {
            if (i > 0) {
                stringBuffer.append(str);
            }
            String strValueToString = JSONUtils.valueToString(this.elements.get(i));
            if (z) {
                strValueToString = JSONUtils.stripQuotes(strValueToString);
            }
            stringBuffer.append(strValueToString);
        }
        return stringBuffer.toString();
    }

    @Override // java.util.List
    public int lastIndexOf(Object obj) {
        return this.elements.lastIndexOf(obj);
    }

    @Override // java.util.List
    public ListIterator listIterator() {
        return listIterator(0);
    }

    @Override // java.util.List
    public ListIterator listIterator(int i) {
        if (i < 0 || i > size()) {
            throw new IndexOutOfBoundsException("Index: " + i);
        }
        return new JSONArrayListIterator(i);
    }

    public Object opt(int i) {
        if (i < 0 || i >= size()) {
            return null;
        }
        return this.elements.get(i);
    }

    public boolean optBoolean(int i) {
        return optBoolean(i, false);
    }

    public boolean optBoolean(int i, boolean z) {
        try {
            return getBoolean(i);
        } catch (Exception unused) {
            return z;
        }
    }

    public double optDouble(int i) {
        return optDouble(i, Double.NaN);
    }

    public double optDouble(int i, double d) {
        try {
            return getDouble(i);
        } catch (Exception unused) {
            return d;
        }
    }

    public int optInt(int i) {
        return optInt(i, 0);
    }

    public int optInt(int i, int i2) {
        try {
            return getInt(i);
        } catch (Exception unused) {
            return i2;
        }
    }

    public JSONArray optJSONArray(int i) {
        Object objOpt = opt(i);
        if (objOpt instanceof JSONArray) {
            return (JSONArray) objOpt;
        }
        return null;
    }

    public JSONObject optJSONObject(int i) {
        Object objOpt = opt(i);
        if (objOpt instanceof JSONObject) {
            return (JSONObject) objOpt;
        }
        return null;
    }

    public long optLong(int i) {
        return optLong(i, 0L);
    }

    public long optLong(int i, long j) {
        try {
            return getLong(i);
        } catch (Exception unused) {
            return j;
        }
    }

    public String optString(int i) {
        return optString(i, "");
    }

    public String optString(int i, String str) {
        Object objOpt = opt(i);
        return objOpt != null ? objOpt.toString() : str;
    }

    @Override // java.util.List
    public Object remove(int i) {
        return this.elements.remove(i);
    }

    @Override // java.util.List, java.util.Collection
    public boolean remove(Object obj) {
        return this.elements.remove(obj);
    }

    @Override // java.util.List, java.util.Collection
    public boolean removeAll(Collection collection) {
        return removeAll(collection, new JsonConfig());
    }

    public boolean removeAll(Collection collection, JsonConfig jsonConfig) {
        return this.elements.removeAll(fromObject(collection, jsonConfig));
    }

    @Override // java.util.List, java.util.Collection
    public boolean retainAll(Collection collection) {
        return retainAll(collection, new JsonConfig());
    }

    public boolean retainAll(Collection collection, JsonConfig jsonConfig) {
        return this.elements.retainAll(fromObject(collection, jsonConfig));
    }

    @Override // java.util.List
    public Object set(int i, Object obj) {
        return set(i, obj, new JsonConfig());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public Object set(int i, Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        Object obj2 = get(i);
        element(i, obj, jsonConfig);
        return obj2;
    }

    public void setExpandElements(boolean z) {
        this.expandElements = z;
    }

    @Override // net.sf.json.JSON, java.util.List, java.util.Collection
    public int size() {
        return this.elements.size();
    }

    @Override // java.util.List
    public List subList(int i, int i2) {
        return this.elements.subList(i, i2);
    }

    @Override // java.util.List, java.util.Collection
    public Object[] toArray() {
        return this.elements.toArray();
    }

    @Override // java.util.List, java.util.Collection
    public Object[] toArray(Object[] objArr) {
        return this.elements.toArray(objArr);
    }

    public JSONObject toJSONObject(JSONArray jSONArray) {
        if (jSONArray == null || jSONArray.size() == 0 || size() == 0) {
            return null;
        }
        JSONObject jSONObject = new JSONObject();
        for (int i = 0; i < jSONArray.size(); i++) {
            jSONObject.element(jSONArray.getString(i), opt(i));
        }
        return jSONObject;
    }

    public String toString() {
        try {
            return "[" + join(",") + ']';
        } catch (Exception unused) {
            return null;
        }
    }

    @Override // net.sf.json.JSON
    public String toString(int i) {
        if (i == 0) {
            return toString();
        }
        return toString(i, 0);
    }

    @Override // net.sf.json.JSON
    public String toString(int i, int i2) {
        int size = size();
        if (size == 0) {
            return HttpUrl.PATH_SEGMENT_ENCODE_SET_URI;
        }
        if (i == 0) {
            return toString();
        }
        StringBuffer stringBuffer = new StringBuffer("[");
        if (size == 1) {
            stringBuffer.append(JSONUtils.valueToString(this.elements.get(0), i, i2));
        } else {
            int i3 = i2 + i;
            stringBuffer.append('\n');
            for (int i4 = 0; i4 < size; i4++) {
                if (i4 > 0) {
                    stringBuffer.append(",\n");
                }
                for (int i5 = 0; i5 < i3; i5++) {
                    stringBuffer.append(' ');
                }
                stringBuffer.append(JSONUtils.valueToString(this.elements.get(i4), i, i3));
            }
            stringBuffer.append('\n');
            for (int i6 = 0; i6 < i2; i6++) {
                stringBuffer.append(' ');
            }
            for (int i7 = 0; i7 < i2; i7++) {
                stringBuffer.insert(0, ' ');
            }
        }
        stringBuffer.append(']');
        return stringBuffer.toString();
    }

    @Override // net.sf.json.JSON
    public Writer write(Writer writer) {
        try {
            int size = size();
            writer.write(91);
            int i = 0;
            boolean z = false;
            while (i < size) {
                if (z) {
                    writer.write(44);
                }
                Object obj = this.elements.get(i);
                if (obj instanceof JSONObject) {
                    ((JSONObject) obj).write(writer);
                } else if (obj instanceof JSONArray) {
                    ((JSONArray) obj).write(writer);
                } else {
                    writer.write(JSONUtils.valueToString(obj));
                }
                i++;
                z = true;
            }
            writer.write(93);
            return writer;
        } catch (IOException e) {
            throw new JSONException(e);
        }
    }

    protected JSONArray addString(String str) {
        if (str != null) {
            this.elements.add(str);
        }
        return this;
    }

    private JSONArray _addValue(Object obj, JsonConfig jsonConfig) {
        this.elements.add(obj);
        return this;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    @Override // net.sf.json.AbstractJSON
    protected Object _processValue(Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        if (obj instanceof JSONTokener) {
            return _fromJSONTokener((JSONTokener) obj, jsonConfig);
        }
        if (obj != null && Enum.class.isAssignableFrom(obj.getClass())) {
            return ((Enum) obj).name();
        }
        if ((obj instanceof Annotation) || (obj != null && obj.getClass().isAnnotation())) {
            throw new JSONException("Unsupported type");
        }
        return super._processValue(obj, jsonConfig);
    }

    private JSONArray addValue(Object obj, JsonConfig jsonConfig) {
        return _addValue(processValue(obj, jsonConfig), jsonConfig);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private Object processValue(Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        JsonValueProcessor jsonValueProcessorFindJsonValueProcessor;
        if (obj != null && (jsonValueProcessorFindJsonValueProcessor = jsonConfig.findJsonValueProcessor(obj.getClass())) != null) {
            obj = jsonValueProcessorFindJsonValueProcessor.processArrayValue(obj, jsonConfig);
            if (!JsonVerifier.isValidJsonValue(obj)) {
                throw new JSONException("Value is not a valid JSON value. " + obj);
            }
        }
        return _processValue(obj, jsonConfig);
    }

    private class JSONArrayListIterator implements ListIterator {
        int currentIndex;
        int lastIndex;

        JSONArrayListIterator() {
            this.currentIndex = 0;
            this.lastIndex = -1;
        }

        JSONArrayListIterator(int i) {
            this.lastIndex = -1;
            this.currentIndex = i;
        }

        @Override // java.util.ListIterator, java.util.Iterator
        public boolean hasNext() {
            return this.currentIndex != JSONArray.this.size();
        }

        @Override // java.util.ListIterator, java.util.Iterator
        public Object next() {
            try {
                Object obj = JSONArray.this.get(this.currentIndex);
                int i = this.currentIndex;
                this.currentIndex = i + 1;
                this.lastIndex = i;
                return obj;
            } catch (IndexOutOfBoundsException unused) {
                throw new NoSuchElementException();
            }
        }

        @Override // java.util.ListIterator, java.util.Iterator
        public void remove() {
            int i = this.lastIndex;
            if (i == -1) {
                throw new IllegalStateException();
            }
            try {
                JSONArray.this.remove(i);
                int i2 = this.lastIndex;
                int i3 = this.currentIndex;
                if (i2 < i3) {
                    this.currentIndex = i3 - 1;
                }
                this.lastIndex = -1;
            } catch (IndexOutOfBoundsException unused) {
                throw new ConcurrentModificationException();
            }
        }

        @Override // java.util.ListIterator
        public boolean hasPrevious() {
            return this.currentIndex != 0;
        }

        @Override // java.util.ListIterator
        public Object previous() {
            try {
                int i = this.currentIndex - 1;
                Object obj = JSONArray.this.get(i);
                this.currentIndex = i;
                this.lastIndex = i;
                return obj;
            } catch (IndexOutOfBoundsException unused) {
                throw new NoSuchElementException();
            }
        }

        @Override // java.util.ListIterator
        public int nextIndex() {
            return this.currentIndex;
        }

        @Override // java.util.ListIterator
        public int previousIndex() {
            return this.currentIndex - 1;
        }

        @Override // java.util.ListIterator
        public void set(Object obj) {
            int i = this.lastIndex;
            if (i == -1) {
                throw new IllegalStateException();
            }
            try {
                JSONArray.this.set(i, obj);
            } catch (IndexOutOfBoundsException unused) {
                throw new ConcurrentModificationException();
            }
        }

        @Override // java.util.ListIterator
        public void add(Object obj) {
            try {
                JSONArray jSONArray = JSONArray.this;
                int i = this.currentIndex;
                this.currentIndex = i + 1;
                jSONArray.add(i, obj);
                this.lastIndex = -1;
            } catch (IndexOutOfBoundsException unused) {
                throw new ConcurrentModificationException();
            }
        }
    }
}
