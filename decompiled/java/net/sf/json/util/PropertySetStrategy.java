package net.sf.json.util;

import java.lang.reflect.Field;
import java.util.Map;
import net.sf.json.JSONException;
import net.sf.json.JsonConfig;
import org.apache.commons.beanutils.PropertyUtils;
import org.apache.commons.lang.exception.NestableRuntimeException;

/* JADX INFO: loaded from: classes6.dex */
public abstract class PropertySetStrategy {
    public static final PropertySetStrategy DEFAULT = new DefaultPropertySetStrategy();

    /* JADX WARN: Byte code manipulation detected: skipped illegal throws declarations: [net.sf.json.JSONException] */
    public abstract void setProperty(Object obj, String str, Object obj2);

    /* JADX WARN: Byte code manipulation detected: skipped illegal throws declarations: [net.sf.json.JSONException] */
    public void setProperty(Object obj, String str, Object obj2, JsonConfig jsonConfig) {
        setProperty(obj, str, obj2);
    }

    private static final class DefaultPropertySetStrategy extends PropertySetStrategy {
        private DefaultPropertySetStrategy() {
        }

        /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
        /* JADX WARN: Byte code manipulation detected: skipped illegal throws declarations: [net.sf.json.JSONException] */
        @Override // net.sf.json.util.PropertySetStrategy
        public void setProperty(Object obj, String str, Object obj2) throws NestableRuntimeException {
            setProperty(obj, str, obj2, new JsonConfig());
        }

        /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
        /* JADX WARN: Byte code manipulation detected: skipped illegal throws declarations: [net.sf.json.JSONException] */
        @Override // net.sf.json.util.PropertySetStrategy
        public void setProperty(Object obj, String str, Object obj2, JsonConfig jsonConfig) throws NestableRuntimeException {
            if (obj instanceof Map) {
                ((Map) obj).put(str, obj2);
                return;
            }
            if (!jsonConfig.isIgnorePublicFields()) {
                try {
                    Field field = obj.getClass().getField(str);
                    if (field != null) {
                        field.set(obj, obj2);
                        return;
                    }
                    return;
                } catch (Exception unused) {
                    _setProperty(obj, str, obj2);
                    return;
                }
            }
            _setProperty(obj, str, obj2);
        }

        /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
        private void _setProperty(Object obj, String str, Object obj2) throws NestableRuntimeException {
            try {
                PropertyUtils.setSimpleProperty(obj, str, obj2);
            } catch (Exception e) {
                throw new JSONException(e);
            }
        }
    }
}
