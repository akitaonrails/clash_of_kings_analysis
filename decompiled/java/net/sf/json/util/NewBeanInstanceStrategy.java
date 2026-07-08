package net.sf.json.util;

import java.lang.reflect.Constructor;
import java.lang.reflect.InvocationTargetException;
import net.sf.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public abstract class NewBeanInstanceStrategy {
    public static final NewBeanInstanceStrategy DEFAULT = new DefaultNewBeanInstanceStrategy();

    public abstract Object newInstance(Class cls, JSONObject jSONObject) throws IllegalAccessException, NoSuchMethodException, InstantiationException, SecurityException, InvocationTargetException;

    private static final class DefaultNewBeanInstanceStrategy extends NewBeanInstanceStrategy {
        private static final Object[] EMPTY_ARGS = new Object[0];
        private static final Class[] EMPTY_PARAM_TYPES = new Class[0];

        private DefaultNewBeanInstanceStrategy() {
        }

        @Override // net.sf.json.util.NewBeanInstanceStrategy
        public Object newInstance(Class cls, JSONObject jSONObject) throws IllegalAccessException, NoSuchMethodException, InstantiationException, SecurityException, InvocationTargetException {
            String string = "";
            if (cls == null) {
                return null;
            }
            Constructor declaredConstructor = cls.getDeclaredConstructor(EMPTY_PARAM_TYPES);
            declaredConstructor.setAccessible(true);
            try {
                return declaredConstructor.newInstance(EMPTY_ARGS);
            } catch (InstantiationException e) {
                try {
                    if (e.getCause() != null) {
                        string = new StringBuffer("\n").append(e.getCause().getMessage()).toString();
                    }
                } catch (Throwable unused) {
                }
                throw new InstantiationException(new StringBuffer("Instantiation of \"").append(cls).append("\" failed. It's probably because class is an interface, abstract class, array class, primitive type or void.").append(string).toString());
            }
        }
    }
}
