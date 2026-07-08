package com.thetransactioncompany.jsonrpc2;

import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.facebook.internal.NativeProtocol;
import com.google.firebase.analytics.FirebaseAnalytics;
import java.util.List;
import java.util.Map;
import net.minidev.json.parser.ContainerFactory;
import net.minidev.json.parser.JSONParser;
import net.minidev.json.parser.ParseException;

/* JADX INFO: loaded from: classes3.dex */
public class JSONRPC2Parser {
    private boolean ignoreVersion;
    private boolean parseNonStdAttributes;
    private final JSONParser parser;
    private boolean preserveOrder;

    public JSONRPC2Parser() {
        this(false, false, false);
    }

    public JSONRPC2Parser(boolean z) {
        this(z, false, false);
    }

    public JSONRPC2Parser(boolean z, boolean z2) {
        this(z, z2, false);
    }

    public JSONRPC2Parser(boolean z, boolean z2, boolean z3) {
        this.parser = new JSONParser(960);
        this.preserveOrder = z;
        this.ignoreVersion = z2;
        this.parseNonStdAttributes = z3;
    }

    private Map<String, Object> parseJSONObject(String str) throws JSONRPC2ParseException {
        Object obj;
        if (str.trim().length() == 0) {
            throw new JSONRPC2ParseException("Invalid JSON: Empty string", 1, str);
        }
        try {
            if (this.preserveOrder) {
                obj = this.parser.parse(str, ContainerFactory.FACTORY_ORDERED);
            } else {
                obj = this.parser.parse(str);
            }
            if (obj instanceof List) {
                throw new JSONRPC2ParseException("JSON-RPC 2.0 batch requests/notifications not supported", str);
            }
            if (!(obj instanceof Map)) {
                throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 message: Message must be a JSON object", str);
            }
            return (Map) obj;
        } catch (ParseException unused) {
            throw new JSONRPC2ParseException("Invalid JSON", 1, str);
        }
    }

    private static void ensureVersion2(Object obj, String str) throws JSONRPC2ParseException {
        if (obj == null) {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0: Version string missing", str);
        }
        if (!(obj instanceof String)) {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0: Version not a JSON string", str);
        }
        if (!obj.equals("2.0")) {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0: Version must be \"2.0\"", str);
        }
    }

    public JSONRPC2Message parseJSONRPC2Message(String str) throws JSONRPC2ParseException {
        try {
            return parseJSONRPC2Request(str);
        } catch (JSONRPC2ParseException e) {
            if (e.getCauseType() == 1) {
                throw e;
            }
            try {
                return parseJSONRPC2Notification(str);
            } catch (JSONRPC2ParseException e2) {
                if (e2.getCauseType() == 1) {
                    throw e2;
                }
                try {
                    return parseJSONRPC2Response(str);
                } catch (JSONRPC2ParseException e3) {
                    if (e3.getCauseType() == 1) {
                        throw e3;
                    }
                    throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 message", 0, str);
                }
            }
        }
    }

    public JSONRPC2Request parseJSONRPC2Request(String str) throws JSONRPC2ParseException {
        JSONRPC2Request jSONRPC2Request;
        Map<String, Object> jSONObject = parseJSONObject(str);
        Object objRemove = jSONObject.remove("jsonrpc");
        if (!this.ignoreVersion) {
            ensureVersion2(objRemove, str);
        }
        Object objRemove2 = jSONObject.remove(FirebaseAnalytics.Param.METHOD);
        if (objRemove2 == null) {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 request: Method name missing", str);
        }
        if (!(objRemove2 instanceof String)) {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 request: Method name not a JSON string", str);
        }
        String str2 = (String) objRemove2;
        if (str2.length() == 0) {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 request: Method name is an empty string", str);
        }
        if (!jSONObject.containsKey("id")) {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 request: Missing identifier", str);
        }
        Object objRemove3 = jSONObject.remove("id");
        if (objRemove3 != null && !(objRemove3 instanceof Number) && !(objRemove3 instanceof Boolean) && !(objRemove3 instanceof String)) {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 request: Identifier not a JSON scalar", str);
        }
        Object objRemove4 = jSONObject.remove(NativeProtocol.WEB_DIALOG_PARAMS);
        if (objRemove4 == null) {
            jSONRPC2Request = new JSONRPC2Request(str2, objRemove3);
        } else if (objRemove4 instanceof List) {
            jSONRPC2Request = new JSONRPC2Request(str2, (List<Object>) objRemove4, objRemove3);
        } else if (objRemove4 instanceof Map) {
            jSONRPC2Request = new JSONRPC2Request(str2, (Map<String, Object>) objRemove4, objRemove3);
        } else {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 request: Method parameters have unexpected JSON type", str);
        }
        if (this.parseNonStdAttributes) {
            for (Map.Entry<String, Object> entry : jSONObject.entrySet()) {
                jSONRPC2Request.appendNonStdAttribute(entry.getKey(), entry.getValue());
            }
        }
        return jSONRPC2Request;
    }

    public JSONRPC2Notification parseJSONRPC2Notification(String str) throws JSONRPC2ParseException {
        JSONRPC2Notification jSONRPC2Notification;
        Map<String, Object> jSONObject = parseJSONObject(str);
        Object objRemove = jSONObject.remove("jsonrpc");
        if (!this.ignoreVersion) {
            ensureVersion2(objRemove, str);
        }
        Object objRemove2 = jSONObject.remove(FirebaseAnalytics.Param.METHOD);
        if (objRemove2 == null) {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 notification: Method name missing", str);
        }
        if (!(objRemove2 instanceof String)) {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 notification: Method name not a JSON string", str);
        }
        String str2 = (String) objRemove2;
        if (str2.length() == 0) {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 notification: Method name is an empty string", str);
        }
        Object obj = jSONObject.get(NativeProtocol.WEB_DIALOG_PARAMS);
        if (obj == null) {
            jSONRPC2Notification = new JSONRPC2Notification(str2);
        } else if (obj instanceof List) {
            jSONRPC2Notification = new JSONRPC2Notification(str2, (List<Object>) obj);
        } else if (obj instanceof Map) {
            jSONRPC2Notification = new JSONRPC2Notification(str2, (Map<String, Object>) obj);
        } else {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 notification: Method parameters have unexpected JSON type", str);
        }
        if (this.parseNonStdAttributes) {
            for (Map.Entry<String, Object> entry : jSONObject.entrySet()) {
                jSONRPC2Notification.appendNonStdAttribute(entry.getKey(), entry.getValue());
            }
        }
        return jSONRPC2Notification;
    }

    public JSONRPC2Response parseJSONRPC2Response(String str) throws JSONRPC2ParseException {
        JSONRPC2Response jSONRPC2Response;
        Map<String, Object> jSONObject = parseJSONObject(str);
        Object objRemove = jSONObject.remove("jsonrpc");
        if (!this.ignoreVersion) {
            ensureVersion2(objRemove, str);
        }
        Object objRemove2 = jSONObject.remove("id");
        if (objRemove2 != null && !(objRemove2 instanceof Boolean) && !(objRemove2 instanceof Number) && !(objRemove2 instanceof String)) {
            throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 response: Identifier not a JSON scalar", str);
        }
        if (jSONObject.containsKey("result") && !jSONObject.containsKey("error")) {
            jSONRPC2Response = new JSONRPC2Response(jSONObject.remove("result"), objRemove2);
        } else if (!jSONObject.containsKey("result") && jSONObject.containsKey("error")) {
            Object objRemove3 = jSONObject.remove("error");
            if (objRemove3 == null) {
                throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 response: Missing error object", str);
            }
            if (!(objRemove3 instanceof Map)) {
                throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 response: Error object not a JSON object");
            }
            Map map = (Map) objRemove3;
            try {
                try {
                    jSONRPC2Response = new JSONRPC2Response(new JSONRPC2Error(((Long) map.get(AuthorizationResponseParser.CODE)).intValue(), (String) map.get("message"), map.get("data")), objRemove2);
                } catch (Exception unused) {
                    throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 response: Error message missing or not a string", str);
                }
            } catch (Exception unused2) {
                throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 response: Error code missing or not an integer", str);
            }
        } else {
            if (jSONObject.containsKey("result") && jSONObject.containsKey("error")) {
                throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 response: You cannot have result and error at the same time", str);
            }
            if (!jSONObject.containsKey("result") && !jSONObject.containsKey("error")) {
                throw new JSONRPC2ParseException("Invalid JSON-RPC 2.0 response: Neither result nor error specified", str);
            }
            throw new AssertionError();
        }
        if (this.parseNonStdAttributes) {
            for (Map.Entry<String, Object> entry : jSONObject.entrySet()) {
                jSONRPC2Response.appendNonStdAttribute(entry.getKey(), entry.getValue());
            }
        }
        return jSONRPC2Response;
    }

    public void preserveOrder(boolean z) {
        this.preserveOrder = z;
    }

    public boolean preservesOrder() {
        return this.preserveOrder;
    }

    public void ignoreVersion(boolean z) {
        this.ignoreVersion = z;
    }

    public boolean ignoresVersion() {
        return this.ignoreVersion;
    }

    public void parseNonStdAttributes(boolean z) {
        this.parseNonStdAttributes = z;
    }

    public boolean parsesNonStdAttributes() {
        return this.parseNonStdAttributes;
    }
}
