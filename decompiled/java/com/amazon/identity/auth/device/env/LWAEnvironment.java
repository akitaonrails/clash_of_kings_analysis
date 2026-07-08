package com.amazon.identity.auth.device.env;

import android.content.Context;
import com.amazon.identity.auth.device.dataobject.AppInfo;
import javax.net.ssl.HttpsURLConnection;

/* JADX INFO: loaded from: classes.dex */
public class LWAEnvironment {
    public static boolean isProd() {
        return true;
    }

    public static void overrideHTTPSConnectionSecurity(HttpsURLConnection httpsURLConnection) {
    }

    public static synchronized AbstractEndpointDomainBuilder getEndpointDomainBuilder(Context context, AppInfo appInfo) {
        return new ProdEndpointDomainBuilder(context, appInfo);
    }
}
