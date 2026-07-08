package com.amazon.identity.auth.device.endpoint;

import android.text.TextUtils;
import android.util.Pair;
import com.amazon.identity.auth.device.AuthError;
import com.amazon.identity.auth.device.endpoint.Response;
import com.amazon.identity.auth.device.env.LWAEnvironment;
import com.amazon.identity.auth.map.device.utils.MAPLog;
import java.io.IOException;
import java.net.MalformedURLException;
import java.net.ProtocolException;
import java.net.URL;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.TimeUnit;
import javax.net.ssl.HttpsURLConnection;

/* JADX INFO: loaded from: classes.dex */
public abstract class AbstractHTTPSRequest<T extends Response> {
    public static final int HTTPS_TIMEOUT_MILLISECONDS = 30000;
    private static final String LOG_TAG = "com.amazon.identity.auth.device.endpoint.AbstractHTTPSRequest";
    public static final int MAX_NUM_RETRY_ATTEMPTS = 1;
    protected static final String UTF8 = "UTF-8";
    protected boolean mClientRetry;
    private static final int FIRST_RETRY_INTERVAL = (int) TimeUnit.MILLISECONDS.convert(1, TimeUnit.SECONDS);
    private static final int MAX_INTERVAL = (int) TimeUnit.MILLISECONDS.convert(64, TimeUnit.SECONDS);
    protected final List<Pair<String, String>> headers = new ArrayList();
    private final ExponentialBackoffHelper mExpBackoffHelper = new ExponentialBackoffHelper(FIRST_RETRY_INTERVAL, MAX_INTERVAL);

    protected abstract T generateResponse(HttpResponse httpResponse);

    protected abstract String getRequestUrl() throws MalformedURLException;

    protected abstract void initializeHeaders();

    protected void initializePostParams() throws AuthError {
    }

    protected abstract void logRequest();

    protected abstract void setHttpMethod(HttpsURLConnection httpsURLConnection) throws ProtocolException;

    protected void writeBody(HttpsURLConnection httpsURLConnection) throws AuthError, IOException {
    }

    List<Pair<String, String>> getHeaders() {
        return this.headers;
    }

    public final T submit() throws AuthError {
        try {
            initializeHeaders();
            initializePostParams();
            String requestUrl = getRequestUrl();
            this.mClientRetry = ExponentialBackoffHelper.hasBackoffInfo(new URL(requestUrl));
            HttpsURLConnection httpsURLConnectionInitializeHttp = initializeHttp(requestUrl);
            logRequestInfo(httpsURLConnectionInitializeHttp);
            writeBody(httpsURLConnectionInitializeHttp);
            MAPLog.i(LOG_TAG, "Request url: " + httpsURLConnectionInitializeHttp.getURL());
            return (T) retryAndGetResponse(httpsURLConnectionInitializeHttp);
        } catch (MalformedURLException e) {
            MAPLog.e(LOG_TAG, "Invalid URL", e);
            throw new AuthError("MalformedURLException", e, AuthError.ERROR_TYPE.ERROR_BAD_PARAM);
        } catch (IOException e2) {
            MAPLog.e(LOG_TAG, "Received IO error when executing token request:" + e2.toString(), e2);
            throw new AuthError("Received communication error when executing token request", e2, AuthError.ERROR_TYPE.ERROR_IO);
        } catch (IllegalStateException e3) {
            MAPLog.e(LOG_TAG, "Received IllegalStateException error when executing token request:" + e3.toString(), e3);
            throw new AuthError("Received communication error when executing token request", e3, AuthError.ERROR_TYPE.ERROR_COM);
        }
    }

    protected T retryAndGetResponse(HttpsURLConnection httpsURLConnection) throws AuthError, IOException {
        HttpResponse response = null;
        while (this.mExpBackoffHelper.numberOfRetryAttempts() < 1) {
            response = HttpResponse.readResponse(httpsURLConnection);
            String str = LOG_TAG;
            MAPLog.pii(str, "Get response.", "Response code: " + response.getResponseCode());
            if (this.mClientRetry || !ExponentialBackoffHelper.isRetryableErrorCodeSeries(response.getResponseCode())) {
                break;
            }
            MAPLog.w(str, "Connection failed on request attempt " + (this.mExpBackoffHelper.numberOfRetryAttempts() + 1) + " of 1");
            httpsURLConnection = waitAndRetry(getRequestUrl());
        }
        return (T) generateResponse(response);
    }

    protected HttpsURLConnection waitAndRetry(String str) throws AuthError, IOException {
        try {
            Thread.sleep(this.mExpBackoffHelper.nextRetryInterval());
        } catch (InterruptedException e) {
            MAPLog.w(LOG_TAG, "Backoff wait interrupted", e);
        }
        HttpsURLConnection httpsURLConnectionInitializeHttp = initializeHttp(str);
        writeBody(httpsURLConnectionInitializeHttp);
        return httpsURLConnectionInitializeHttp;
    }

    private void logRequestInfo(HttpsURLConnection httpsURLConnection) {
        String str = LOG_TAG;
        MAPLog.pii(str, "Http request method", httpsURLConnection.getRequestMethod());
        Map requestProperties = httpsURLConnection.getRequestProperties();
        if (requestProperties != null) {
            MAPLog.i(str, "Number of Headers : " + requestProperties.size());
            for (Map.Entry entry : requestProperties.entrySet()) {
                String str2 = (String) entry.getKey();
                List list = (List) entry.getValue();
                if (list != null && list.size() > 0) {
                    MAPLog.pii(LOG_TAG, "Header used for request: name=" + str2, "val=" + TextUtils.join(", ", list));
                }
            }
        } else {
            MAPLog.i(str, "No Headers");
        }
        logRequest();
    }

    protected HttpsURLConnection initializeHttp(String str) throws AuthError, IOException {
        URL url = new URL(str);
        ExponentialBackoffHelper.throwIfInBackoffPeriod(url);
        HttpsURLConnection httpsURLConnection = (HttpsURLConnection) url.openConnection();
        LWAEnvironment.overrideHTTPSConnectionSecurity(httpsURLConnection);
        setHttpMethod(httpsURLConnection);
        httpsURLConnection.setConnectTimeout(30000);
        writeHeaders(httpsURLConnection);
        return httpsURLConnection;
    }

    protected void writeHeaders(HttpsURLConnection httpsURLConnection) {
        for (Pair<String, String> pair : this.headers) {
            httpsURLConnection.setRequestProperty((String) pair.first, (String) pair.second);
        }
    }
}
