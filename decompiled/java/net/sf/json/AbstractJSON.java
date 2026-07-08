package net.sf.json;

import com.google.android.gms.ads.AdError;
import java.lang.ref.SoftReference;
import java.util.HashSet;
import java.util.Iterator;
import java.util.Set;
import net.sf.json.util.JSONUtils;
import net.sf.json.util.JsonEventListener;
import org.apache.commons.lang.exception.NestableRuntimeException;
import org.apache.commons.logging.Log;
import org.apache.commons.logging.LogFactory;

/* JADX INFO: loaded from: classes6.dex */
abstract class AbstractJSON {
    static /* synthetic */ Class class$java$lang$Class;
    static /* synthetic */ Class class$net$sf$json$AbstractJSON;
    private static CycleSet cycleSet = new CycleSet();
    private static final Log log;

    private static class CycleSet extends ThreadLocal {
        private CycleSet() {
        }

        @Override // java.lang.ThreadLocal
        protected Object initialValue() {
            return new SoftReference(new HashSet());
        }

        public Set getSet() {
            Set set = (Set) ((SoftReference) get()).get();
            if (set != null) {
                return set;
            }
            HashSet hashSet = new HashSet();
            set(new SoftReference(hashSet));
            return hashSet;
        }
    }

    AbstractJSON() {
    }

    static {
        Class clsClass$ = class$net$sf$json$AbstractJSON;
        if (clsClass$ == null) {
            clsClass$ = class$("net.sf.json.AbstractJSON");
            class$net$sf$json$AbstractJSON = clsClass$;
        }
        log = LogFactory.getLog(clsClass$);
    }

    static /* synthetic */ Class class$(String str) {
        try {
            return Class.forName(str);
        } catch (ClassNotFoundException e) {
            throw new NoClassDefFoundError(e.getMessage());
        }
    }

    protected static boolean addInstance(Object obj) {
        return getCycleSet().add(obj);
    }

    protected static void fireArrayEndEvent(JsonConfig jsonConfig) {
        if (jsonConfig.isEventTriggeringEnabled()) {
            Iterator it = jsonConfig.getJsonEventListeners().iterator();
            while (it.hasNext()) {
                try {
                    ((JsonEventListener) it.next()).onArrayEnd();
                } catch (RuntimeException e) {
                    log.warn(e);
                }
            }
        }
    }

    protected static void fireArrayStartEvent(JsonConfig jsonConfig) {
        if (jsonConfig.isEventTriggeringEnabled()) {
            Iterator it = jsonConfig.getJsonEventListeners().iterator();
            while (it.hasNext()) {
                try {
                    ((JsonEventListener) it.next()).onArrayStart();
                } catch (RuntimeException e) {
                    log.warn(e);
                }
            }
        }
    }

    protected static void fireElementAddedEvent(int i, Object obj, JsonConfig jsonConfig) {
        if (jsonConfig.isEventTriggeringEnabled()) {
            Iterator it = jsonConfig.getJsonEventListeners().iterator();
            while (it.hasNext()) {
                try {
                    ((JsonEventListener) it.next()).onElementAdded(i, obj);
                } catch (RuntimeException e) {
                    log.warn(e);
                }
            }
        }
    }

    protected static void fireErrorEvent(JSONException jSONException, JsonConfig jsonConfig) {
        if (jsonConfig.isEventTriggeringEnabled()) {
            Iterator it = jsonConfig.getJsonEventListeners().iterator();
            while (it.hasNext()) {
                try {
                    ((JsonEventListener) it.next()).onError(jSONException);
                } catch (RuntimeException e) {
                    log.warn(e);
                }
            }
        }
    }

    protected static void fireObjectEndEvent(JsonConfig jsonConfig) {
        if (jsonConfig.isEventTriggeringEnabled()) {
            Iterator it = jsonConfig.getJsonEventListeners().iterator();
            while (it.hasNext()) {
                try {
                    ((JsonEventListener) it.next()).onObjectEnd();
                } catch (RuntimeException e) {
                    log.warn(e);
                }
            }
        }
    }

    protected static void fireObjectStartEvent(JsonConfig jsonConfig) {
        if (jsonConfig.isEventTriggeringEnabled()) {
            Iterator it = jsonConfig.getJsonEventListeners().iterator();
            while (it.hasNext()) {
                try {
                    ((JsonEventListener) it.next()).onObjectStart();
                } catch (RuntimeException e) {
                    log.warn(e);
                }
            }
        }
    }

    protected static void firePropertySetEvent(String str, Object obj, boolean z, JsonConfig jsonConfig) {
        if (jsonConfig.isEventTriggeringEnabled()) {
            Iterator it = jsonConfig.getJsonEventListeners().iterator();
            while (it.hasNext()) {
                try {
                    ((JsonEventListener) it.next()).onPropertySet(str, obj, z);
                } catch (RuntimeException e) {
                    log.warn(e);
                }
            }
        }
    }

    protected static void fireWarnEvent(String str, JsonConfig jsonConfig) {
        if (jsonConfig.isEventTriggeringEnabled()) {
            Iterator it = jsonConfig.getJsonEventListeners().iterator();
            while (it.hasNext()) {
                try {
                    ((JsonEventListener) it.next()).onWarning(str);
                } catch (RuntimeException e) {
                    log.warn(e);
                }
            }
        }
    }

    protected static void removeInstance(Object obj) {
        getCycleSet().remove(obj);
    }

    /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
    protected Object _processValue(Object obj, JsonConfig jsonConfig) throws NestableRuntimeException {
        if (JSONNull.getInstance().equals(obj)) {
            return JSONNull.getInstance();
        }
        Class clsClass$ = class$java$lang$Class;
        if (clsClass$ == null) {
            clsClass$ = class$("java.lang.Class");
            class$java$lang$Class = clsClass$;
        }
        if (clsClass$.isAssignableFrom(obj.getClass()) || (obj instanceof Class)) {
            return ((Class) obj).getName();
        }
        if (JSONUtils.isFunction(obj)) {
            return obj instanceof String ? JSONFunction.parse((String) obj) : obj;
        }
        if (obj instanceof JSONString) {
            return JSONSerializer.toJSON(obj, jsonConfig);
        }
        if (obj instanceof JSON) {
            return JSONSerializer.toJSON(obj, jsonConfig);
        }
        if (JSONUtils.isArray(obj)) {
            return JSONArray.fromObject(obj, jsonConfig);
        }
        if (JSONUtils.isString(obj)) {
            String strValueOf = String.valueOf(obj);
            if (JSONUtils.hasQuotes(strValueOf)) {
                String strStripQuotes = JSONUtils.stripQuotes(strValueOf);
                return JSONUtils.isFunction(strStripQuotes) ? new StringBuffer(JSONUtils.DOUBLE_QUOTE).append(strStripQuotes).append(JSONUtils.DOUBLE_QUOTE).toString() : strStripQuotes;
            }
            if (JSONUtils.isJsonKeyword(strValueOf, jsonConfig)) {
                return (jsonConfig.isJavascriptCompliant() && AdError.UNDEFINED_DOMAIN.equals(strValueOf)) ? JSONNull.getInstance() : strValueOf;
            }
            if (!JSONUtils.mayBeJSON(strValueOf)) {
                return strValueOf;
            }
            try {
                return JSONSerializer.toJSON((Object) strValueOf, jsonConfig);
            } catch (JSONException unused) {
                return strValueOf;
            }
        }
        if (JSONUtils.isNumber(obj)) {
            JSONUtils.testValidity(obj);
            return JSONUtils.transformNumber((Number) obj);
        }
        if (JSONUtils.isBoolean(obj)) {
            return obj;
        }
        JSONObject jSONObjectFromObject = JSONObject.fromObject(obj, jsonConfig);
        return jSONObjectFromObject.isNullObject() ? JSONNull.getInstance() : jSONObjectFromObject;
    }

    private static Set getCycleSet() {
        return cycleSet.getSet();
    }
}
