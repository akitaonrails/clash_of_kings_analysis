package com.amazon.identity.auth.device.endpoint;

import android.text.TextUtils;
import com.amazon.identity.auth.map.device.utils.MAPLog;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.net.ssl.HttpsURLConnection;

/* JADX INFO: loaded from: classes.dex */
public class HttpResponse {
    private static final String LOG_TAG = "HttpResponse";
    private final String responseBody;
    private final int responseCode;
    private final Map<String, String> responseHeaders;

    public static HttpResponse readResponse(HttpsURLConnection httpsURLConnection) throws IOException {
        try {
            return new HttpResponse(ExponentialBackoffHelper.tryGetResponseCode(httpsURLConnection), retrieveResponseBody(httpsURLConnection), retrieveResponseHeaders(httpsURLConnection));
        } finally {
            httpsURLConnection.disconnect();
        }
    }

    private HttpResponse(int i, String str, Map<String, String> map) {
        this.responseCode = i;
        this.responseBody = str;
        this.responseHeaders = map;
    }

    private static String retrieveResponseBody(HttpsURLConnection httpsURLConnection) throws Throwable {
        InputStream errorStream;
        try {
            errorStream = httpsURLConnection.getInputStream();
        } catch (IOException unused) {
            errorStream = httpsURLConnection.getErrorStream();
        }
        if (errorStream == null) {
            return null;
        }
        String inputStreamToString = readInputStreamToString(errorStream);
        MAPLog.pii(LOG_TAG, "Response received", String.format("Request to %s received response %s", httpsURLConnection.getURL().toString(), inputStreamToString));
        return inputStreamToString;
    }

    /* JADX WARN: Removed duplicated region for block: B:50:0x0060 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Unsupported multi-entry loop pattern (BACK_EDGE: B:32:0x0053 -> B:33:0x0058). Please report as a decompilation issue!!! */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static java.lang.String readInputStreamToString(java.io.InputStream r8) throws java.lang.Throwable {
        /*
            java.lang.String r0 = "Cannot close BufferedReader"
            java.lang.String r1 = "Cannot close response stream"
            r2 = 0
            if (r8 != 0) goto L8
            return r2
        L8:
            java.lang.StringBuilder r3 = new java.lang.StringBuilder
            r3.<init>()
            java.io.BufferedReader r4 = new java.io.BufferedReader     // Catch: java.lang.Throwable -> L33 java.io.IOException -> L37
            java.io.InputStreamReader r5 = new java.io.InputStreamReader     // Catch: java.lang.Throwable -> L33 java.io.IOException -> L37
            java.lang.String r6 = "UTF-8"
            r5.<init>(r8, r6)     // Catch: java.lang.Throwable -> L33 java.io.IOException -> L37
            r4.<init>(r5)     // Catch: java.lang.Throwable -> L33 java.io.IOException -> L37
        L19:
            java.lang.String r2 = r4.readLine()     // Catch: java.io.IOException -> L31 java.lang.Throwable -> L5d
            if (r2 == 0) goto L23
            r3.append(r2)     // Catch: java.io.IOException -> L31 java.lang.Throwable -> L5d
            goto L19
        L23:
            r4.close()     // Catch: java.io.IOException -> L27
            goto L2d
        L27:
            r2 = move-exception
            java.lang.String r4 = com.amazon.identity.auth.device.endpoint.HttpResponse.LOG_TAG
            com.amazon.identity.auth.map.device.utils.MAPLog.e(r4, r0, r2)
        L2d:
            r8.close()     // Catch: java.io.IOException -> L52
            goto L58
        L31:
            r2 = move-exception
            goto L3b
        L33:
            r3 = move-exception
            r4 = r2
            r2 = r3
            goto L5e
        L37:
            r4 = move-exception
            r7 = r4
            r4 = r2
            r2 = r7
        L3b:
            java.lang.String r5 = com.amazon.identity.auth.device.endpoint.HttpResponse.LOG_TAG     // Catch: java.lang.Throwable -> L5d
            java.lang.String r6 = "Cannot parse response stream"
            com.amazon.identity.auth.map.device.utils.MAPLog.e(r5, r6, r2)     // Catch: java.lang.Throwable -> L5d
            if (r4 == 0) goto L4e
            r4.close()     // Catch: java.io.IOException -> L48
            goto L4e
        L48:
            r2 = move-exception
            java.lang.String r4 = com.amazon.identity.auth.device.endpoint.HttpResponse.LOG_TAG
            com.amazon.identity.auth.map.device.utils.MAPLog.e(r4, r0, r2)
        L4e:
            r8.close()     // Catch: java.io.IOException -> L52
            goto L58
        L52:
            r8 = move-exception
            java.lang.String r0 = com.amazon.identity.auth.device.endpoint.HttpResponse.LOG_TAG
            com.amazon.identity.auth.map.device.utils.MAPLog.e(r0, r1, r8)
        L58:
            java.lang.String r8 = r3.toString()
            return r8
        L5d:
            r2 = move-exception
        L5e:
            if (r4 == 0) goto L6a
            r4.close()     // Catch: java.io.IOException -> L64
            goto L6a
        L64:
            r3 = move-exception
            java.lang.String r4 = com.amazon.identity.auth.device.endpoint.HttpResponse.LOG_TAG
            com.amazon.identity.auth.map.device.utils.MAPLog.e(r4, r0, r3)
        L6a:
            r8.close()     // Catch: java.io.IOException -> L6e
            goto L74
        L6e:
            r8 = move-exception
            java.lang.String r0 = com.amazon.identity.auth.device.endpoint.HttpResponse.LOG_TAG
            com.amazon.identity.auth.map.device.utils.MAPLog.e(r0, r1, r8)
        L74:
            throw r2
        */
        throw new UnsupportedOperationException("Method not decompiled: com.amazon.identity.auth.device.endpoint.HttpResponse.readInputStreamToString(java.io.InputStream):java.lang.String");
    }

    private static Map<String, String> retrieveResponseHeaders(HttpURLConnection httpURLConnection) {
        HashMap map = new HashMap();
        for (Map.Entry<String, List<String>> entry : httpURLConnection.getHeaderFields().entrySet()) {
            String strJoin = TextUtils.join(", ", entry.getValue());
            map.put(entry.getKey(), strJoin);
            MAPLog.pii(LOG_TAG, "Header from response: name=" + entry.getKey(), "val=" + strJoin);
        }
        return map;
    }

    public String getRedirectLocation() {
        return this.responseHeaders.get("Location");
    }

    public int getResponseCode() {
        return this.responseCode;
    }

    public String getResponseBody() {
        return this.responseBody;
    }

    public Map<String, String> getResponseHeaders() {
        return this.responseHeaders;
    }
}
