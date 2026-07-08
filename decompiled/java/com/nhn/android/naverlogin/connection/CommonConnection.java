package com.nhn.android.naverlogin.connection;

import android.content.Context;
import android.util.Log;
import com.nhn.android.naverlogin.OAuthLoginDefine;
import com.nhn.android.naverlogin.connection.ResponseData;
import com.nhn.android.naverlogin.util.CookieUtil;
import com.nhn.android.naverlogin.util.DeviceAppInfo;
import javax.net.ssl.SSLPeerUnverifiedException;
import org.apache.http.HttpResponse;
import org.apache.http.client.methods.HttpGet;
import org.apache.http.client.methods.HttpUriRequest;
import org.apache.http.conn.ConnectTimeoutException;
import org.apache.http.conn.params.ConnManagerParams;
import org.apache.http.impl.client.DefaultHttpClient;
import org.apache.http.params.CoreProtocolPNames;
import org.apache.http.params.HttpConnectionParams;
import org.apache.http.params.HttpParams;

/* JADX WARN: Classes with same name are omitted, all sources:
  classes5.dex
  com-hcg-cok-gp-762862-75458277-2fa9274302fb15c77bf0c84b9fa674ce.apk:3rdparty_login_library_android_4.1.4_source.jar:com/nhn/android/naverlogin/connection/CommonConnection.class
 */
/* JADX INFO: loaded from: classes5.dex */
public class CommonConnection {
    private static final String TAG = "NaverLoginOAuth|CommonConnection";
    protected static boolean mCancel;
    protected static DefaultHttpClient mHttpClient;

    public static ResponseData request(Context context, String str, String str2, String str3) {
        return request(context, str, str2, str3, false);
    }

    public static ResponseData request(Context context, String str, String str2, String str3, String str4) {
        return request(context, str, str2, str3, str4, false);
    }

    public static ResponseData request(Context context, String str, String str2, String str3, boolean z) {
        return request(context, str, str2, str3, null, z);
    }

    public static ResponseData request(Context context, String str, String str2, String str3, String str4, boolean z) {
        DefaultHttpClient defaultHttpClient;
        HttpResponse httpResponseExecute;
        ResponseData responseData = new ResponseData();
        synchronized (CommonConnection.class) {
            if (!z) {
                if (mHttpClient != null) {
                    responseData.setResultCode(ResponseData.ResponseDataStat.BUSY, "HttpClient already in use.");
                    return responseData;
                }
            }
            if (OAuthLoginDefine.DEVELOPER_VERSION) {
                Log.d(TAG, "request url : " + str);
            }
            if (str != null && str.length() != 0) {
                if (z) {
                    if (str3 != null && str3.length() > 0) {
                        defaultHttpClient = getDefaultHttpClient(str3);
                    } else {
                        defaultHttpClient = getDefaultHttpClient(context);
                    }
                } else {
                    if (str3 != null && str3.length() > 0) {
                        mHttpClient = getDefaultHttpClient(str3);
                    } else {
                        mHttpClient = getDefaultHttpClient(context);
                    }
                    defaultHttpClient = null;
                }
                mCancel = false;
                try {
                    HttpGet httpGet = new HttpGet(str);
                    if (str2 != null && str2.length() > 0) {
                        httpGet.addHeader("Cookie", str2);
                    }
                    if (str4 != null) {
                        httpGet.removeHeaders("Authorization");
                        httpGet.setHeader("Authorization", str4);
                        if (OAuthLoginDefine.DEVELOPER_VERSION) {
                            Log.d(TAG, "header:" + str4);
                        }
                    }
                    if (z) {
                        httpResponseExecute = defaultHttpClient.execute((HttpUriRequest) httpGet);
                    } else {
                        httpResponseExecute = mHttpClient.execute((HttpUriRequest) httpGet);
                    }
                } catch (SSLPeerUnverifiedException e) {
                    responseData.setResultCode(ResponseData.ResponseDataStat.NO_PEER_CERTIFICATE, e.getMessage());
                    e.printStackTrace();
                    httpResponseExecute = null;
                } catch (ConnectTimeoutException e2) {
                    responseData.setResultCode(ResponseData.ResponseDataStat.CONNECTION_TIMEOUT, e2.getMessage());
                    e2.printStackTrace();
                    httpResponseExecute = null;
                } catch (Exception e3) {
                    responseData.setResultCode(ResponseData.ResponseDataStat.CONNECTION_FAIL, e3.getMessage());
                    e3.printStackTrace();
                    httpResponseExecute = null;
                }
                if (httpResponseExecute != null) {
                    try {
                        responseData.setResponseData(httpResponseExecute, CookieUtil.getCookie(httpResponseExecute));
                    } catch (Exception e4) {
                        responseData.setResultCode(ResponseData.ResponseDataStat.FAIL, "setResponseData() on request() failed :" + e4.getMessage());
                        e4.printStackTrace();
                    }
                }
                try {
                    try {
                        if (z) {
                            defaultHttpClient.getConnectionManager().shutdown();
                        } else {
                            mHttpClient.getConnectionManager().shutdown();
                        }
                    } catch (Exception e5) {
                        e5.printStackTrace();
                        if (!z) {
                        }
                    }
                    if (!z) {
                        mHttpClient = null;
                    }
                    if (!mCancel) {
                        return responseData;
                    }
                    ResponseData responseData2 = new ResponseData();
                    responseData2.setResultCode(ResponseData.ResponseDataStat.CANCEL, "User cancel");
                    return responseData2;
                } catch (Throwable th) {
                    if (!z) {
                        mHttpClient = null;
                    }
                    throw th;
                }
            }
            responseData.setResultCode(ResponseData.ResponseDataStat.URL_ERROR, "strRequestUrl is null");
            return responseData;
        }
    }

    public static DefaultHttpClient getDefaultHttpClient(Context context) {
        return getDefaultHttpClient(DeviceAppInfo.getBaseInstance().getUserAgent(context));
    }

    protected static DefaultHttpClient getDefaultHttpClient(String str) {
        DefaultHttpClient defaultHttpClient = getDefaultHttpClient();
        defaultHttpClient.getParams().setParameter(CoreProtocolPNames.USER_AGENT, str);
        if (OAuthLoginDefine.DEVELOPER_VERSION) {
            Log.d(TAG, "user-agent:" + str);
        }
        return defaultHttpClient;
    }

    private static DefaultHttpClient getDefaultHttpClient() {
        DefaultHttpClient defaultHttpClient = new DefaultHttpClient();
        HttpParams params = defaultHttpClient.getParams();
        HttpConnectionParams.setConnectionTimeout(params, OAuthLoginDefine.TIMEOUT);
        HttpConnectionParams.setSoTimeout(params, OAuthLoginDefine.TIMEOUT);
        ConnManagerParams.setTimeout(params, OAuthLoginDefine.TIMEOUT);
        return defaultHttpClient;
    }

    public static boolean isBusy() {
        return mHttpClient != null;
    }

    public static void cancel() {
        mCancel = true;
        if (mHttpClient != null) {
            Log.e(TAG, "httpclient operation canceled (shutdown)");
            mHttpClient.getConnectionManager().shutdown();
            mHttpClient = null;
        }
    }
}
