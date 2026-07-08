package net.sf.json.processors;

import java.util.Set;

/* JADX INFO: loaded from: classes6.dex */
public abstract class PropertyNameProcessorMatcher {
    public static final PropertyNameProcessorMatcher DEFAULT = new DefaultPropertyNameProcessorMatcher();

    public abstract Object getMatch(Class cls, Set set);

    private static final class DefaultPropertyNameProcessorMatcher extends PropertyNameProcessorMatcher {
        private DefaultPropertyNameProcessorMatcher() {
        }

        @Override // net.sf.json.processors.PropertyNameProcessorMatcher
        public Object getMatch(Class cls, Set set) {
            if (cls == null || set == null || !set.contains(cls)) {
                return null;
            }
            return cls;
        }
    }
}
