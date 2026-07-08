package org.hcg.IF;

import android.util.Log;
import com.amazon.identity.auth.device.AuthError;
import com.amazon.identity.auth.device.api.Listener;

/* JADX INFO: loaded from: classes7.dex */
public class AmazonSignOutListener implements Listener<Void, AuthError> {
    private static String TAG = "COK_IF";

    @Override // com.amazon.identity.auth.device.api.Listener
    public void onSuccess(Void r4) {
        Log.d(TAG, "AmazonSignOutListener onSuccess | msg=" + r4);
    }

    @Override // com.amazon.identity.auth.device.api.Listener
    public void onError(AuthError authError) {
        Log.d(TAG, "AmazonSignOutListener onError | msg=" + authError);
    }
}
