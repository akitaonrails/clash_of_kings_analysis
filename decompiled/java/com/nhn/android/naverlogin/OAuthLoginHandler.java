package com.nhn.android.naverlogin;

import android.os.Handler;
import android.os.Message;

/* JADX WARN: Classes with same name are omitted, all sources:
  classes5.dex
  com-hcg-cok-gp-762862-75458277-2fa9274302fb15c77bf0c84b9fa674ce.apk:3rdparty_login_library_android_4.1.4_source.jar:com/nhn/android/naverlogin/OAuthLoginHandler.class
 */
/* JADX INFO: loaded from: classes5.dex */
public abstract class OAuthLoginHandler extends Handler {
    public abstract void run(boolean z);

    @Override // android.os.Handler
    public void handleMessage(Message message) {
        super.handleMessage(message);
        run(message.what == 1);
    }
}
