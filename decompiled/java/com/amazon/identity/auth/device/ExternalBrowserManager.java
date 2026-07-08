package com.amazon.identity.auth.device;

import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import com.amazon.identity.auth.device.AuthError;
import com.amazon.identity.auth.map.device.utils.MAPLog;
import com.google.android.gms.drive.DriveFile;

/* JADX INFO: loaded from: classes.dex */
public class ExternalBrowserManager {
    private static final String BROWSER_ID_SUFFIX = ".amazon.auth";
    private static final String LOG_TAG = "com.amazon.identity.auth.device.ExternalBrowserManager";

    public void openUrl(AbstractRequest abstractRequest, String str, Context context) throws AuthError {
        CompatibilityUtil.assertCorrectManifestIntegration(context);
        Intent intent = getIntent(str, context);
        MAPLog.i(LOG_TAG, "Starting External Browser");
        try {
            abstractRequest.onStart();
            context.startActivity(intent);
        } catch (Exception e) {
            MAPLog.e(LOG_TAG, "Unable to Launch Browser: " + e.getMessage());
            throw new AuthError("Unable to Launch Browser.", e, AuthError.ERROR_TYPE.ERROR_UNKNOWN);
        }
    }

    private Intent getIntent(String str, Context context) {
        Intent intent = new Intent("android.intent.action.VIEW", Uri.parse(str));
        intent.addFlags(DriveFile.MODE_READ_ONLY);
        intent.addFlags(1073741824);
        intent.putExtra("com.android.browser.application_id", context.getPackageName() + BROWSER_ID_SUFFIX);
        return intent;
    }
}
