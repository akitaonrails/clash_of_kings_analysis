package com.thetransactioncompany.jsonrpc2;

import java.util.Map;
import net.minidev.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class JSONRPC2Response extends JSONRPC2Message {
    private Object result = null;
    private JSONRPC2Error error = null;
    private Object id = null;

    public static JSONRPC2Response parse(String str) throws JSONRPC2ParseException {
        return parse(str, false, false, false);
    }

    public static JSONRPC2Response parse(String str, boolean z) throws JSONRPC2ParseException {
        return parse(str, z, false, false);
    }

    public static JSONRPC2Response parse(String str, boolean z, boolean z2) throws JSONRPC2ParseException {
        return parse(str, z, z2, false);
    }

    public static JSONRPC2Response parse(String str, boolean z, boolean z2, boolean z3) throws JSONRPC2ParseException {
        return new JSONRPC2Parser(z, z2, z3).parseJSONRPC2Response(str);
    }

    public JSONRPC2Response(Object obj, Object obj2) {
        setResult(obj);
        setID(obj2);
    }

    public JSONRPC2Response(Object obj) {
        setResult(null);
        setID(obj);
    }

    public JSONRPC2Response(JSONRPC2Error jSONRPC2Error, Object obj) {
        setError(jSONRPC2Error);
        setID(obj);
    }

    public void setResult(Object obj) {
        this.result = obj;
        this.error = null;
    }

    public Object getResult() {
        return this.result;
    }

    public void setError(JSONRPC2Error jSONRPC2Error) {
        if (jSONRPC2Error == null) {
            throw new IllegalArgumentException("The error object cannot be null");
        }
        this.error = jSONRPC2Error;
        this.result = null;
    }

    public JSONRPC2Error getError() {
        return this.error;
    }

    public boolean indicatesSuccess() {
        return this.error == null;
    }

    public void setID(Object obj) {
        if (obj == null || (obj instanceof Boolean) || (obj instanceof Number) || (obj instanceof String)) {
            this.id = obj;
        } else {
            this.id = obj.toString();
        }
    }

    public Object getID() {
        return this.id;
    }

    @Override // com.thetransactioncompany.jsonrpc2.JSONRPC2Message
    public JSONObject toJSONObject() {
        JSONObject jSONObject = new JSONObject();
        JSONRPC2Error jSONRPC2Error = this.error;
        if (jSONRPC2Error != null) {
            jSONObject.put("error", jSONRPC2Error.toJSONObject());
        } else {
            jSONObject.put("result", this.result);
        }
        jSONObject.put("id", this.id);
        jSONObject.put("jsonrpc", "2.0");
        Map<String, Object> nonStdAttributes = getNonStdAttributes();
        if (nonStdAttributes != null) {
            for (Map.Entry<String, Object> entry : nonStdAttributes.entrySet()) {
                jSONObject.put(entry.getKey(), entry.getValue());
            }
        }
        return jSONObject;
    }
}
