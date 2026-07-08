package com.google.android.gcm;

import android.content.Context;
import android.content.Intent;
import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.util.LogUtil;
import java.util.Set;
import org.apache.commons.lang3.StringUtils;
import org.hcg.notifies.AmazonNotificationManager;
import org.hcg.util.CommonUtil;

/* JADX INFO: loaded from: classes3.dex */
public class GCMIntentService extends GCMBaseIntentService {
    public static final int BECHALLIANGED = 4;
    public static final int CROPNULL = 1;
    public static final int MAINCITYBEATTACKED = 2;
    public static final int OASISBEATTACKED = 3;
    private static final String TAG = "GCMIntentService";
    public static final int WAREHOUSEFULL = 0;
    private static String sSenderId;

    public static void safeSetSenderId(String str) {
        if (TextUtils.isEmpty(str)) {
            sSenderId = GCMBaseIntentService.GCM_DEFAULT_SENDER_ID;
        } else {
            sSenderId = str;
        }
    }

    public static String getSenderId() {
        return sSenderId;
    }

    public GCMIntentService() {
        super(TextUtils.isEmpty(sSenderId) ? GCMBaseIntentService.GCM_DEFAULT_SENDER_ID : sSenderId);
        Log.d(TAG, "GCMIntentService construct called");
    }

    @Override // com.google.android.gcm.GCMBaseIntentService
    protected void onError(Context context, String str) {
        Log.e(TAG, "onError called, regId=" + str);
    }

    @Override // com.google.android.gcm.GCMBaseIntentService
    protected void onMessage(Context context, Intent intent) {
        int i;
        Set<String> setKeySet;
        if (intent != null && intent.getExtras() != null && (setKeySet = intent.getExtras().keySet()) != null) {
            for (String str : setKeySet) {
                try {
                    Log.d(TAG, "onMessage intent key , key = " + str + "  value = " + intent.getExtras().getString(str));
                } catch (Exception unused) {
                }
            }
        }
        Log.d(TAG, "onMessage called , intent = " + intent);
        if (StringUtils.isNotBlank(intent.getExtras().getString("message"))) {
            if (intent.getExtras().containsKey("messageType")) {
                try {
                    i = intent.getExtras().getInt("messageType");
                } catch (Exception e) {
                    e.printStackTrace();
                    i = 0;
                }
                if (i <= 0) {
                    try {
                        i = Integer.parseInt(intent.getExtras().getString("messageType"));
                    } catch (Exception e2) {
                        e2.printStackTrace();
                    }
                }
                String string = "";
                LogUtil.trackReceiveNotification("" + i);
                Log.d(TAG, "getPush messageType:" + i);
                if (intent.getExtras().containsKey("pushType")) {
                    try {
                        string = intent.getExtras().getString("pushType");
                    } catch (Exception e3) {
                        e3.printStackTrace();
                    }
                    Log.d(TAG, "getPush has pushType");
                }
                Log.d(TAG, "getPush pushType:" + string);
                AmazonNotificationManager.doWhenGetMsg(context, intent.getExtras().getString("message"), i, string);
                return;
            }
            AmazonNotificationManager.doWhenGetMsg(context, intent.getExtras().getString("message"));
        }
    }

    @Override // com.google.android.gcm.GCMBaseIntentService
    protected void onRegistered(Context context, String str) {
        Log.d(TAG, "COK GCM onRegistered called, regId=" + str);
        if (!CommonUtil.isAppInForeground()) {
            Log.d(TAG, "COK GCM onRegistered return due to not isAppOnForeground");
            return;
        }
        try {
            AmazonNotificationManager.doWhenRegisteredGCM(str);
        } catch (Exception e) {
            Log.e(TAG, "onRegistered：" + e.getMessage());
        }
    }

    @Override // com.google.android.gcm.GCMBaseIntentService
    protected void onUnregistered(Context context, String str) {
        Log.d(TAG, "onUnregistered called, regId=" + str);
    }

    @Override // com.google.android.gcm.GCMBaseIntentService
    protected boolean onRecoverableError(Context context, String str) {
        Log.e(TAG, "onRecoverableError called, errorId=" + str);
        return super.onRecoverableError(context, str);
    }

    @Override // com.google.android.gcm.GCMBaseIntentService
    protected void onDeletedMessages(Context context, int i) {
        Log.e(TAG, "onDeletedMessages called, total=" + i);
        super.onDeletedMessages(context, i);
    }
}
