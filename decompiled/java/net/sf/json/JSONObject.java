package net.sf.json;

import com.amazonaws.services.s3.internal.Constants;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.facebook.internal.security.CertificateUtil;
import com.parse.ParseException;
import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import java.beans.PropertyDescriptor;
import java.io.IOException;
import java.io.Writer;
import java.lang.annotation.Annotation;
import java.lang.reflect.AnnotatedElement;
import java.lang.reflect.Array;
import java.lang.reflect.Field;
import java.util.Collection;
import java.util.Collections;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Set;
import net.sf.ezmorph.array.ObjectArrayMorpher;
import net.sf.ezmorph.bean.BeanMorpher;
import net.sf.ezmorph.object.IdentityObjectMorpher;
import net.sf.json.processors.JsonBeanProcessor;
import net.sf.json.processors.JsonValueProcessor;
import net.sf.json.processors.JsonVerifier;
import net.sf.json.processors.PropertyNameProcessor;
import net.sf.json.regexp.RegexpUtils;
import net.sf.json.util.CycleDetectionStrategy;
import net.sf.json.util.EnumMorpher;
import net.sf.json.util.JSONTokener;
import net.sf.json.util.JSONUtils;
import net.sf.json.util.PropertyFilter;
import net.sf.json.util.PropertySetStrategy;
import org.apache.commons.beanutils.DynaBean;
import org.apache.commons.beanutils.DynaProperty;
import org.apache.commons.beanutils.PropertyUtils;
import org.apache.commons.collections.map.ListOrderedMap;
import org.apache.commons.lang.StringUtils;
import org.apache.commons.lang.exception.NestableRuntimeException;
import org.apache.commons.logging.Log;
import org.apache.commons.logging.LogFactory;

/* JADX INFO: loaded from: classes6.dex */
public final class JSONObject extends AbstractJSON implements JSON, Map, Comparable {
    private static final Log log = LogFactory.getLog(JSONObject.class);
    private boolean nullObject;
    private Map properties;

    @Override // net.sf.json.JSON
    public boolean isArray() {
        return false;
    }

    public static JSONObject fromObject(Object obj) {
        return fromObject(obj, new JsonConfig());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static JSONObject fromObject(Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        if (obj == null || JSONUtils.isNull(obj)) {
            return new JSONObject(true);
        }
        if (obj instanceof Enum) {
            throw new JSONException("'object' is an Enum. Use JSONArray instead");
        }
        if ((obj instanceof Annotation) || (obj != null && obj.getClass().isAnnotation())) {
            throw new JSONException("'object' is an Annotation.");
        }
        if (obj instanceof JSONObject) {
            return _fromJSONObject((JSONObject) obj, jsonConfig);
        }
        if (obj instanceof DynaBean) {
            return _fromDynaBean((DynaBean) obj, jsonConfig);
        }
        if (obj instanceof JSONTokener) {
            return _fromJSONTokener((JSONTokener) obj, jsonConfig);
        }
        if (obj instanceof JSONString) {
            return _fromJSONString((JSONString) obj, jsonConfig);
        }
        if (obj instanceof Map) {
            return _fromMap((Map) obj, jsonConfig);
        }
        if (obj instanceof String) {
            return _fromString((String) obj, jsonConfig);
        }
        if (JSONUtils.isNumber(obj) || JSONUtils.isBoolean(obj) || JSONUtils.isString(obj)) {
            return new JSONObject();
        }
        if (JSONUtils.isArray(obj)) {
            throw new JSONException("'object' is an array. Use JSONArray instead");
        }
        return _fromBean(obj, jsonConfig);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static Object toBean(JSONObject jSONObject) throws NestableRuntimeException {
        if (jSONObject == null || jSONObject.isNullObject()) {
            return null;
        }
        JsonConfig jsonConfig = new JsonConfig();
        Map properties = JSONUtils.getProperties(jSONObject);
        DynaBean dynaBeanNewDynaBean = JSONUtils.newDynaBean(jSONObject, jsonConfig);
        for (String str : jSONObject.names(jsonConfig)) {
            String strConvertToJavaIdentifier = JSONUtils.convertToJavaIdentifier(str, jsonConfig);
            Class cls = (Class) properties.get(str);
            Object obj = jSONObject.get(str);
            try {
                if (!JSONUtils.isNull(obj)) {
                    if (obj instanceof JSONArray) {
                        dynaBeanNewDynaBean.set(strConvertToJavaIdentifier, JSONArray.toCollection((JSONArray) obj));
                    } else if (String.class.isAssignableFrom(cls) || Boolean.class.isAssignableFrom(cls) || JSONUtils.isNumber(cls) || Character.class.isAssignableFrom(cls) || JSONFunction.class.isAssignableFrom(cls)) {
                        dynaBeanNewDynaBean.set(strConvertToJavaIdentifier, obj);
                    } else {
                        dynaBeanNewDynaBean.set(strConvertToJavaIdentifier, toBean((JSONObject) obj));
                    }
                } else if (cls.isPrimitive()) {
                    log.warn("Tried to assign null value to " + strConvertToJavaIdentifier + CertificateUtil.DELIMITER + cls.getName());
                    dynaBeanNewDynaBean.set(strConvertToJavaIdentifier, JSONUtils.getMorpherRegistry().morph(cls, (Object) null));
                } else {
                    dynaBeanNewDynaBean.set(strConvertToJavaIdentifier, (Object) null);
                }
            } catch (Exception e) {
                throw new JSONException("Error while setting property=" + str + " type" + cls, e);
            } catch (JSONException e2) {
                throw e2;
            }
        }
        return dynaBeanNewDynaBean;
    }

    public static Object toBean(JSONObject jSONObject, Class cls) {
        JsonConfig jsonConfig = new JsonConfig();
        jsonConfig.setRootClass(cls);
        return toBean(jSONObject, jsonConfig);
    }

    public static Object toBean(JSONObject jSONObject, Class cls, Map map) {
        JsonConfig jsonConfig = new JsonConfig();
        jsonConfig.setRootClass(cls);
        jsonConfig.setClassMap(map);
        return toBean(jSONObject, jsonConfig);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static Object toBean(JSONObject jSONObject, JsonConfig jsonConfig) throws NestableRuntimeException {
        Object objNewInstance;
        Class cls;
        Map map;
        PropertyFilter propertyFilter;
        JSONObject jSONObject2 = jSONObject;
        if (jSONObject2 == null || jSONObject.isNullObject()) {
            return null;
        }
        Class rootClass = jsonConfig.getRootClass();
        Map classMap = jsonConfig.getClassMap();
        if (rootClass == null) {
            return toBean(jSONObject);
        }
        if (classMap == null) {
            classMap = Collections.EMPTY_MAP;
        }
        Map map2 = classMap;
        try {
            if (rootClass.isInterface()) {
                if (!Map.class.isAssignableFrom(rootClass)) {
                    throw new JSONException("beanClass is an interface. " + rootClass);
                }
                objNewInstance = new HashMap();
            } else {
                objNewInstance = jsonConfig.getNewBeanInstanceStrategy().newInstance(rootClass, jSONObject2);
            }
            Object obj = objNewInstance;
            Map properties = JSONUtils.getProperties(jSONObject);
            PropertyFilter javaPropertyFilter = jsonConfig.getJavaPropertyFilter();
            for (String str : jSONObject.names(jsonConfig)) {
                Class cls2 = (Class) properties.get(str);
                Object obj2 = jSONObject2.get(str);
                if (javaPropertyFilter == null || !javaPropertyFilter.apply(obj, str, obj2)) {
                    String strConvertToJavaIdentifier = (Map.class.isAssignableFrom(rootClass) && jsonConfig.isSkipJavaIdentifierTransformationInMapKeys()) ? str : JSONUtils.convertToJavaIdentifier(str, jsonConfig);
                    PropertyNameProcessor propertyNameProcessorFindJavaPropertyNameProcessor = jsonConfig.findJavaPropertyNameProcessor(rootClass);
                    if (propertyNameProcessorFindJavaPropertyNameProcessor != null) {
                        strConvertToJavaIdentifier = propertyNameProcessorFindJavaPropertyNameProcessor.processPropertyName(rootClass, strConvertToJavaIdentifier);
                    }
                    String str2 = strConvertToJavaIdentifier;
                    try {
                        try {
                            if (Map.class.isAssignableFrom(rootClass)) {
                                if (JSONUtils.isNull(obj2)) {
                                    setProperty(obj, str2, obj2, jsonConfig);
                                    map = properties;
                                } else if (obj2 instanceof JSONArray) {
                                    map = properties;
                                    cls = cls2;
                                    try {
                                        setProperty(obj, str2, convertPropertyValueToCollection(str2, obj2, jsonConfig, str, map2, List.class), jsonConfig);
                                    } catch (Exception e) {
                                        e = e;
                                        throw new JSONException("Error while setting property=" + str + " type " + cls, e);
                                    }
                                } else {
                                    map = properties;
                                    if (String.class.isAssignableFrom(cls2) || JSONUtils.isBoolean(cls2) || JSONUtils.isNumber(cls2) || JSONUtils.isString(cls2) || JSONFunction.class.isAssignableFrom(cls2)) {
                                        if (jsonConfig.isHandleJettisonEmptyElement() && "".equals(obj2)) {
                                            setProperty(obj, str2, null, jsonConfig);
                                        } else {
                                            setProperty(obj, str2, obj2, jsonConfig);
                                        }
                                    } else {
                                        Class clsFindTargetClass = findTargetClass(str2, map2);
                                        if (clsFindTargetClass == null) {
                                            clsFindTargetClass = findTargetClass(str, map2);
                                        }
                                        JsonConfig jsonConfigCopy = jsonConfig.copy();
                                        jsonConfigCopy.setRootClass(clsFindTargetClass);
                                        jsonConfigCopy.setClassMap(map2);
                                        if (clsFindTargetClass != null) {
                                            setProperty(obj, str2, toBean((JSONObject) obj2, jsonConfigCopy), jsonConfig);
                                        } else {
                                            setProperty(obj, str2, toBean((JSONObject) obj2), jsonConfig);
                                        }
                                    }
                                }
                                propertyFilter = javaPropertyFilter;
                            } else {
                                map = properties;
                                PropertyDescriptor propertyDescriptor = PropertyUtils.getPropertyDescriptor(obj, str2);
                                if (propertyDescriptor != null && propertyDescriptor.getWriteMethod() == null) {
                                    log.info("Property '" + str2 + "' of " + obj.getClass() + " has no write method. SKIPPED.");
                                    properties = map;
                                } else if (propertyDescriptor != null) {
                                    propertyFilter = javaPropertyFilter;
                                    Class propertyType = propertyDescriptor.getPropertyType();
                                    if (!JSONUtils.isNull(obj2)) {
                                        if (obj2 instanceof JSONArray) {
                                            if (List.class.isAssignableFrom(propertyDescriptor.getPropertyType()) || Set.class.isAssignableFrom(propertyDescriptor.getPropertyType())) {
                                                setProperty(obj, str2, convertPropertyValueToCollection(str2, obj2, jsonConfig, str, map2, propertyDescriptor.getPropertyType()), jsonConfig);
                                            } else {
                                                setProperty(obj, str2, convertPropertyValueToArray(str2, obj2, propertyType, jsonConfig, map2), jsonConfig);
                                            }
                                        } else if (String.class.isAssignableFrom(cls2) || JSONUtils.isBoolean(cls2) || JSONUtils.isNumber(cls2) || JSONUtils.isString(cls2) || JSONFunction.class.isAssignableFrom(cls2)) {
                                            if (propertyDescriptor != null) {
                                                if (jsonConfig.isHandleJettisonEmptyElement() && "".equals(obj2)) {
                                                    setProperty(obj, str2, null, jsonConfig);
                                                } else if (!propertyType.isInstance(obj2)) {
                                                    setProperty(obj, str2, morphPropertyValue(str2, obj2, cls2, propertyType), jsonConfig);
                                                } else {
                                                    setProperty(obj, str2, obj2, jsonConfig);
                                                }
                                            } else if (rootClass == null || (obj instanceof Map)) {
                                                setProperty(obj, str2, obj2, jsonConfig);
                                            } else {
                                                log.warn("Tried to assign property " + str2 + CertificateUtil.DELIMITER + cls2.getName() + " to bean of class " + obj.getClass().getName());
                                            }
                                        } else if (jsonConfig.isHandleJettisonSingleElementArray()) {
                                            JSONArray jSONArrayElement = new JSONArray().element(obj2, jsonConfig);
                                            Class clsFindTargetClass2 = findTargetClass(str2, map2);
                                            if (clsFindTargetClass2 == null) {
                                                clsFindTargetClass2 = findTargetClass(str, map2);
                                            }
                                            JsonConfig jsonConfigCopy2 = jsonConfig.copy();
                                            jsonConfigCopy2.setRootClass(clsFindTargetClass2);
                                            jsonConfigCopy2.setClassMap(map2);
                                            if (propertyType.isArray()) {
                                                setProperty(obj, str2, JSONArray.toArray(jSONArrayElement, jsonConfigCopy2), jsonConfig);
                                            } else if (JSONArray.class.isAssignableFrom(propertyType)) {
                                                setProperty(obj, str2, jSONArrayElement, jsonConfig);
                                            } else if (List.class.isAssignableFrom(propertyType) || Set.class.isAssignableFrom(propertyType)) {
                                                jsonConfigCopy2.setCollectionType(propertyType);
                                                setProperty(obj, str2, JSONArray.toCollection(jSONArrayElement, jsonConfigCopy2), jsonConfig);
                                            } else {
                                                setProperty(obj, str2, toBean((JSONObject) obj2, jsonConfigCopy2), jsonConfig);
                                            }
                                        } else {
                                            if (propertyType == Object.class || propertyType.isInterface()) {
                                                Class clsFindTargetClass3 = findTargetClass(str2, map2);
                                                if (clsFindTargetClass3 == null) {
                                                    clsFindTargetClass3 = findTargetClass(str, map2);
                                                }
                                                if (clsFindTargetClass3 != null || !propertyType.isInterface()) {
                                                    propertyType = clsFindTargetClass3;
                                                }
                                            }
                                            JsonConfig jsonConfigCopy3 = jsonConfig.copy();
                                            jsonConfigCopy3.setRootClass(propertyType);
                                            jsonConfigCopy3.setClassMap(map2);
                                            setProperty(obj, str2, toBean((JSONObject) obj2, jsonConfigCopy3), jsonConfig);
                                        }
                                    } else if (cls2.isPrimitive()) {
                                        log.warn("Tried to assign null value to " + str2 + CertificateUtil.DELIMITER + cls2.getName());
                                        setProperty(obj, str2, JSONUtils.getMorpherRegistry().morph(cls2, (Object) null), jsonConfig);
                                    } else {
                                        setProperty(obj, str2, null, jsonConfig);
                                    }
                                } else {
                                    propertyFilter = javaPropertyFilter;
                                    if (!JSONUtils.isNull(obj2)) {
                                        if (obj2 instanceof JSONArray) {
                                            setProperty(obj, str2, convertPropertyValueToCollection(str2, obj2, jsonConfig, str, map2, List.class), jsonConfig);
                                        } else if (String.class.isAssignableFrom(cls2) || JSONUtils.isBoolean(cls2) || JSONUtils.isNumber(cls2) || JSONUtils.isString(cls2) || JSONFunction.class.isAssignableFrom(cls2)) {
                                            if (rootClass == null || (obj instanceof Map) || jsonConfig.getPropertySetStrategy() != null || !jsonConfig.isIgnorePublicFields()) {
                                                setProperty(obj, str2, obj2, jsonConfig);
                                            } else {
                                                log.warn("Tried to assign property " + str2 + CertificateUtil.DELIMITER + cls2.getName() + " to bean of class " + obj.getClass().getName());
                                            }
                                        } else if (jsonConfig.isHandleJettisonSingleElementArray()) {
                                            Class clsFindTargetClass4 = findTargetClass(str2, map2);
                                            if (clsFindTargetClass4 == null) {
                                                clsFindTargetClass4 = findTargetClass(str, map2);
                                            }
                                            JsonConfig jsonConfigCopy4 = jsonConfig.copy();
                                            jsonConfigCopy4.setRootClass(clsFindTargetClass4);
                                            jsonConfigCopy4.setClassMap(map2);
                                            setProperty(obj, str2, toBean((JSONObject) obj2, jsonConfigCopy4), jsonConfig);
                                        } else {
                                            setProperty(obj, str2, obj2, jsonConfig);
                                        }
                                    } else if (cls2.isPrimitive()) {
                                        log.warn("Tried to assign null value to " + str2 + CertificateUtil.DELIMITER + cls2.getName());
                                        setProperty(obj, str2, JSONUtils.getMorpherRegistry().morph(cls2, (Object) null), jsonConfig);
                                    } else {
                                        setProperty(obj, str2, null, jsonConfig);
                                    }
                                }
                            }
                            jSONObject2 = jSONObject;
                            javaPropertyFilter = propertyFilter;
                            properties = map;
                        } catch (Exception e2) {
                            e = e2;
                            cls = cls2;
                        }
                    } catch (JSONException e3) {
                        throw e3;
                    }
                }
            }
            return obj;
        } catch (Exception e4) {
            throw new JSONException(e4);
        } catch (JSONException e5) {
            throw e5;
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public static Object toBean(JSONObject jSONObject, Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        JSONObject jSONObject2 = jSONObject;
        if (jSONObject2 == null || jSONObject.isNullObject() || obj == null) {
            return obj;
        }
        Class<?> cls = obj.getClass();
        if (cls.isInterface()) {
            throw new JSONException("Root bean is an interface. " + cls);
        }
        Map classMap = jsonConfig.getClassMap();
        if (classMap == null) {
            classMap = Collections.EMPTY_MAP;
        }
        Map properties = JSONUtils.getProperties(jSONObject);
        PropertyFilter javaPropertyFilter = jsonConfig.getJavaPropertyFilter();
        for (String str : jSONObject2.names(jsonConfig)) {
            Class cls2 = (Class) properties.get(str);
            Object obj2 = jSONObject2.get(str);
            if (javaPropertyFilter == null || !javaPropertyFilter.apply(obj, str, obj2)) {
                String strConvertToJavaIdentifier = JSONUtils.convertToJavaIdentifier(str, jsonConfig);
                try {
                    PropertyDescriptor propertyDescriptor = PropertyUtils.getPropertyDescriptor(obj, strConvertToJavaIdentifier);
                    if (propertyDescriptor != null && propertyDescriptor.getWriteMethod() == null) {
                        log.info("Property '" + strConvertToJavaIdentifier + "' of " + obj.getClass() + " has no write method. SKIPPED.");
                    } else {
                        if (!JSONUtils.isNull(obj2)) {
                            if (obj2 instanceof JSONArray) {
                                if (propertyDescriptor == null || List.class.isAssignableFrom(propertyDescriptor.getPropertyType())) {
                                    Class clsFindTargetClass = findTargetClass(strConvertToJavaIdentifier, classMap);
                                    if (clsFindTargetClass == null) {
                                        clsFindTargetClass = findTargetClass(str, classMap);
                                    }
                                    setProperty(obj, strConvertToJavaIdentifier, JSONArray.toList((JSONArray) obj2, jsonConfig.getNewBeanInstanceStrategy().newInstance(clsFindTargetClass, null), jsonConfig), jsonConfig);
                                } else {
                                    Class innerComponentType = JSONUtils.getInnerComponentType(propertyDescriptor.getPropertyType());
                                    Class clsFindTargetClass2 = findTargetClass(strConvertToJavaIdentifier, classMap);
                                    if (innerComponentType.equals(Object.class) && clsFindTargetClass2 != null && !clsFindTargetClass2.equals(Object.class)) {
                                        innerComponentType = clsFindTargetClass2;
                                    }
                                    Object array = JSONArray.toArray((JSONArray) obj2, jsonConfig.getNewBeanInstanceStrategy().newInstance(innerComponentType, null), jsonConfig);
                                    if (innerComponentType.isPrimitive() || JSONUtils.isNumber(innerComponentType) || Boolean.class.isAssignableFrom(innerComponentType) || JSONUtils.isString(innerComponentType)) {
                                        array = JSONUtils.getMorpherRegistry().morph(Array.newInstance((Class<?>) innerComponentType, 0).getClass(), array);
                                    } else if (!array.getClass().equals(propertyDescriptor.getPropertyType()) && !propertyDescriptor.getPropertyType().equals(Object.class)) {
                                        if (IdentityObjectMorpher.getInstance().equals(JSONUtils.getMorpherRegistry().getMorpherFor(Array.newInstance((Class<?>) innerComponentType, 0).getClass()))) {
                                            JSONUtils.getMorpherRegistry().registerMorpher(new ObjectArrayMorpher(new BeanMorpher(innerComponentType, JSONUtils.getMorpherRegistry())));
                                        }
                                        array = JSONUtils.getMorpherRegistry().morph(Array.newInstance((Class<?>) innerComponentType, 0).getClass(), array);
                                    }
                                    setProperty(obj, strConvertToJavaIdentifier, array, jsonConfig);
                                }
                            } else if (String.class.isAssignableFrom(cls2) || JSONUtils.isBoolean(cls2) || JSONUtils.isNumber(cls2) || JSONUtils.isString(cls2) || JSONFunction.class.isAssignableFrom(cls2)) {
                                if (propertyDescriptor != null) {
                                    if (jsonConfig.isHandleJettisonEmptyElement() && "".equals(obj2)) {
                                        setProperty(obj, strConvertToJavaIdentifier, null, jsonConfig);
                                    } else if (!propertyDescriptor.getPropertyType().isInstance(obj2)) {
                                        if (IdentityObjectMorpher.getInstance().equals(JSONUtils.getMorpherRegistry().getMorpherFor(propertyDescriptor.getPropertyType()))) {
                                            log.warn("Can't transform property '" + strConvertToJavaIdentifier + "' from " + cls2.getName() + " into " + propertyDescriptor.getPropertyType().getName() + ". Will register a default BeanMorpher");
                                            JSONUtils.getMorpherRegistry().registerMorpher(new BeanMorpher(propertyDescriptor.getPropertyType(), JSONUtils.getMorpherRegistry()));
                                        }
                                        setProperty(obj, strConvertToJavaIdentifier, JSONUtils.getMorpherRegistry().morph(propertyDescriptor.getPropertyType(), obj2), jsonConfig);
                                    } else {
                                        setProperty(obj, strConvertToJavaIdentifier, obj2, jsonConfig);
                                    }
                                } else if (obj instanceof Map) {
                                    setProperty(obj, strConvertToJavaIdentifier, obj2, jsonConfig);
                                } else {
                                    log.warn("Tried to assign property " + strConvertToJavaIdentifier + CertificateUtil.DELIMITER + cls2.getName() + " to bean of class " + obj.getClass().getName());
                                }
                            } else if (propertyDescriptor != null) {
                                Class propertyType = propertyDescriptor.getPropertyType();
                                if (jsonConfig.isHandleJettisonSingleElementArray()) {
                                    JSONArray jSONArrayElement = new JSONArray().element(obj2, jsonConfig);
                                    Class clsFindTargetClass3 = findTargetClass(strConvertToJavaIdentifier, classMap);
                                    if (clsFindTargetClass3 == null) {
                                        clsFindTargetClass3 = findTargetClass(str, classMap);
                                    }
                                    Object objNewInstance = jsonConfig.getNewBeanInstanceStrategy().newInstance(clsFindTargetClass3, null);
                                    if (propertyType.isArray()) {
                                        setProperty(obj, strConvertToJavaIdentifier, JSONArray.toArray(jSONArrayElement, objNewInstance, jsonConfig), jsonConfig);
                                    } else if (Collection.class.isAssignableFrom(propertyType)) {
                                        setProperty(obj, strConvertToJavaIdentifier, JSONArray.toList(jSONArrayElement, objNewInstance, jsonConfig), jsonConfig);
                                    } else if (JSONArray.class.isAssignableFrom(propertyType)) {
                                        setProperty(obj, strConvertToJavaIdentifier, jSONArrayElement, jsonConfig);
                                    } else {
                                        setProperty(obj, strConvertToJavaIdentifier, toBean((JSONObject) obj2, objNewInstance, jsonConfig), jsonConfig);
                                    }
                                } else {
                                    if (propertyType == Object.class && (propertyType = findTargetClass(strConvertToJavaIdentifier, classMap)) == null) {
                                        propertyType = findTargetClass(str, classMap);
                                    }
                                    setProperty(obj, strConvertToJavaIdentifier, toBean((JSONObject) obj2, jsonConfig.getNewBeanInstanceStrategy().newInstance(propertyType, null), jsonConfig), jsonConfig);
                                }
                            } else if (obj instanceof Map) {
                                Class clsFindTargetClass4 = findTargetClass(strConvertToJavaIdentifier, classMap);
                                if (clsFindTargetClass4 == null) {
                                    clsFindTargetClass4 = findTargetClass(str, classMap);
                                }
                                setProperty(obj, strConvertToJavaIdentifier, toBean((JSONObject) obj2, jsonConfig.getNewBeanInstanceStrategy().newInstance(clsFindTargetClass4, null), jsonConfig), jsonConfig);
                            } else {
                                log.warn("Tried to assign property " + strConvertToJavaIdentifier + CertificateUtil.DELIMITER + cls2.getName() + " to bean of class " + cls.getName());
                            }
                        } else if (cls2.isPrimitive()) {
                            log.warn("Tried to assign null value to " + strConvertToJavaIdentifier + CertificateUtil.DELIMITER + cls2.getName());
                            setProperty(obj, strConvertToJavaIdentifier, JSONUtils.getMorpherRegistry().morph(cls2, (Object) null), jsonConfig);
                        } else {
                            setProperty(obj, strConvertToJavaIdentifier, null, jsonConfig);
                        }
                        jSONObject2 = jSONObject;
                    }
                } catch (Exception e) {
                    throw new JSONException("Error while setting property=" + str + " type " + cls2, e);
                } catch (JSONException e2) {
                    throw e2;
                }
            }
        }
        return obj;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r0v15, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r0v5, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r1v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r1v2, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r1v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONObject _fromBean(Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        Object obj2;
        boolean z;
        String str;
        int i;
        PropertyDescriptor[] propertyDescriptorArr;
        JSONObject jSONObject;
        PropertyFilter propertyFilter;
        Object obj3;
        boolean z2;
        if (!addInstance(obj)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsObject(obj);
            } catch (RuntimeException e) {
                removeInstance(obj);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(obj);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireObjectStartEvent(jsonConfig);
        JsonBeanProcessor jsonBeanProcessorFindJsonBeanProcessor = jsonConfig.findJsonBeanProcessor(obj.getClass());
        if (jsonBeanProcessorFindJsonBeanProcessor != null) {
            try {
                JSONObject jSONObjectProcessBean = jsonBeanProcessorFindJsonBeanProcessor.processBean(obj, jsonConfig);
                if (jSONObjectProcessBean == null && (jSONObjectProcessBean = (JSONObject) jsonConfig.findDefaultValueProcessor(obj.getClass()).getDefaultValue(obj.getClass())) == null) {
                    jSONObjectProcessBean = new JSONObject(true);
                }
                removeInstance(obj);
                fireObjectEndEvent(jsonConfig);
                return jSONObjectProcessBean;
            } catch (RuntimeException e3) {
                removeInstance(obj);
                ?? jSONException2 = new JSONException(e3);
                fireErrorEvent(jSONException2, jsonConfig);
                throw jSONException2;
            } catch (JSONException e4) {
                removeInstance(obj);
                fireErrorEvent(e4, jsonConfig);
                throw e4;
            }
        }
        Class<?> cls = obj.getClass();
        PropertyNameProcessor propertyNameProcessorFindJsonPropertyNameProcessor = jsonConfig.findJsonPropertyNameProcessor(cls);
        Collection mergedExcludes = jsonConfig.getMergedExcludes(cls);
        JSONObject jSONObject2 = new JSONObject();
        try {
            try {
                PropertyDescriptor[] propertyDescriptors = PropertyUtils.getPropertyDescriptors(obj);
                PropertyFilter jsonPropertyFilter = jsonConfig.getJsonPropertyFilter();
                int i2 = 0;
                while (true) {
                    String str2 = "Value is not a valid JSON value. ";
                    if (i2 < propertyDescriptors.length) {
                        String name = propertyDescriptors[i2].getName();
                        if (mergedExcludes.contains(name) || (jsonConfig.isIgnoreTransientFields() && isTransientField(name, cls, jsonConfig))) {
                            i = i2;
                            propertyDescriptorArr = propertyDescriptors;
                            jSONObject = jSONObject2;
                            propertyFilter = jsonPropertyFilter;
                        } else {
                            Class propertyType = propertyDescriptors[i2].getPropertyType();
                            try {
                                propertyDescriptors[i2].getReadMethod();
                                if (propertyDescriptors[i2].getReadMethod() != null) {
                                    if (!isTransient(propertyDescriptors[i2].getReadMethod(), jsonConfig)) {
                                        Object property = PropertyUtils.getProperty(obj, name);
                                        if (jsonPropertyFilter == null || !jsonPropertyFilter.apply(obj, name, property)) {
                                            i = i2;
                                            JsonValueProcessor jsonValueProcessorFindJsonValueProcessor = jsonConfig.findJsonValueProcessor(cls, propertyType, name);
                                            if (jsonValueProcessorFindJsonValueProcessor != null) {
                                                Object objProcessObjectValue = jsonValueProcessorFindJsonValueProcessor.processObjectValue(name, property, jsonConfig);
                                                if (!JsonVerifier.isValidJsonValue(objProcessObjectValue)) {
                                                    throw new JSONException("Value is not a valid JSON value. " + objProcessObjectValue);
                                                }
                                                obj3 = objProcessObjectValue;
                                                z2 = true;
                                            } else {
                                                obj3 = property;
                                                z2 = false;
                                            }
                                            if (propertyNameProcessorFindJsonPropertyNameProcessor != null) {
                                                name = propertyNameProcessorFindJsonPropertyNameProcessor.processPropertyName(cls, name);
                                            }
                                            String str3 = name;
                                            JSONObject jSONObject3 = jSONObject2;
                                            jSONObject = jSONObject2;
                                            propertyFilter = jsonPropertyFilter;
                                            propertyDescriptorArr = propertyDescriptors;
                                            setValue(jSONObject3, str3, obj3, propertyType, jsonConfig, z2);
                                        }
                                    }
                                    i = i2;
                                    propertyDescriptorArr = propertyDescriptors;
                                    jSONObject = jSONObject2;
                                    propertyFilter = jsonPropertyFilter;
                                } else {
                                    i = i2;
                                    propertyDescriptorArr = propertyDescriptors;
                                    jSONObject = jSONObject2;
                                    propertyFilter = jsonPropertyFilter;
                                    String str4 = "Property '" + name + "' of " + cls + " has no read method. SKIPPED";
                                    fireWarnEvent(str4, jsonConfig);
                                    log.info(str4);
                                }
                            } catch (Exception unused) {
                                i = i2;
                                propertyDescriptorArr = propertyDescriptors;
                                jSONObject = jSONObject2;
                                propertyFilter = jsonPropertyFilter;
                                String str5 = "Property '" + name + "' of " + cls + " has no read method. SKIPPED";
                                fireWarnEvent(str5, jsonConfig);
                                log.info(str5);
                            }
                        }
                        i2 = i + 1;
                        jsonPropertyFilter = propertyFilter;
                        jSONObject2 = jSONObject;
                        propertyDescriptors = propertyDescriptorArr;
                    } else {
                        JSONObject jSONObject4 = jSONObject2;
                        PropertyFilter propertyFilter2 = jsonPropertyFilter;
                        try {
                            if (!jsonConfig.isIgnorePublicFields()) {
                                Field[] fields = cls.getFields();
                                int i3 = 0;
                                while (i3 < fields.length) {
                                    Field field = fields[i3];
                                    String name2 = field.getName();
                                    if (mergedExcludes.contains(name2) || (jsonConfig.isIgnoreTransientFields() && isTransient(field, jsonConfig))) {
                                        str = str2;
                                    } else {
                                        Class<?> type = field.getType();
                                        Object obj4 = field.get(obj);
                                        if (propertyFilter2 == null || !propertyFilter2.apply(obj, name2, obj4)) {
                                            JsonValueProcessor jsonValueProcessorFindJsonValueProcessor2 = jsonConfig.findJsonValueProcessor(cls, type, name2);
                                            if (jsonValueProcessorFindJsonValueProcessor2 != null) {
                                                Object objProcessObjectValue2 = jsonValueProcessorFindJsonValueProcessor2.processObjectValue(name2, obj4, jsonConfig);
                                                if (!JsonVerifier.isValidJsonValue(objProcessObjectValue2)) {
                                                    throw new JSONException(str2 + objProcessObjectValue2);
                                                }
                                                obj2 = objProcessObjectValue2;
                                                z = true;
                                            } else {
                                                obj2 = obj4;
                                                z = false;
                                            }
                                            if (propertyNameProcessorFindJsonPropertyNameProcessor != null) {
                                                name2 = propertyNameProcessorFindJsonPropertyNameProcessor.processPropertyName(cls, name2);
                                            }
                                            str = str2;
                                            setValue(jSONObject4, name2, obj2, type, jsonConfig, z);
                                        } else {
                                            str = str2;
                                        }
                                    }
                                    i3++;
                                    str2 = str;
                                }
                            }
                        } catch (Exception e5) {
                            log.trace("Couldn't read public fields.", e5);
                        }
                        removeInstance(obj);
                        fireObjectEndEvent(jsonConfig);
                        return jSONObject4;
                    }
                }
            } catch (JSONException e6) {
                removeInstance(obj);
                fireErrorEvent(e6, jsonConfig);
                throw e6;
            }
        } catch (Exception e7) {
            removeInstance(obj);
            ?? jSONException3 = new JSONException(e7);
            fireErrorEvent(jSONException3, jsonConfig);
            throw jSONException3;
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r0v4, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r13v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r13v5, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONObject _fromDynaBean(DynaBean dynaBean, JsonConfig jsonConfig) throws NestableRuntimeException {
        Object obj;
        boolean z;
        if (dynaBean == null) {
            fireObjectStartEvent(jsonConfig);
            fireObjectEndEvent(jsonConfig);
            return new JSONObject(true);
        }
        if (!addInstance(dynaBean)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsObject(dynaBean);
            } catch (RuntimeException e) {
                removeInstance(dynaBean);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(dynaBean);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireObjectStartEvent(jsonConfig);
        JSONObject jSONObject = new JSONObject();
        try {
            DynaProperty[] dynaProperties = dynaBean.getDynaClass().getDynaProperties();
            Collection mergedExcludes = jsonConfig.getMergedExcludes();
            PropertyFilter jsonPropertyFilter = jsonConfig.getJsonPropertyFilter();
            for (DynaProperty dynaProperty : dynaProperties) {
                String name = dynaProperty.getName();
                if (!mergedExcludes.contains(name)) {
                    Class type = dynaProperty.getType();
                    Object obj2 = dynaBean.get(dynaProperty.getName());
                    if (jsonPropertyFilter == null || !jsonPropertyFilter.apply(dynaBean, name, obj2)) {
                        JsonValueProcessor jsonValueProcessorFindJsonValueProcessor = jsonConfig.findJsonValueProcessor(type, name);
                        if (jsonValueProcessorFindJsonValueProcessor != null) {
                            Object objProcessObjectValue = jsonValueProcessorFindJsonValueProcessor.processObjectValue(name, obj2, jsonConfig);
                            if (!JsonVerifier.isValidJsonValue(objProcessObjectValue)) {
                                throw new JSONException("Value is not a valid JSON value. " + objProcessObjectValue);
                            }
                            obj = objProcessObjectValue;
                            z = true;
                        } else {
                            obj = obj2;
                            z = false;
                        }
                        setValue(jSONObject, name, obj, type, jsonConfig, z);
                    }
                }
            }
            removeInstance(dynaBean);
            fireObjectEndEvent(jsonConfig);
            return jSONObject;
        } catch (RuntimeException e3) {
            removeInstance(dynaBean);
            ?? jSONException2 = new JSONException(e3);
            fireErrorEvent(jSONException2, jsonConfig);
            throw jSONException2;
        } catch (JSONException e4) {
            removeInstance(dynaBean);
            fireErrorEvent(e4, jsonConfig);
            throw e4;
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r8v4, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONObject _fromJSONObject(JSONObject jSONObject, JsonConfig jsonConfig) throws NestableRuntimeException {
        if (jSONObject == null || jSONObject.isNullObject()) {
            fireObjectStartEvent(jsonConfig);
            fireObjectEndEvent(jsonConfig);
            return new JSONObject(true);
        }
        if (!addInstance(jSONObject)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsObject(jSONObject);
            } catch (RuntimeException e) {
                removeInstance(jSONObject);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(jSONObject);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireObjectStartEvent(jsonConfig);
        JSONArray jSONArrayNames = jSONObject.names(jsonConfig);
        Collection mergedExcludes = jsonConfig.getMergedExcludes();
        JSONObject jSONObject2 = new JSONObject();
        PropertyFilter jsonPropertyFilter = jsonConfig.getJsonPropertyFilter();
        for (Object obj : jSONArrayNames) {
            if (obj == null) {
                throw new JSONException("JSON keys cannot be null.");
            }
            if (!(obj instanceof String) && !jsonConfig.isAllowNonStringKeys()) {
                throw new ClassCastException("JSON keys must be strings.");
            }
            String strValueOf = String.valueOf(obj);
            if (Constants.NULL_VERSION_ID.equals(strValueOf)) {
                throw new NullPointerException("JSON keys must not be null nor the 'null' string.");
            }
            if (!mergedExcludes.contains(strValueOf)) {
                Object objOpt = jSONObject.opt(strValueOf);
                if (jsonPropertyFilter == null || !jsonPropertyFilter.apply(jSONObject, strValueOf, objOpt)) {
                    if (jSONObject2.properties.containsKey(strValueOf)) {
                        jSONObject2.accumulate(strValueOf, objOpt, jsonConfig);
                        firePropertySetEvent(strValueOf, objOpt, true, jsonConfig);
                    } else {
                        jSONObject2.setInternal(strValueOf, objOpt, jsonConfig);
                        firePropertySetEvent(strValueOf, objOpt, false, jsonConfig);
                    }
                }
            }
        }
        removeInstance(jSONObject);
        fireObjectEndEvent(jsonConfig);
        return jSONObject2;
    }

    private static JSONObject _fromJSONString(JSONString jSONString, JsonConfig jsonConfig) {
        return _fromJSONTokener(new JSONTokener(jSONString.toJSONString()), jsonConfig);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONObject _fromJSONTokener(JSONTokener jSONTokener, JsonConfig jsonConfig) throws NestableRuntimeException {
        try {
            if (jSONTokener.matches("null.*")) {
                fireObjectStartEvent(jsonConfig);
                fireObjectEndEvent(jsonConfig);
                return new JSONObject(true);
            }
            if (jSONTokener.nextClean() != '{') {
                throw jSONTokener.syntaxError("A JSONObject text must begin with '{'");
            }
            fireObjectStartEvent(jsonConfig);
            Collection mergedExcludes = jsonConfig.getMergedExcludes();
            PropertyFilter jsonPropertyFilter = jsonConfig.getJsonPropertyFilter();
            JSONObject jSONObject = new JSONObject();
            while (true) {
                char cNextClean = jSONTokener.nextClean();
                if (cNextClean == 0) {
                    throw jSONTokener.syntaxError("A JSONObject text must end with '}'");
                }
                if (cNextClean == '}') {
                    fireObjectEndEvent(jsonConfig);
                    return jSONObject;
                }
                jSONTokener.back();
                String string = jSONTokener.nextValue(jsonConfig).toString();
                char cNextClean2 = jSONTokener.nextClean();
                if (cNextClean2 == '=') {
                    if (jSONTokener.next() != '>') {
                        jSONTokener.back();
                    }
                } else if (cNextClean2 != ':') {
                    throw jSONTokener.syntaxError("Expected a ':' after a key");
                }
                char cPeek = jSONTokener.peek();
                boolean z = cPeek == '\"' || cPeek == '\'';
                Object objNextValue = jSONTokener.nextValue(jsonConfig);
                if (z || !JSONUtils.isFunctionHeader(objNextValue)) {
                    if (mergedExcludes.contains(string)) {
                        char cNextClean3 = jSONTokener.nextClean();
                        if (cNextClean3 != ',' && cNextClean3 != ';') {
                            if (cNextClean3 == '}') {
                                fireObjectEndEvent(jsonConfig);
                                return jSONObject;
                            }
                            throw jSONTokener.syntaxError("Expected a ',' or '}'");
                        }
                        if (jSONTokener.nextClean() == '}') {
                            fireObjectEndEvent(jsonConfig);
                            return jSONObject;
                        }
                        jSONTokener.back();
                    } else if (jsonPropertyFilter == null || !jsonPropertyFilter.apply(jSONTokener, string, objNextValue)) {
                        if (z && (objNextValue instanceof String) && (JSONUtils.mayBeJSON((String) objNextValue) || JSONUtils.isFunction(objNextValue))) {
                            objNextValue = JSONUtils.DOUBLE_QUOTE + objNextValue + JSONUtils.DOUBLE_QUOTE;
                        }
                        if (jSONObject.properties.containsKey(string)) {
                            jSONObject.accumulate(string, objNextValue, jsonConfig);
                            firePropertySetEvent(string, objNextValue, true, jsonConfig);
                        } else {
                            jSONObject.element(string, objNextValue, jsonConfig);
                            firePropertySetEvent(string, objNextValue, false, jsonConfig);
                        }
                    }
                } else {
                    String functionParams = JSONUtils.getFunctionParams((String) objNextValue);
                    StringBuffer stringBuffer = new StringBuffer();
                    int i = 0;
                    do {
                        char next = jSONTokener.next();
                        if (next == 0) {
                            break;
                        }
                        if (next == '{') {
                            i++;
                        }
                        if (next == '}') {
                            i--;
                        }
                        stringBuffer.append(next);
                    } while (i != 0);
                    if (i != 0) {
                        throw jSONTokener.syntaxError("Unbalanced '{' or '}' on prop: " + objNextValue);
                    }
                    String string2 = stringBuffer.toString();
                    JSONFunction jSONFunction = new JSONFunction(functionParams != null ? StringUtils.split(functionParams, ",") : null, string2.substring(1, string2.length() - 1).trim());
                    if (jsonPropertyFilter == null || !jsonPropertyFilter.apply(jSONTokener, string, jSONFunction)) {
                        if (jSONObject.properties.containsKey(string)) {
                            jSONObject.accumulate(string, jSONFunction, jsonConfig);
                            firePropertySetEvent(string, jSONFunction, true, jsonConfig);
                        } else {
                            jSONObject.element(string, jSONFunction, jsonConfig);
                            firePropertySetEvent(string, jSONFunction, false, jsonConfig);
                        }
                    }
                }
                char cNextClean4 = jSONTokener.nextClean();
                if (cNextClean4 != ',' && cNextClean4 != ';') {
                    if (cNextClean4 == '}') {
                        fireObjectEndEvent(jsonConfig);
                        return jSONObject;
                    }
                    throw jSONTokener.syntaxError("Expected a ',' or '}'");
                }
                if (jSONTokener.nextClean() == '}') {
                    fireObjectEndEvent(jsonConfig);
                    return jSONObject;
                }
                jSONTokener.back();
            }
        } catch (JSONException e) {
            fireErrorEvent(e, jsonConfig);
            throw e;
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    /* JADX WARN: Type inference failed for: r0v1, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r0v4, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r11v3, types: [java.lang.Throwable, net.sf.json.JSONException] */
    /* JADX WARN: Type inference failed for: r11v5, types: [java.lang.Throwable, net.sf.json.JSONException] */
    private static JSONObject _fromMap(Map map, JsonConfig jsonConfig) throws NestableRuntimeException {
        Object obj;
        boolean z;
        if (map == null) {
            fireObjectStartEvent(jsonConfig);
            fireObjectEndEvent(jsonConfig);
            return new JSONObject(true);
        }
        if (!addInstance(map)) {
            try {
                return jsonConfig.getCycleDetectionStrategy().handleRepeatedReferenceAsObject(map);
            } catch (RuntimeException e) {
                removeInstance(map);
                ?? jSONException = new JSONException(e);
                fireErrorEvent(jSONException, jsonConfig);
                throw jSONException;
            } catch (JSONException e2) {
                removeInstance(map);
                fireErrorEvent(e2, jsonConfig);
                throw e2;
            }
        }
        fireObjectStartEvent(jsonConfig);
        Collection mergedExcludes = jsonConfig.getMergedExcludes();
        JSONObject jSONObject = new JSONObject();
        PropertyFilter jsonPropertyFilter = jsonConfig.getJsonPropertyFilter();
        try {
            for (Map.Entry entry : map.entrySet()) {
                Object key = entry.getKey();
                if (key == null) {
                    throw new JSONException("JSON keys cannot be null.");
                }
                if (!(key instanceof String) && !jsonConfig.isAllowNonStringKeys()) {
                    throw new ClassCastException("JSON keys must be strings.");
                }
                String strValueOf = String.valueOf(key);
                if (Constants.NULL_VERSION_ID.equals(strValueOf)) {
                    throw new NullPointerException("JSON keys must not be null nor the 'null' string.");
                }
                if (!mergedExcludes.contains(strValueOf)) {
                    Object value = entry.getValue();
                    if (jsonPropertyFilter == null || !jsonPropertyFilter.apply(map, strValueOf, value)) {
                        if (value != null) {
                            JsonValueProcessor jsonValueProcessorFindJsonValueProcessor = jsonConfig.findJsonValueProcessor(value.getClass(), strValueOf);
                            if (jsonValueProcessorFindJsonValueProcessor != null) {
                                Object objProcessObjectValue = jsonValueProcessorFindJsonValueProcessor.processObjectValue(strValueOf, value, jsonConfig);
                                if (!JsonVerifier.isValidJsonValue(objProcessObjectValue)) {
                                    throw new JSONException("Value is not a valid JSON value. " + objProcessObjectValue);
                                }
                                obj = objProcessObjectValue;
                                z = true;
                            } else {
                                obj = value;
                                z = false;
                            }
                            setValue(jSONObject, strValueOf, obj, obj.getClass(), jsonConfig, z);
                        } else if (jSONObject.properties.containsKey(strValueOf)) {
                            jSONObject.accumulate(strValueOf, JSONNull.getInstance());
                            firePropertySetEvent(strValueOf, JSONNull.getInstance(), true, jsonConfig);
                        } else {
                            jSONObject.element(strValueOf, JSONNull.getInstance());
                            firePropertySetEvent(strValueOf, JSONNull.getInstance(), false, jsonConfig);
                        }
                    }
                }
            }
            removeInstance(map);
            fireObjectEndEvent(jsonConfig);
            return jSONObject;
        } catch (RuntimeException e3) {
            removeInstance(map);
            ?? jSONException2 = new JSONException(e3);
            fireErrorEvent(jSONException2, jsonConfig);
            throw jSONException2;
        } catch (JSONException e4) {
            removeInstance(map);
            fireErrorEvent(e4, jsonConfig);
            throw e4;
        }
    }

    private static JSONObject _fromString(String str, JsonConfig jsonConfig) {
        if (str == null || Constants.NULL_VERSION_ID.equals(str)) {
            fireObjectStartEvent(jsonConfig);
            fireObjectEndEvent(jsonConfig);
            return new JSONObject(true);
        }
        return _fromJSONTokener(new JSONTokener(str), jsonConfig);
    }

    private static Object convertPropertyValueToArray(String str, Object obj, Class cls, JsonConfig jsonConfig, Map map) {
        Class innerComponentType = JSONUtils.getInnerComponentType(cls);
        Class clsFindTargetClass = findTargetClass(str, map);
        if (innerComponentType.equals(Object.class) && clsFindTargetClass != null && !clsFindTargetClass.equals(Object.class)) {
            innerComponentType = clsFindTargetClass;
        }
        JsonConfig jsonConfigCopy = jsonConfig.copy();
        jsonConfigCopy.setRootClass(innerComponentType);
        jsonConfigCopy.setClassMap(map);
        Object array = JSONArray.toArray((JSONArray) obj, jsonConfigCopy);
        if (innerComponentType.isPrimitive() || JSONUtils.isNumber(innerComponentType) || Boolean.class.isAssignableFrom(innerComponentType) || JSONUtils.isString(innerComponentType)) {
            return JSONUtils.getMorpherRegistry().morph(Array.newInstance((Class<?>) innerComponentType, 0).getClass(), array);
        }
        if (array.getClass().equals(cls) || cls.equals(Object.class)) {
            return array;
        }
        if (IdentityObjectMorpher.getInstance().equals(JSONUtils.getMorpherRegistry().getMorpherFor(Array.newInstance((Class<?>) innerComponentType, 0).getClass()))) {
            JSONUtils.getMorpherRegistry().registerMorpher(new ObjectArrayMorpher(new BeanMorpher(innerComponentType, JSONUtils.getMorpherRegistry())));
        }
        return JSONUtils.getMorpherRegistry().morph(Array.newInstance((Class<?>) innerComponentType, 0).getClass(), array);
    }

    private static List convertPropertyValueToList(String str, Object obj, JsonConfig jsonConfig, String str2, Map map) {
        Class clsFindTargetClass = findTargetClass(str, map);
        if (clsFindTargetClass == null) {
            clsFindTargetClass = findTargetClass(str2, map);
        }
        JsonConfig jsonConfigCopy = jsonConfig.copy();
        jsonConfigCopy.setRootClass(clsFindTargetClass);
        jsonConfigCopy.setClassMap(map);
        return (List) JSONArray.toCollection((JSONArray) obj, jsonConfigCopy);
    }

    private static Collection convertPropertyValueToCollection(String str, Object obj, JsonConfig jsonConfig, String str2, Map map, Class cls) {
        Class clsFindTargetClass = findTargetClass(str, map);
        if (clsFindTargetClass == null) {
            clsFindTargetClass = findTargetClass(str2, map);
        }
        JsonConfig jsonConfigCopy = jsonConfig.copy();
        jsonConfigCopy.setRootClass(clsFindTargetClass);
        jsonConfigCopy.setClassMap(map);
        jsonConfigCopy.setCollectionType(cls);
        return JSONArray.toCollection((JSONArray) obj, jsonConfigCopy);
    }

    private static Class findTargetClass(String str, Map map) {
        Class cls = (Class) map.get(str);
        if (cls != null) {
            return cls;
        }
        for (Map.Entry entry : map.entrySet()) {
            if (RegexpUtils.getMatcher((String) entry.getKey()).matches(str)) {
                return (Class) entry.getValue();
            }
        }
        return cls;
    }

    private static boolean isTransientField(String str, Class cls, JsonConfig jsonConfig) {
        try {
            Field declaredField = cls.getDeclaredField(str);
            if ((declaredField.getModifiers() & 128) == 128) {
                return true;
            }
            return isTransient(declaredField, jsonConfig);
        } catch (Exception e) {
            log.info("Error while inspecting field " + cls + InstructionFileId.DOT + str + " for transient status.", e);
            return false;
        }
    }

    private static boolean isTransient(AnnotatedElement annotatedElement, JsonConfig jsonConfig) {
        Iterator it = jsonConfig.getIgnoreFieldAnnotations().iterator();
        while (it.hasNext()) {
            try {
            } catch (Exception e) {
                log.info("Error while inspecting " + annotatedElement + " for transient status.", e);
            }
            if (annotatedElement.getAnnotation(Class.forName((String) it.next())) != null) {
                return true;
            }
        }
        return false;
    }

    private static Object morphPropertyValue(String str, Object obj, Class cls, Class cls2) {
        if (IdentityObjectMorpher.getInstance().equals(JSONUtils.getMorpherRegistry().getMorpherFor(cls2))) {
            log.warn("Can't transform property '" + str + "' from " + cls.getName() + " into " + cls2.getName() + ". Will register a default Morpher");
            if (Enum.class.isAssignableFrom(cls2)) {
                JSONUtils.getMorpherRegistry().registerMorpher(new EnumMorpher(cls2));
            } else {
                JSONUtils.getMorpherRegistry().registerMorpher(new BeanMorpher(cls2, JSONUtils.getMorpherRegistry()));
            }
        }
        return JSONUtils.getMorpherRegistry().morph(cls2, obj);
    }

    private static void setProperty(Object obj, String str, Object obj2, JsonConfig jsonConfig) throws Exception {
        (jsonConfig.getPropertySetStrategy() != null ? jsonConfig.getPropertySetStrategy() : PropertySetStrategy.DEFAULT).setProperty(obj, str, obj2, jsonConfig);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private static void setValue(JSONObject jSONObject, String str, Object obj, Class cls, JsonConfig jsonConfig, boolean z) throws NestableRuntimeException {
        boolean z2;
        if (obj == null) {
            obj = jsonConfig.findDefaultValueProcessor(cls).getDefaultValue(cls);
            if (!JsonVerifier.isValidJsonValue(obj)) {
                throw new JSONException("Value is not a valid JSON value. " + obj);
            }
        }
        if (jSONObject.properties.containsKey(str)) {
            if (String.class.isAssignableFrom(cls)) {
                Object objOpt = jSONObject.opt(str);
                if (objOpt instanceof JSONArray) {
                    ((JSONArray) objOpt).addString((String) obj);
                } else {
                    jSONObject.properties.put(str, new JSONArray().element(objOpt).addString((String) obj));
                }
            } else {
                jSONObject.accumulate(str, obj, jsonConfig);
            }
            z2 = true;
        } else {
            if (z || String.class.isAssignableFrom(cls)) {
                jSONObject.properties.put(str, obj);
            } else {
                jSONObject.setInternal(str, obj, jsonConfig);
            }
            z2 = false;
        }
        Object objOpt2 = jSONObject.opt(str);
        if (z2) {
            JSONArray jSONArray = (JSONArray) objOpt2;
            objOpt2 = jSONArray.get(jSONArray.size() - 1);
        }
        firePropertySetEvent(str, objOpt2, z2, jsonConfig);
    }

    public JSONObject() {
        this.properties = new ListOrderedMap();
    }

    public JSONObject(boolean z) {
        this();
        this.nullObject = z;
    }

    public JSONObject accumulate(String str, boolean z) {
        return _accumulate(str, z ? Boolean.TRUE : Boolean.FALSE, new JsonConfig());
    }

    public JSONObject accumulate(String str, double d) {
        return _accumulate(str, Double.valueOf(d), new JsonConfig());
    }

    public JSONObject accumulate(String str, int i) {
        return _accumulate(str, Integer.valueOf(i), new JsonConfig());
    }

    public JSONObject accumulate(String str, long j) {
        return _accumulate(str, Long.valueOf(j), new JsonConfig());
    }

    public JSONObject accumulate(String str, Object obj) {
        return _accumulate(str, obj, new JsonConfig());
    }

    public JSONObject accumulate(String str, Object obj, JsonConfig jsonConfig) {
        return _accumulate(str, obj, jsonConfig);
    }

    public void accumulateAll(Map map) {
        accumulateAll(map, new JsonConfig());
    }

    public void accumulateAll(Map map, JsonConfig jsonConfig) {
        if (map instanceof JSONObject) {
            for (Map.Entry entry : map.entrySet()) {
                accumulate((String) entry.getKey(), entry.getValue(), jsonConfig);
            }
            return;
        }
        for (Map.Entry entry2 : map.entrySet()) {
            accumulate(String.valueOf(entry2.getKey()), entry2.getValue(), jsonConfig);
        }
    }

    @Override // java.util.Map
    public void clear() {
        this.properties.clear();
    }

    @Override // java.lang.Comparable
    public int compareTo(Object obj) {
        JSONObject jSONObject;
        int size;
        int size2;
        if (obj == null || !(obj instanceof JSONObject) || (size = size()) < (size2 = (jSONObject = (JSONObject) obj).size())) {
            return -1;
        }
        if (size > size2) {
            return 1;
        }
        return equals(jSONObject) ? 0 : -1;
    }

    @Override // java.util.Map
    public boolean containsKey(Object obj) {
        return this.properties.containsKey(obj);
    }

    @Override // java.util.Map
    public boolean containsValue(Object obj) {
        return containsValue(obj, new JsonConfig());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public boolean containsValue(Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        try {
            return this.properties.containsValue(processValue(obj, jsonConfig));
        } catch (JSONException unused) {
            return false;
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONObject discard(String str) throws NestableRuntimeException {
        verifyIsNull();
        this.properties.remove(str);
        return this;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONObject element(String str, boolean z) throws NestableRuntimeException {
        verifyIsNull();
        return element(str, z ? Boolean.TRUE : Boolean.FALSE);
    }

    public JSONObject element(String str, Collection collection) {
        return element(str, collection, new JsonConfig());
    }

    public JSONObject element(String str, Collection collection, JsonConfig jsonConfig) {
        if (!(collection instanceof JSONArray)) {
            collection = JSONArray.fromObject(collection, jsonConfig);
        }
        return setInternal(str, collection, jsonConfig);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONObject element(String str, double d) throws NestableRuntimeException {
        verifyIsNull();
        Double d2 = new Double(d);
        JSONUtils.testValidity(d2);
        return element(str, d2);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONObject element(String str, int i) throws NestableRuntimeException {
        verifyIsNull();
        return element(str, new Integer(i));
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONObject element(String str, long j) throws NestableRuntimeException {
        verifyIsNull();
        return element(str, new Long(j));
    }

    public JSONObject element(String str, Map map) {
        return element(str, map, new JsonConfig());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONObject element(String str, Map map, JsonConfig jsonConfig) throws NestableRuntimeException {
        verifyIsNull();
        if (map instanceof JSONObject) {
            return setInternal(str, map, jsonConfig);
        }
        return element(str, (Map) fromObject(map, jsonConfig), jsonConfig);
    }

    public JSONObject element(String str, Object obj) {
        return element(str, obj, new JsonConfig());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONObject element(String str, Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        verifyIsNull();
        if (str == null) {
            throw new JSONException("Null key.");
        }
        if (obj != null) {
            _setInternal(str, processValue(str, obj, jsonConfig), jsonConfig);
        } else {
            remove(str);
        }
        return this;
    }

    public JSONObject elementOpt(String str, Object obj) {
        return elementOpt(str, obj, new JsonConfig());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONObject elementOpt(String str, Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        verifyIsNull();
        if (str != null && obj != null) {
            element(str, obj, jsonConfig);
        }
        return this;
    }

    @Override // java.util.Map
    public Set entrySet() {
        return Collections.unmodifiableSet(this.properties.entrySet());
    }

    @Override // java.util.Map
    public boolean equals(Object obj) {
        if (obj == this) {
            return true;
        }
        if (obj == null || !(obj instanceof JSONObject)) {
            return false;
        }
        JSONObject jSONObject = (JSONObject) obj;
        if (isNullObject()) {
            return jSONObject.isNullObject();
        }
        if (jSONObject.isNullObject() || jSONObject.size() != size()) {
            return false;
        }
        for (String str : this.properties.keySet()) {
            if (!jSONObject.properties.containsKey(str)) {
                return false;
            }
            Object obj2 = this.properties.get(str);
            Object obj3 = jSONObject.properties.get(str);
            if (JSONNull.getInstance().equals(obj2)) {
                if (!JSONNull.getInstance().equals(obj3)) {
                    return false;
                }
            } else {
                if (JSONNull.getInstance().equals(obj3)) {
                    return false;
                }
                boolean z = obj2 instanceof String;
                if (z && (obj3 instanceof JSONFunction)) {
                    if (!obj2.equals(String.valueOf(obj3))) {
                        return false;
                    }
                } else {
                    boolean z2 = obj2 instanceof JSONFunction;
                    if (z2 && (obj3 instanceof String)) {
                        if (!obj3.equals(String.valueOf(obj2))) {
                            return false;
                        }
                    } else if ((obj2 instanceof JSONObject) && (obj3 instanceof JSONObject)) {
                        if (!obj2.equals(obj3)) {
                            return false;
                        }
                    } else if ((obj2 instanceof JSONArray) && (obj3 instanceof JSONArray)) {
                        if (!obj2.equals(obj3)) {
                            return false;
                        }
                    } else if (z2 && (obj3 instanceof JSONFunction)) {
                        if (!obj2.equals(obj3)) {
                            return false;
                        }
                    } else if (z) {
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
        return true;
    }

    @Override // java.util.Map
    public Object get(Object obj) {
        if (obj instanceof String) {
            return get((String) obj);
        }
        return null;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public Object get(String str) throws NestableRuntimeException {
        verifyIsNull();
        return this.properties.get(str);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public boolean getBoolean(String str) throws NestableRuntimeException {
        verifyIsNull();
        Object obj = get(str);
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
        throw new JSONException("JSONObject[" + JSONUtils.quote(str) + "] is not a Boolean.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public double getDouble(String str) throws NestableRuntimeException {
        verifyIsNull();
        Object obj = get(str);
        if (obj != null) {
            try {
                return obj instanceof Number ? ((Number) obj).doubleValue() : Double.parseDouble((String) obj);
            } catch (Exception unused) {
                throw new JSONException("JSONObject[" + JSONUtils.quote(str) + "] is not a number.");
            }
        }
        throw new JSONException("JSONObject[" + JSONUtils.quote(str) + "] is not a number.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public int getInt(String str) throws NestableRuntimeException {
        verifyIsNull();
        Object obj = get(str);
        if (obj != null) {
            return obj instanceof Number ? ((Number) obj).intValue() : (int) getDouble(str);
        }
        throw new JSONException("JSONObject[" + JSONUtils.quote(str) + "] is not a number.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONArray getJSONArray(String str) throws NestableRuntimeException {
        verifyIsNull();
        Object obj = get(str);
        if (obj != null && (obj instanceof JSONArray)) {
            return (JSONArray) obj;
        }
        throw new JSONException("JSONObject[" + JSONUtils.quote(str) + "] is not a JSONArray.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONObject getJSONObject(String str) throws NestableRuntimeException {
        verifyIsNull();
        Object obj = get(str);
        if (JSONNull.getInstance().equals(obj)) {
            return new JSONObject(true);
        }
        if (obj instanceof JSONObject) {
            return (JSONObject) obj;
        }
        throw new JSONException("JSONObject[" + JSONUtils.quote(str) + "] is not a JSONObject.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public long getLong(String str) throws NestableRuntimeException {
        verifyIsNull();
        Object obj = get(str);
        if (obj != null) {
            return obj instanceof Number ? ((Number) obj).longValue() : (long) getDouble(str);
        }
        throw new JSONException("JSONObject[" + JSONUtils.quote(str) + "] is not a number.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public String getString(String str) throws NestableRuntimeException {
        verifyIsNull();
        Object obj = get(str);
        if (obj != null) {
            return obj.toString();
        }
        throw new JSONException("JSONObject[" + JSONUtils.quote(str) + "] not found.");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public boolean has(String str) throws NestableRuntimeException {
        verifyIsNull();
        return this.properties.containsKey(str);
    }

    @Override // java.util.Map
    public int hashCode() {
        int iHashCode = 19;
        if (isNullObject()) {
            return JSONNull.getInstance().hashCode() + 19;
        }
        for (Map.Entry entry : this.properties.entrySet()) {
            iHashCode += entry.getKey().hashCode() + JSONUtils.hashCode(entry.getValue());
        }
        return iHashCode;
    }

    @Override // net.sf.json.JSON, java.util.List, java.util.Collection
    public boolean isEmpty() {
        return this.properties.isEmpty();
    }

    public boolean isNullObject() {
        return this.nullObject;
    }

    public Iterator keys() {
        verifyIsNull();
        return keySet().iterator();
    }

    @Override // java.util.Map
    public Set keySet() {
        return Collections.unmodifiableSet(this.properties.keySet());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONArray names() throws NestableRuntimeException {
        verifyIsNull();
        JSONArray jSONArray = new JSONArray();
        Iterator itKeys = keys();
        while (itKeys.hasNext()) {
            jSONArray.element(itKeys.next());
        }
        return jSONArray;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONArray names(JsonConfig jsonConfig) throws NestableRuntimeException {
        verifyIsNull();
        JSONArray jSONArray = new JSONArray();
        Iterator itKeys = keys();
        while (itKeys.hasNext()) {
            jSONArray.element(itKeys.next(), jsonConfig);
        }
        return jSONArray;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public Object opt(String str) throws NestableRuntimeException {
        verifyIsNull();
        if (str == null) {
            return null;
        }
        return this.properties.get(str);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public boolean optBoolean(String str) throws NestableRuntimeException {
        verifyIsNull();
        return optBoolean(str, false);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public boolean optBoolean(String str, boolean z) throws NestableRuntimeException {
        verifyIsNull();
        try {
            return getBoolean(str);
        } catch (Exception unused) {
            return z;
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public double optDouble(String str) throws NestableRuntimeException {
        verifyIsNull();
        return optDouble(str, Double.NaN);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public double optDouble(String str, double d) throws NestableRuntimeException {
        verifyIsNull();
        try {
            Object objOpt = opt(str);
            return objOpt instanceof Number ? ((Number) objOpt).doubleValue() : new Double((String) objOpt).doubleValue();
        } catch (Exception unused) {
            return d;
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public int optInt(String str) throws NestableRuntimeException {
        verifyIsNull();
        return optInt(str, 0);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public int optInt(String str, int i) throws NestableRuntimeException {
        verifyIsNull();
        try {
            return getInt(str);
        } catch (Exception unused) {
            return i;
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONArray optJSONArray(String str) throws NestableRuntimeException {
        verifyIsNull();
        Object objOpt = opt(str);
        if (objOpt instanceof JSONArray) {
            return (JSONArray) objOpt;
        }
        return null;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONObject optJSONObject(String str) throws NestableRuntimeException {
        verifyIsNull();
        Object objOpt = opt(str);
        if (objOpt instanceof JSONObject) {
            return (JSONObject) objOpt;
        }
        return null;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public long optLong(String str) throws NestableRuntimeException {
        verifyIsNull();
        return optLong(str, 0L);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public long optLong(String str, long j) throws NestableRuntimeException {
        verifyIsNull();
        try {
            return getLong(str);
        } catch (Exception unused) {
            return j;
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public String optString(String str) throws NestableRuntimeException {
        verifyIsNull();
        return optString(str, "");
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public String optString(String str, String str2) throws NestableRuntimeException {
        verifyIsNull();
        Object objOpt = opt(str);
        return objOpt != null ? objOpt.toString() : str2;
    }

    @Override // java.util.Map
    public Object put(Object obj, Object obj2) {
        if (obj == null) {
            throw new IllegalArgumentException("key is null.");
        }
        Object obj3 = this.properties.get(obj);
        element(String.valueOf(obj), obj2);
        return obj3;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    @Override // java.util.Map
    public void putAll(Map map) throws NestableRuntimeException {
        putAll(map, new JsonConfig());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public void putAll(Map map, JsonConfig jsonConfig) throws NestableRuntimeException {
        if (map instanceof JSONObject) {
            for (Map.Entry entry : map.entrySet()) {
                this.properties.put((String) entry.getKey(), entry.getValue());
            }
            return;
        }
        for (Map.Entry entry2 : map.entrySet()) {
            element(String.valueOf(entry2.getKey()), entry2.getValue(), jsonConfig);
        }
    }

    @Override // java.util.Map
    public Object remove(Object obj) {
        return this.properties.remove(obj);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public Object remove(String str) throws NestableRuntimeException {
        verifyIsNull();
        return this.properties.remove(str);
    }

    @Override // net.sf.json.JSON, java.util.List, java.util.Collection
    public int size() {
        return this.properties.size();
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    public JSONArray toJSONArray(JSONArray jSONArray) throws NestableRuntimeException {
        verifyIsNull();
        if (jSONArray == null || jSONArray.size() == 0) {
            return null;
        }
        JSONArray jSONArray2 = new JSONArray();
        for (int i = 0; i < jSONArray.size(); i++) {
            jSONArray2.element(opt(jSONArray.getString(i)));
        }
        return jSONArray2;
    }

    public String toString() {
        if (isNullObject()) {
            return JSONNull.getInstance().toString();
        }
        try {
            Iterator itKeys = keys();
            StringBuffer stringBuffer = new StringBuffer("{");
            while (itKeys.hasNext()) {
                if (stringBuffer.length() > 1) {
                    stringBuffer.append(',');
                }
                Object next = itKeys.next();
                stringBuffer.append(JSONUtils.quote(next.toString()));
                stringBuffer.append(':');
                stringBuffer.append(JSONUtils.valueToString(this.properties.get(next)));
            }
            stringBuffer.append(DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE);
            return stringBuffer.toString();
        } catch (Exception unused) {
            return null;
        }
    }

    @Override // net.sf.json.JSON
    public String toString(int i) {
        if (isNullObject()) {
            return JSONNull.getInstance().toString();
        }
        if (i == 0) {
            return toString();
        }
        return toString(i, 0);
    }

    @Override // net.sf.json.JSON
    public String toString(int i, int i2) {
        if (isNullObject()) {
            return JSONNull.getInstance().toString();
        }
        int size = size();
        if (size == 0) {
            return "{}";
        }
        if (i == 0) {
            return toString();
        }
        Iterator itKeys = keys();
        StringBuffer stringBuffer = new StringBuffer("{");
        int i3 = i2 + i;
        if (size == 1) {
            Object next = itKeys.next();
            stringBuffer.append(JSONUtils.quote(next.toString()));
            stringBuffer.append(": ");
            stringBuffer.append(JSONUtils.valueToString(this.properties.get(next), i, i2));
        } else {
            while (true) {
                if (!itKeys.hasNext()) {
                    break;
                }
                Object next2 = itKeys.next();
                if (stringBuffer.length() > 1) {
                    stringBuffer.append(",\n");
                } else {
                    stringBuffer.append('\n');
                }
                for (int i4 = 0; i4 < i3; i4++) {
                    stringBuffer.append(' ');
                }
                stringBuffer.append(JSONUtils.quote(next2.toString()));
                stringBuffer.append(": ");
                stringBuffer.append(JSONUtils.valueToString(this.properties.get(next2), i, i3));
            }
            if (stringBuffer.length() > 1) {
                stringBuffer.append('\n');
                for (int i5 = 0; i5 < i2; i5++) {
                    stringBuffer.append(' ');
                }
            }
            for (int i6 = 0; i6 < i2; i6++) {
                stringBuffer.insert(0, ' ');
            }
        }
        stringBuffer.append(DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE);
        return stringBuffer.toString();
    }

    @Override // java.util.Map
    public Collection values() {
        return Collections.unmodifiableCollection(this.properties.values());
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    @Override // net.sf.json.JSON
    public Writer write(Writer writer) throws NestableRuntimeException {
        try {
            if (isNullObject()) {
                writer.write(JSONNull.getInstance().toString());
                return writer;
            }
            Iterator itKeys = keys();
            writer.write(ParseException.INVALID_ACL);
            boolean z = false;
            while (itKeys.hasNext()) {
                if (z) {
                    writer.write(44);
                }
                Object next = itKeys.next();
                writer.write(JSONUtils.quote(next.toString()));
                writer.write(58);
                Object obj = this.properties.get(next);
                if (obj instanceof JSONObject) {
                    ((JSONObject) obj).write(writer);
                } else if (obj instanceof JSONArray) {
                    ((JSONArray) obj).write(writer);
                } else {
                    writer.write(JSONUtils.valueToString(obj));
                }
                z = true;
            }
            writer.write(ParseException.INVALID_EMAIL_ADDRESS);
            return writer;
        } catch (IOException e) {
            throw new JSONException(e);
        }
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private JSONObject _accumulate(String str, Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        if (isNullObject()) {
            throw new JSONException("Can't accumulate on null object");
        }
        if (!has(str)) {
            setInternal(str, obj, jsonConfig);
        } else {
            Object objOpt = opt(str);
            if (objOpt instanceof JSONArray) {
                ((JSONArray) objOpt).element(obj, jsonConfig);
            } else {
                setInternal(str, new JSONArray().element(objOpt).element(obj, jsonConfig), jsonConfig);
            }
        }
        return this;
    }

    @Override // net.sf.json.AbstractJSON
    protected Object _processValue(Object obj, JsonConfig jsonConfig) {
        if (obj instanceof JSONTokener) {
            return _fromJSONTokener((JSONTokener) obj, jsonConfig);
        }
        if (obj != null && Enum.class.isAssignableFrom(obj.getClass())) {
            return ((Enum) obj).name();
        }
        return super._processValue(obj, jsonConfig);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private JSONObject _setInternal(String str, Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        verifyIsNull();
        if (str == null) {
            throw new JSONException("Null key.");
        }
        if (JSONUtils.isString(obj) && JSONUtils.mayBeJSON(String.valueOf(obj))) {
            this.properties.put(str, obj);
        } else if (CycleDetectionStrategy.IGNORE_PROPERTY_OBJ != obj && CycleDetectionStrategy.IGNORE_PROPERTY_ARR != obj) {
            this.properties.put(str, obj);
        }
        return this;
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private Object processValue(Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        JsonValueProcessor jsonValueProcessorFindJsonValueProcessor;
        if (obj != null && (jsonValueProcessorFindJsonValueProcessor = jsonConfig.findJsonValueProcessor(obj.getClass())) != null) {
            obj = jsonValueProcessorFindJsonValueProcessor.processObjectValue(null, obj, jsonConfig);
            if (!JsonVerifier.isValidJsonValue(obj)) {
                throw new JSONException("Value is not a valid JSON value. " + obj);
            }
        }
        return _processValue(obj, jsonConfig);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private Object processValue(String str, Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        JsonValueProcessor jsonValueProcessorFindJsonValueProcessor;
        if (obj != null && (jsonValueProcessorFindJsonValueProcessor = jsonConfig.findJsonValueProcessor(obj.getClass(), str)) != null) {
            obj = jsonValueProcessorFindJsonValueProcessor.processObjectValue(null, obj, jsonConfig);
            if (!JsonVerifier.isValidJsonValue(obj)) {
                throw new JSONException("Value is not a valid JSON value. " + obj);
            }
        }
        return _processValue(obj, jsonConfig);
    }

    private JSONObject setInternal(String str, Object obj, JsonConfig jsonConfig) {
        return _setInternal(str, processValue(str, obj, jsonConfig), jsonConfig);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    private void verifyIsNull() throws NestableRuntimeException {
        if (isNullObject()) {
            throw new JSONException("null object");
        }
    }
}
