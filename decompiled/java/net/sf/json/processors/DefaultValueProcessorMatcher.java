package net.sf.json.processors;

import java.util.Set;

/* JADX INFO: loaded from: classes6.dex */
public abstract class DefaultValueProcessorMatcher {
    public static final DefaultValueProcessorMatcher DEFAULT = new DefaultDefaultValueProcessorMatcher();

    public abstract Object getMatch(Class cls, Set set);

    private static final class DefaultDefaultValueProcessorMatcher extends DefaultValueProcessorMatcher {
        private DefaultDefaultValueProcessorMatcher() {
        }

        @Override // net.sf.json.processors.DefaultValueProcessorMatcher
        public Object getMatch(Class cls, Set set) {
            if (cls == null || set == null || !set.contains(cls)) {
                return null;
            }
            return cls;
        }
    }
}
