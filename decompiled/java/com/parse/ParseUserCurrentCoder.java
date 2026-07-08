package com.parse;

import com.parse.ParseObject;
import com.parse.ParseUser;
import java.util.Iterator;
import java.util.Map;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class ParseUserCurrentCoder extends ParseObjectCurrentCoder {
    private static final ParseUserCurrentCoder INSTANCE = new ParseUserCurrentCoder();
    private static final String KEY_AUTH_DATA = "auth_data";
    private static final String KEY_SESSION_TOKEN = "session_token";

    public static ParseUserCurrentCoder get() {
        return INSTANCE;
    }

    ParseUserCurrentCoder() {
    }

    @Override // com.parse.ParseObjectCurrentCoder, com.parse.ParseObjectCoder
    public <T extends ParseObject.State> JSONObject encode(T t, ParseOperationSet parseOperationSet, ParseEncoder parseEncoder) {
        JSONObject jSONObjectEncode = super.encode(t, parseOperationSet, parseEncoder);
        ParseUser.State state = (ParseUser.State) t;
        String strSessionToken = state.sessionToken();
        if (strSessionToken != null) {
            try {
                jSONObjectEncode.put(KEY_SESSION_TOKEN, strSessionToken);
            } catch (JSONException unused) {
                throw new RuntimeException("could not encode value for key: session_token");
            }
        }
        Map<String, Map<String, String>> mapAuthData = state.authData();
        if (mapAuthData.size() > 0) {
            try {
                jSONObjectEncode.put(KEY_AUTH_DATA, parseEncoder.encode(mapAuthData));
            } catch (JSONException unused2) {
                throw new RuntimeException("could not attach key: auth_data");
            }
        }
        return jSONObjectEncode;
    }

    @Override // com.parse.ParseObjectCurrentCoder, com.parse.ParseObjectCoder
    public <T extends ParseObject.State.Init<?>> T decode(T t, JSONObject jSONObject, ParseDecoder parseDecoder) {
        ParseUser.State.Builder builder = (ParseUser.State.Builder) t;
        String strOptString = jSONObject.optString(KEY_SESSION_TOKEN, null);
        if (strOptString != null) {
            builder.sessionToken(strOptString);
            jSONObject.remove(KEY_SESSION_TOKEN);
        }
        JSONObject jSONObjectOptJSONObject = jSONObject.optJSONObject(KEY_AUTH_DATA);
        if (jSONObjectOptJSONObject != null) {
            try {
                Iterator<String> itKeys = jSONObjectOptJSONObject.keys();
                while (itKeys.hasNext()) {
                    String next = itKeys.next();
                    if (!jSONObjectOptJSONObject.isNull(next)) {
                        builder.putAuthData(next, (Map) ParseDecoder.get().decode(jSONObjectOptJSONObject.getJSONObject(next)));
                    }
                }
                jSONObject.remove(KEY_AUTH_DATA);
            } catch (JSONException e) {
                throw new RuntimeException(e);
            }
        }
        return (T) super.decode(t, jSONObject, parseDecoder);
    }
}
