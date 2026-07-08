package net.sf.json.processors;

import java.util.Set;

/* JADX INFO: loaded from: classes6.dex */
public abstract class JsonBeanProcessorMatcher {
    public static final JsonBeanProcessorMatcher DEFAULT = new DefaultJsonBeanProcessorMatcher();

    public abstract Object getMatch(Class cls, Set set);

    private static final class DefaultJsonBeanProcessorMatcher extends JsonBeanProcessorMatcher {
        private DefaultJsonBeanProcessorMatcher() {
        }

        @Override // net.sf.json.processors.JsonBeanProcessorMatcher
        public Object getMatch(Class cls, Set set) {
            if (cls == null || set == null || !set.contains(cls)) {
                return null;
            }
            return cls;
        }
    }
}
