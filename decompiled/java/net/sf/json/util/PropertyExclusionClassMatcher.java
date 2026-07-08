package net.sf.json.util;

import java.util.Set;

/* JADX INFO: loaded from: classes6.dex */
public abstract class PropertyExclusionClassMatcher {
    public static final PropertyExclusionClassMatcher DEFAULT = new DefaultPropertyExclusionClassMatcher();

    public abstract Object getMatch(Class cls, Set set);

    private static final class DefaultPropertyExclusionClassMatcher extends PropertyExclusionClassMatcher {
        private DefaultPropertyExclusionClassMatcher() {
        }

        @Override // net.sf.json.util.PropertyExclusionClassMatcher
        public Object getMatch(Class cls, Set set) {
            if (cls == null || set == null || !set.contains(cls)) {
                return null;
            }
            return cls;
        }
    }
}
