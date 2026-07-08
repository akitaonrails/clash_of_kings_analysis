package org.hcg.IF;

import android.util.Log;
import com.amazon.identity.auth.device.AuthError;
import com.amazon.identity.auth.device.api.authorization.AuthCancellation;
import com.amazon.identity.auth.device.api.authorization.AuthorizeListener;
import com.amazon.identity.auth.device.api.authorization.AuthorizeResult;
import org.cocos2dx.ext.Native;

/* JADX INFO: loaded from: classes7.dex */
public class AmazonAuthorizeListener extends AuthorizeListener {
    private static String TAG = "COK_IF";

    @Override // com.amazon.identity.auth.device.api.authorization.AuthorizeListener, com.amazon.identity.auth.device.interactive.InteractiveListener, com.amazon.identity.auth.device.api.CancellableListener, com.amazon.identity.auth.device.api.Listener
    public void onSuccess(AuthorizeResult authorizeResult) {
        Log.d(TAG, "AmazonAuthorizeListener onSuccess");
        Log.d(TAG, String.format("token=%s, code=%s, clientid=%s, uri=%s, user=%s", authorizeResult.getAccessToken(), authorizeResult.getAuthorizationCode(), authorizeResult.getClientId(), authorizeResult.getRedirectURI(), authorizeResult.getUser()));
        StringBuilder sb = new StringBuilder("https://h5-cok.elex-tech.net//a55/callback.php?access_token=");
        sb.append(authorizeResult.getAccessToken());
        sb.append("&uid=");
        sb.append(Native.nativeGetUID());
        IF.getInstance().updateURL(sb.toString());
        Log.d(TAG, "AmazonAuthorizeListener callback=" + sb.toString());
    }

    @Override // com.amazon.identity.auth.device.api.authorization.AuthorizeListener, com.amazon.identity.auth.device.interactive.InteractiveListener, com.amazon.identity.auth.device.api.CancellableListener, com.amazon.identity.auth.device.api.Listener
    public void onError(AuthError authError) {
        Log.d(TAG, "AmazonAuthorizeListener onError");
        Log.d(TAG, authError.toString());
    }

    @Override // com.amazon.identity.auth.device.api.authorization.AuthorizeListener, com.amazon.identity.auth.device.interactive.InteractiveListener, com.amazon.identity.auth.device.api.CancellableListener
    public void onCancel(AuthCancellation authCancellation) {
        Log.d(TAG, "AmazonAuthorizeListener onCancel");
        Log.d(TAG, authCancellation.toString());
    }
}
