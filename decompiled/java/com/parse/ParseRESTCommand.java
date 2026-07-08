package com.parse;

import bolts.Task;
import com.alibaba.fastjson.support.spring.FastJsonJsonView;
import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.parse.http.ParseHttpBody;
import com.parse.http.ParseHttpRequest;
import com.parse.http.ParseHttpResponse;
import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Iterator;
import java.util.Map;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;
import org.json.JSONStringer;

/* JADX INFO: loaded from: classes5.dex */
class ParseRESTCommand extends ParseRequest<JSONObject> {
    static final String HEADER_APPLICATION_ID = "X-Parse-Application-Id";
    static final String HEADER_APP_BUILD_VERSION = "X-Parse-App-Build-Version";
    static final String HEADER_APP_DISPLAY_VERSION = "X-Parse-App-Display-Version";
    static final String HEADER_CLIENT_KEY = "X-Parse-Client-Key";
    static final String HEADER_CLIENT_VERSION = "X-Parse-Client-Version";
    static final String HEADER_INSTALLATION_ID = "X-Parse-Installation-Id";
    private static final String HEADER_MASTER_KEY = "X-Parse-Master-Key";
    static final String HEADER_OS_VERSION = "X-Parse-OS-Version";
    private static final String HEADER_SESSION_TOKEN = "X-Parse-Session-Token";
    private static final String PARAMETER_METHOD_OVERRIDE = "_method";
    static final String USER_AGENT = "User-Agent";
    String httpPath;
    private String installationId;
    final JSONObject jsonParameters;
    private String localId;
    public String masterKey;
    private String operationSetUUID;
    private final String sessionToken;

    private static LocalIdManager getLocalIdManager() {
        return ParseCorePlugins.getInstance().getLocalIdManager();
    }

    static abstract class Init<T extends Init<T>> {
        private String httpPath;
        private String installationId;
        private JSONObject jsonParameters;
        private String localId;
        public String masterKey;
        private ParseHttpRequest.Method method = ParseHttpRequest.Method.GET;
        private String operationSetUUID;
        private String sessionToken;

        abstract T self();

        Init() {
        }

        public T sessionToken(String str) {
            this.sessionToken = str;
            return (T) self();
        }

        public T installationId(String str) {
            this.installationId = str;
            return (T) self();
        }

        public T masterKey(String str) {
            this.masterKey = str;
            return (T) self();
        }

        public T method(ParseHttpRequest.Method method) {
            this.method = method;
            return (T) self();
        }

        public T httpPath(String str) {
            this.httpPath = str;
            return (T) self();
        }

        public T jsonParameters(JSONObject jSONObject) {
            this.jsonParameters = jSONObject;
            return (T) self();
        }

        public T operationSetUUID(String str) {
            this.operationSetUUID = str;
            return (T) self();
        }

        public T localId(String str) {
            this.localId = str;
            return (T) self();
        }
    }

    public static class Builder extends Init<Builder> {
        /* JADX INFO: Access modifiers changed from: package-private */
        @Override // com.parse.ParseRESTCommand.Init
        public Builder self() {
            return this;
        }

        public ParseRESTCommand build() {
            return new ParseRESTCommand(this);
        }
    }

    public ParseRESTCommand(String str, ParseHttpRequest.Method method, Map<String, ?> map, String str2) {
        this(str, method, map != null ? (JSONObject) NoObjectsEncoder.get().encode(map) : null, str2);
    }

    protected ParseRESTCommand(String str, ParseHttpRequest.Method method, JSONObject jSONObject, String str2) {
        this(str, method, jSONObject, null, str2);
    }

    private ParseRESTCommand(String str, ParseHttpRequest.Method method, JSONObject jSONObject, String str2, String str3) {
        super(method, createUrl(str));
        this.httpPath = str;
        this.jsonParameters = jSONObject;
        this.localId = str2;
        this.sessionToken = str3;
    }

    ParseRESTCommand(Init<?> init) {
        super(((Init) init).method, createUrl(((Init) init).httpPath));
        this.sessionToken = ((Init) init).sessionToken;
        this.installationId = ((Init) init).installationId;
        this.masterKey = init.masterKey;
        this.httpPath = ((Init) init).httpPath;
        this.jsonParameters = ((Init) init).jsonParameters;
        this.operationSetUUID = ((Init) init).operationSetUUID;
        this.localId = ((Init) init).localId;
    }

    public static ParseRESTCommand fromJSONObject(JSONObject jSONObject) {
        String strOptString = jSONObject.optString("httpPath");
        ParseHttpRequest.Method methodFromString = ParseHttpRequest.Method.fromString(jSONObject.optString("httpMethod"));
        String strOptString2 = jSONObject.optString("sessionToken", null);
        return new ParseRESTCommand(strOptString, methodFromString, jSONObject.optJSONObject("parameters"), jSONObject.optString("localId", null), strOptString2);
    }

    void enableRetrying() {
        setMaxRetries(4);
    }

    private static String createUrl(String str) {
        return String.format("%s/1/%s", ParseObject.server, str);
    }

    protected void addAdditionalHeaders(ParseHttpRequest.Builder builder) {
        String str = this.installationId;
        if (str != null) {
            builder.addHeader(HEADER_INSTALLATION_ID, str);
        }
        String str2 = this.sessionToken;
        if (str2 != null) {
            builder.addHeader(HEADER_SESSION_TOKEN, str2);
        }
        String str3 = this.masterKey;
        if (str3 != null) {
            builder.addHeader(HEADER_MASTER_KEY, str3);
        }
    }

    @Override // com.parse.ParseRequest
    protected ParseHttpRequest newRequest(ParseHttpRequest.Method method, String str, ProgressCallback progressCallback) {
        ParseHttpRequest parseHttpRequestNewRequest;
        if (this.jsonParameters != null && method != ParseHttpRequest.Method.POST && method != ParseHttpRequest.Method.PUT) {
            parseHttpRequestNewRequest = super.newRequest(ParseHttpRequest.Method.POST, str, progressCallback);
        } else {
            parseHttpRequestNewRequest = super.newRequest(method, str, progressCallback);
        }
        ParseHttpRequest.Builder builder = new ParseHttpRequest.Builder(parseHttpRequestNewRequest);
        addAdditionalHeaders(builder);
        return builder.build();
    }

    @Override // com.parse.ParseRequest
    protected ParseHttpBody newBody(ProgressCallback progressCallback) {
        JSONObject jSONObject = this.jsonParameters;
        if (jSONObject == null) {
            throw new IllegalArgumentException(String.format("Trying to execute a %s command without body parameters.", this.method.toString()));
        }
        try {
            if (this.method == ParseHttpRequest.Method.GET || this.method == ParseHttpRequest.Method.DELETE) {
                jSONObject = new JSONObject(this.jsonParameters.toString());
                jSONObject.put(PARAMETER_METHOD_OVERRIDE, this.method.toString());
            }
            return new ParseByteArrayHttpBody(jSONObject.toString(), FastJsonJsonView.DEFAULT_CONTENT_TYPE);
        } catch (Exception e) {
            throw new RuntimeException(e.getMessage());
        }
    }

    @Override // com.parse.ParseRequest
    public Task<JSONObject> executeAsync(ParseHttpClient parseHttpClient, ProgressCallback progressCallback, ProgressCallback progressCallback2, Task<Void> task) {
        resolveLocalIds();
        return super.executeAsync(parseHttpClient, progressCallback, progressCallback2, task);
    }

    @Override // com.parse.ParseRequest
    protected Task<JSONObject> onResponseAsync(ParseHttpResponse parseHttpResponse, ProgressCallback progressCallback) {
        InputStream content = null;
        try {
            try {
                content = parseHttpResponse.getContent();
                String str = new String(ParseIOUtils.toByteArray(content));
                ParseIOUtils.closeQuietly(content);
                int statusCode = parseHttpResponse.getStatusCode();
                if (statusCode >= 200 && statusCode < 600) {
                    try {
                        JSONObject jSONObject = new JSONObject(str);
                        if (statusCode >= 400 && statusCode < 500) {
                            return Task.forError(newPermanentException(jSONObject.optInt(AuthorizationResponseParser.CODE), jSONObject.optString("error")));
                        }
                        if (statusCode >= 500) {
                            return Task.forError(newTemporaryException(jSONObject.optInt(AuthorizationResponseParser.CODE), jSONObject.optString("error")));
                        }
                        return Task.forResult(jSONObject);
                    } catch (JSONException e) {
                        return Task.forError(newTemporaryException("bad json response", e));
                    }
                }
                return Task.forError(newPermanentException(-1, str));
            } catch (IOException e2) {
                Task<JSONObject> taskForError = Task.forError(e2);
                ParseIOUtils.closeQuietly(content);
                return taskForError;
            }
        } catch (Throwable th) {
            ParseIOUtils.closeQuietly(content);
            throw th;
        }
    }

    public String getCacheKey() {
        String deterministicString;
        JSONObject jSONObject = this.jsonParameters;
        if (jSONObject != null) {
            try {
                deterministicString = toDeterministicString(jSONObject);
            } catch (JSONException e) {
                throw new RuntimeException(e.getMessage());
            }
        } else {
            deterministicString = "";
        }
        if (this.sessionToken != null) {
            deterministicString = deterministicString + this.sessionToken;
        }
        return String.format("ParseRESTCommand.%s.%s.%s", this.method.toString(), ParseDigestUtils.md5(this.httpPath), ParseDigestUtils.md5(deterministicString));
    }

    static String toDeterministicString(Object obj) throws JSONException {
        JSONStringer jSONStringer = new JSONStringer();
        addToStringer(jSONStringer, obj);
        return jSONStringer.toString();
    }

    private static void addToStringer(JSONStringer jSONStringer, Object obj) throws JSONException {
        if (obj instanceof JSONObject) {
            jSONStringer.object();
            JSONObject jSONObject = (JSONObject) obj;
            Iterator<String> itKeys = jSONObject.keys();
            ArrayList<String> arrayList = new ArrayList();
            while (itKeys.hasNext()) {
                arrayList.add(itKeys.next());
            }
            Collections.sort(arrayList);
            for (String str : arrayList) {
                jSONStringer.key(str);
                addToStringer(jSONStringer, jSONObject.opt(str));
            }
            jSONStringer.endObject();
            return;
        }
        if (obj instanceof JSONArray) {
            JSONArray jSONArray = (JSONArray) obj;
            jSONStringer.array();
            for (int i = 0; i < jSONArray.length(); i++) {
                addToStringer(jSONStringer, jSONArray.get(i));
            }
            jSONStringer.endArray();
            return;
        }
        jSONStringer.value(obj);
    }

    static boolean isValidCommandJSONObject(JSONObject jSONObject) {
        return jSONObject.has("httpPath");
    }

    static boolean isValidOldFormatCommandJSONObject(JSONObject jSONObject) {
        return jSONObject.has("op");
    }

    public JSONObject toJSONObject() {
        JSONObject jSONObject = new JSONObject();
        try {
            String str = this.httpPath;
            if (str != null) {
                jSONObject.put("httpPath", str);
            }
            jSONObject.put("httpMethod", this.method.toString());
            JSONObject jSONObject2 = this.jsonParameters;
            if (jSONObject2 != null) {
                jSONObject.put("parameters", jSONObject2);
            }
            String str2 = this.sessionToken;
            if (str2 != null) {
                jSONObject.put("sessionToken", str2);
            }
            String str3 = this.localId;
            if (str3 != null) {
                jSONObject.put("localId", str3);
            }
            return jSONObject;
        } catch (JSONException e) {
            throw new RuntimeException(e.getMessage());
        }
    }

    public String getSessionToken() {
        return this.sessionToken;
    }

    public String getOperationSetUUID() {
        return this.operationSetUUID;
    }

    void setOperationSetUUID(String str) {
        this.operationSetUUID = str;
    }

    public void setLocalId(String str) {
        this.localId = str;
    }

    public String getLocalId() {
        return this.localId;
    }

    private void maybeChangeServerOperation() throws JSONException {
        String objectId;
        if (this.localId == null || (objectId = getLocalIdManager().getObjectId(this.localId)) == null) {
            return;
        }
        this.localId = null;
        String str = this.httpPath + String.format("/%s", objectId);
        this.httpPath = str;
        this.url = createUrl(str);
        if (this.httpPath.startsWith("classes") && this.method == ParseHttpRequest.Method.POST) {
            this.method = ParseHttpRequest.Method.PUT;
        }
    }

    public void resolveLocalIds() {
        try {
            ArrayList<JSONObject> arrayList = new ArrayList();
            getLocalPointersIn(this.jsonParameters, arrayList);
            for (JSONObject jSONObject : arrayList) {
                String objectId = getLocalIdManager().getObjectId((String) jSONObject.get("localId"));
                if (objectId == null) {
                    throw new IllegalStateException("Tried to serialize a command referencing a new, unsaved object.");
                }
                jSONObject.put("objectId", objectId);
                jSONObject.remove("localId");
            }
            maybeChangeServerOperation();
        } catch (JSONException unused) {
        }
    }

    public void retainLocalIds() {
        if (this.localId != null) {
            getLocalIdManager().retainLocalIdOnDisk(this.localId);
        }
        try {
            ArrayList arrayList = new ArrayList();
            getLocalPointersIn(this.jsonParameters, arrayList);
            Iterator it = arrayList.iterator();
            while (it.hasNext()) {
                getLocalIdManager().retainLocalIdOnDisk((String) ((JSONObject) it.next()).get("localId"));
            }
        } catch (JSONException unused) {
        }
    }

    public void releaseLocalIds() {
        if (this.localId != null) {
            getLocalIdManager().releaseLocalIdOnDisk(this.localId);
        }
        try {
            ArrayList arrayList = new ArrayList();
            getLocalPointersIn(this.jsonParameters, arrayList);
            Iterator it = arrayList.iterator();
            while (it.hasNext()) {
                getLocalIdManager().releaseLocalIdOnDisk((String) ((JSONObject) it.next()).get("localId"));
            }
        } catch (JSONException unused) {
        }
    }

    protected static void getLocalPointersIn(Object obj, ArrayList<JSONObject> arrayList) throws JSONException {
        if (obj instanceof JSONObject) {
            JSONObject jSONObject = (JSONObject) obj;
            if ("Pointer".equals(jSONObject.opt("__type")) && jSONObject.has("localId")) {
                arrayList.add(jSONObject);
                return;
            } else {
                Iterator<String> itKeys = jSONObject.keys();
                while (itKeys.hasNext()) {
                    getLocalPointersIn(jSONObject.get(itKeys.next()), arrayList);
                }
            }
        }
        if (obj instanceof JSONArray) {
            JSONArray jSONArray = (JSONArray) obj;
            for (int i = 0; i < jSONArray.length(); i++) {
                getLocalPointersIn(jSONArray.get(i), arrayList);
            }
        }
    }
}
