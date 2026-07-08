package net.sf.json.util;

import net.sf.json.JSONArray;
import net.sf.json.JSONException;
import net.sf.json.JSONObject;
import org.apache.commons.lang.exception.NestableRuntimeException;

/* JADX INFO: loaded from: classes6.dex */
public abstract class CycleDetectionStrategy {
    public static final JSONArray IGNORE_PROPERTY_ARR = new JSONArray();
    public static final JSONObject IGNORE_PROPERTY_OBJ = new JSONObject();
    public static final CycleDetectionStrategy LENIENT;
    public static final CycleDetectionStrategy NOPROP;
    public static final CycleDetectionStrategy STRICT;

    public abstract JSONArray handleRepeatedReferenceAsArray(Object obj);

    public abstract JSONObject handleRepeatedReferenceAsObject(Object obj);

    static {
        LENIENT = new LenientCycleDetectionStrategy();
        NOPROP = new LenientNoRefCycleDetectionStrategy();
        STRICT = new StrictCycleDetectionStrategy();
    }

    private static final class LenientCycleDetectionStrategy extends CycleDetectionStrategy {
        private LenientCycleDetectionStrategy() {
        }

        @Override // net.sf.json.util.CycleDetectionStrategy
        public JSONArray handleRepeatedReferenceAsArray(Object obj) {
            return new JSONArray();
        }

        @Override // net.sf.json.util.CycleDetectionStrategy
        public JSONObject handleRepeatedReferenceAsObject(Object obj) {
            return new JSONObject(true);
        }
    }

    private static final class LenientNoRefCycleDetectionStrategy extends CycleDetectionStrategy {
        private LenientNoRefCycleDetectionStrategy() {
        }

        @Override // net.sf.json.util.CycleDetectionStrategy
        public JSONArray handleRepeatedReferenceAsArray(Object obj) {
            return CycleDetectionStrategy.IGNORE_PROPERTY_ARR;
        }

        @Override // net.sf.json.util.CycleDetectionStrategy
        public JSONObject handleRepeatedReferenceAsObject(Object obj) {
            return CycleDetectionStrategy.IGNORE_PROPERTY_OBJ;
        }
    }

    private static final class StrictCycleDetectionStrategy extends CycleDetectionStrategy {
        private StrictCycleDetectionStrategy() {
        }

        /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
        @Override // net.sf.json.util.CycleDetectionStrategy
        public JSONArray handleRepeatedReferenceAsArray(Object obj) throws NestableRuntimeException {
            throw new JSONException("There is a cycle in the hierarchy!");
        }

        /* JADX INFO: Thrown type has an unknown type hierarchy: org.apache.commons.lang.exception.NestableRuntimeException */
        @Override // net.sf.json.util.CycleDetectionStrategy
        public JSONObject handleRepeatedReferenceAsObject(Object obj) throws NestableRuntimeException {
            throw new JSONException("There is a cycle in the hierarchy!");
        }
    }
}
