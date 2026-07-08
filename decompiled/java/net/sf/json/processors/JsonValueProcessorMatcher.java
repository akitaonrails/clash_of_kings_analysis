package net.sf.json.processors;

import java.util.Set;

/* JADX INFO: loaded from: classes6.dex */
public abstract class JsonValueProcessorMatcher {
    public static final JsonValueProcessorMatcher DEFAULT = new DefaultJsonValueProcessorMatcher();

    public abstract Object getMatch(Class cls, Set set);

    private static final class DefaultJsonValueProcessorMatcher extends JsonValueProcessorMatcher {
        private DefaultJsonValueProcessorMatcher() {
        }

        @Override // net.sf.json.processors.JsonValueProcessorMatcher
        public Object getMatch(Class cls, Set set) {
            if (cls == null || set == null || !set.contains(cls)) {
                return null;
            }
            return cls;
        }
    }
}
