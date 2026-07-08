package com.thetransactioncompany.jsonrpc2;

import com.facebook.internal.NativeProtocol;
import com.google.firebase.analytics.FirebaseAnalytics;
import java.util.List;
import java.util.Map;
import net.minidev.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class JSONRPC2Request extends JSONRPC2Message {
    private Object id;
    private String method;
    private Map<String, Object> namedParams;
    private List<Object> positionalParams;

    public static JSONRPC2Request parse(String str) throws JSONRPC2ParseException {
        return parse(str, false, false, false);
    }

    public static JSONRPC2Request parse(String str, boolean z) throws JSONRPC2ParseException {
        return parse(str, z, false, false);
    }

    public static JSONRPC2Request parse(String str, boolean z, boolean z2) throws JSONRPC2ParseException {
        return parse(str, z, z2, false);
    }

    public static JSONRPC2Request parse(String str, boolean z, boolean z2, boolean z3) throws JSONRPC2ParseException {
        return new JSONRPC2Parser(z, z2, z3).parseJSONRPC2Request(str);
    }

    public JSONRPC2Request(String str, Object obj) {
        setMethod(str);
        setID(obj);
    }

    public JSONRPC2Request(String str, List<Object> list, Object obj) {
        setMethod(str);
        setPositionalParams(list);
        setID(obj);
    }

    public JSONRPC2Request(String str, Map<String, Object> map, Object obj) {
        setMethod(str);
        setNamedParams(map);
        setID(obj);
    }

    public String getMethod() {
        return this.method;
    }

    public void setMethod(String str) {
        if (str == null) {
            throw new IllegalArgumentException("The method name must not be null");
        }
        this.method = str;
    }

    public JSONRPC2ParamsType getParamsType() {
        List<Object> list = this.positionalParams;
        if (list == null && this.namedParams == null) {
            return JSONRPC2ParamsType.NO_PARAMS;
        }
        if (list != null) {
            return JSONRPC2ParamsType.ARRAY;
        }
        if (this.namedParams != null) {
            return JSONRPC2ParamsType.OBJECT;
        }
        return JSONRPC2ParamsType.NO_PARAMS;
    }

    /* JADX INFO: renamed from: com.thetransactioncompany.jsonrpc2.JSONRPC2Request$1, reason: invalid class name */
    static /* synthetic */ class AnonymousClass1 {
        static final /* synthetic */ int[] $SwitchMap$com$thetransactioncompany$jsonrpc2$JSONRPC2ParamsType;

        static {
            int[] iArr = new int[JSONRPC2ParamsType.values().length];
            $SwitchMap$com$thetransactioncompany$jsonrpc2$JSONRPC2ParamsType = iArr;
            try {
                iArr[JSONRPC2ParamsType.ARRAY.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$com$thetransactioncompany$jsonrpc2$JSONRPC2ParamsType[JSONRPC2ParamsType.OBJECT.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
        }
    }

    @Deprecated
    public Object getParams() {
        int i = AnonymousClass1.$SwitchMap$com$thetransactioncompany$jsonrpc2$JSONRPC2ParamsType[getParamsType().ordinal()];
        if (i == 1) {
            return this.positionalParams;
        }
        if (i != 2) {
            return null;
        }
        return this.namedParams;
    }

    public List<Object> getPositionalParams() {
        return this.positionalParams;
    }

    public Map<String, Object> getNamedParams() {
        return this.namedParams;
    }

    @Deprecated
    public void setParams(Object obj) {
        if (obj == null) {
            this.positionalParams = null;
            this.namedParams = null;
        } else if (obj instanceof List) {
            this.positionalParams = (List) obj;
        } else {
            if (obj instanceof Map) {
                this.namedParams = (Map) obj;
                return;
            }
            throw new IllegalArgumentException("The request parameters must be of type List, Map or null");
        }
    }

    public void setPositionalParams(List<Object> list) {
        if (list == null) {
            return;
        }
        this.positionalParams = list;
    }

    public void setNamedParams(Map<String, Object> map) {
        if (map == null) {
            return;
        }
        this.namedParams = map;
    }

    public Object getID() {
        return this.id;
    }

    public void setID(Object obj) {
        if (obj == null || (obj instanceof Boolean) || (obj instanceof Number) || (obj instanceof String)) {
            this.id = obj;
        } else {
            this.id = obj.toString();
        }
    }

    @Override // com.thetransactioncompany.jsonrpc2.JSONRPC2Message
    public JSONObject toJSONObject() {
        JSONObject jSONObject = new JSONObject();
        jSONObject.put(FirebaseAnalytics.Param.METHOD, this.method);
        int i = AnonymousClass1.$SwitchMap$com$thetransactioncompany$jsonrpc2$JSONRPC2ParamsType[getParamsType().ordinal()];
        if (i == 1) {
            jSONObject.put(NativeProtocol.WEB_DIALOG_PARAMS, this.positionalParams);
        } else if (i == 2) {
            jSONObject.put(NativeProtocol.WEB_DIALOG_PARAMS, this.namedParams);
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
