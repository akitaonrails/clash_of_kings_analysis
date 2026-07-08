package com.thetransactioncompany.jsonrpc2;

import com.facebook.internal.NativeProtocol;
import com.google.firebase.analytics.FirebaseAnalytics;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import net.minidev.json.JSONAware;
import net.minidev.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public abstract class JSONRPC2Message implements JSONAware {
    private Map<String, Object> nonStdAttributes = null;

    public abstract JSONObject toJSONObject();

    public static JSONRPC2Message parse(String str) throws JSONRPC2ParseException {
        return parse(str, false, false);
    }

    public static JSONRPC2Message parse(String str, boolean z, boolean z2) throws JSONRPC2ParseException {
        return new JSONRPC2Parser(z, z2).parseJSONRPC2Message(str);
    }

    public void appendNonStdAttribute(String str, Object obj) {
        if (str == null || str.equals(FirebaseAnalytics.Param.METHOD) || str.equals("id") || str.equals(NativeProtocol.WEB_DIALOG_PARAMS) || str.equals("result") || str.equals("error") || str.equals("jsonrpc")) {
            throw new IllegalArgumentException("Non-standard attribute name violation");
        }
        if (obj != null && !(obj instanceof Boolean) && !(obj instanceof Number) && !(obj instanceof String) && !(obj instanceof List) && !(obj instanceof Map)) {
            throw new IllegalArgumentException("Illegal non-standard attribute value, must map to a valid JSON type");
        }
        if (this.nonStdAttributes == null) {
            this.nonStdAttributes = new HashMap();
        }
        this.nonStdAttributes.put(str, obj);
    }

    public Object getNonStdAttribute(String str) {
        Map<String, Object> map = this.nonStdAttributes;
        if (map == null) {
            return null;
        }
        return map.get(str);
    }

    public Map<String, Object> getNonStdAttributes() {
        return this.nonStdAttributes;
    }

    @Override // net.minidev.json.JSONAware
    public String toJSONString() {
        return toString();
    }

    public String toString() {
        return toJSONObject().toString();
    }
}
