package net.sf.json.processors;

import net.sf.json.JSONArray;
import net.sf.json.JSONNull;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes6.dex */
public class DefaultDefaultValueProcessor implements DefaultValueProcessor {
    @Override // net.sf.json.processors.DefaultValueProcessor
    public Object getDefaultValue(Class cls) {
        if (JSONUtils.isArray(cls)) {
            return new JSONArray();
        }
        if (JSONUtils.isNumber(cls)) {
            if (JSONUtils.isDouble(cls)) {
                return new Double(0.0d);
            }
            return new Integer(0);
        }
        if (JSONUtils.isBoolean(cls)) {
            return Boolean.FALSE;
        }
        if (JSONUtils.isString(cls)) {
            return "";
        }
        return JSONNull.getInstance();
    }
}
