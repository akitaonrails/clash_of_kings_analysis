package com.google.android.gms.nearby.uwb;

import com.google.android.gms.common.api.CommonStatusCodes;

/* JADX INFO: compiled from: com.google.android.gms:play-services-nearby@@18.4.0 */
/* JADX INFO: loaded from: classes5.dex */
public final class UwbStatusCodes extends CommonStatusCodes {
    public static final int INVALID_API_CALL = 42002;
    public static final int NULL_RANGING_DEVICE = 42001;
    public static final int RANGING_ALREADY_STARTED = 42003;
    public static final int SERVICE_NOT_AVAILABLE = 42000;
    public static final int STATUS_ERROR = 13;
    public static final int STATUS_OK = 0;
    public static final int UWB_SYSTEM_CALLBACK_FAILURE = 42005;

    private UwbStatusCodes() {
    }

    public static String zza(int i) {
        switch (i) {
            case SERVICE_NOT_AVAILABLE /* 42000 */:
                return "SERVICE_NOT_AVAILABLE";
            case NULL_RANGING_DEVICE /* 42001 */:
                return "NULL_RANGING_DEVICE";
            case INVALID_API_CALL /* 42002 */:
                return "INVALID_API_CALL";
            case RANGING_ALREADY_STARTED /* 42003 */:
                return "RANGING_ALREADY_STARTED";
            case 42004:
                return "MISSING_PERMISSION_UWB_RANGING";
            case UWB_SYSTEM_CALLBACK_FAILURE /* 42005 */:
                return "UWB_SYSTEM_CALLBACK_FAILURE";
            default:
                return CommonStatusCodes.getStatusCodeString(i);
        }
    }
}
