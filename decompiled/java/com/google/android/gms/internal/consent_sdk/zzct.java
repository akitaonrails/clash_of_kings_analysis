package com.google.android.gms.internal.consent_sdk;

import android.os.Build;
import com.facebook.share.internal.MessengerShareContentUtility;

/* JADX INFO: compiled from: com.google.android.ump:user-messaging-platform@@2.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzct {
    public static boolean zza(boolean z) {
        return Build.VERSION.SDK_INT >= 31 ? Build.FINGERPRINT.contains(MessengerShareContentUtility.TEMPLATE_GENERIC_TYPE) || Build.FINGERPRINT.contains("emulator") || Build.HARDWARE.contains("ranchu") : Build.DEVICE.startsWith(MessengerShareContentUtility.TEMPLATE_GENERIC_TYPE);
    }
}
