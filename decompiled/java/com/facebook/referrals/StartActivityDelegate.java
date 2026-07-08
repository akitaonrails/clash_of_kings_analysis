package com.facebook.referrals;

import android.app.Activity;
import android.content.Intent;

/* JADX INFO: loaded from: classes3.dex */
interface StartActivityDelegate {
    Activity getActivityContext();

    void startActivityForResult(Intent intent, int i);
}
