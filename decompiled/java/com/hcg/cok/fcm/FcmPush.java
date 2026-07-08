package com.hcg.cok.fcm;

import android.content.Context;
import android.util.Log;
import com.elex.chatservice.push.PushInfoManager;
import com.google.android.gms.tasks.OnSuccessListener;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.installations.FirebaseInstallations;
import com.google.firebase.installations.InstallationTokenResult;
import com.google.firebase.messaging.FirebaseMessaging;
import java.util.HashMap;
import org.cocos2dx.ext.Native;

/* JADX INFO: loaded from: classes5.dex */
public class FcmPush {
    private static final String TAG = "COK_FCM";
    private static String authorizedEntity = "";
    public static Context context = null;
    public static boolean isFCMSupport = false;
    private static boolean isInited = false;
    private static String jsonFile = "";

    public static void init(Context context2, String str) {
        Log.d(TAG, "Firebase FCM Init start");
        HashMap<String, String> mapResolve = ResolveJson.resolve(context2, str);
        if (isInited) {
            return;
        }
        if (context2 == null && mapResolve.isEmpty()) {
            return;
        }
        context = context2;
        jsonFile = str;
        authorizedEntity = mapResolve.get("ProjectId");
        Log.d(TAG, "authorizedEntity:" + authorizedEntity);
        try {
            FirebaseMessaging.getInstance().getToken().addOnSuccessListener(new OnSuccessListener<String>() { // from class: com.hcg.cok.fcm.FcmPush.1
                @Override // com.google.android.gms.tasks.OnSuccessListener
                public void onSuccess(String str2) {
                    FcmPush.isFCMSupport = true;
                }
            });
        } catch (IllegalStateException unused) {
            FirebaseOptions.Builder builder = new FirebaseOptions.Builder();
            builder.setApiKey(mapResolve.get("ApiKey"));
            builder.setApplicationId(mapResolve.get("ApplicationId"));
            builder.setDatabaseUrl(mapResolve.get("DatabaseUrl"));
            builder.setGcmSenderId(mapResolve.get("GcmSenderId"));
            FirebaseApp.initializeApp(context2, builder.build());
            Log.d(TAG, "Firebase FCM Init End");
            isInited = true;
            FirebaseInstallations.getInstance().getToken(true).addOnSuccessListener(new OnSuccessListener<InstallationTokenResult>() { // from class: com.hcg.cok.fcm.FcmPush.2
                @Override // com.google.android.gms.tasks.OnSuccessListener
                public void onSuccess(InstallationTokenResult installationTokenResult) {
                    String token = installationTokenResult.getToken();
                    if (token != null) {
                        FcmPush.isFCMSupport = true;
                        Native.nativeSetFcmRegisterId(token);
                        PushInfoManager.uploadGoogleFcmPush(token, "0");
                    }
                }
            });
        }
    }

    public static void unRegister() {
        new Thread(new Runnable() { // from class: com.hcg.cok.fcm.FcmPush.3
            @Override // java.lang.Runnable
            public void run() {
                FirebaseInstallations.getInstance(FirebaseApp.getInstance()).delete();
                FirebaseMessaging.getInstance().deleteToken();
            }
        }).start();
    }

    public static void register() {
        Log.d(TAG, "Firebase FCM register start");
        try {
            FirebaseMessaging.getInstance().getToken().addOnSuccessListener(new OnSuccessListener<String>() { // from class: com.hcg.cok.fcm.FcmPush.4
                @Override // com.google.android.gms.tasks.OnSuccessListener
                public void onSuccess(String str) {
                    Log.d(FcmPush.TAG, "FCM Get Token[normal]: " + str);
                    FcmPush.isFCMSupport = true;
                    Native.nativeSetFcmRegisterId(str);
                    PushInfoManager.uploadGoogleFcmPush(str, "0");
                }
            });
        } catch (IllegalStateException unused) {
            HashMap<String, String> mapResolve = ResolveJson.resolve(context, jsonFile);
            if (context == null && mapResolve.isEmpty()) {
                return;
            }
            FirebaseOptions.Builder builder = new FirebaseOptions.Builder();
            builder.setApiKey(mapResolve.get("ApiKey"));
            builder.setApplicationId(mapResolve.get("ApplicationId"));
            builder.setDatabaseUrl(mapResolve.get("DatabaseUrl"));
            builder.setGcmSenderId(mapResolve.get("GcmSenderId"));
            FirebaseApp.initializeApp(context, builder.build());
            FirebaseMessaging.getInstance().getToken().addOnSuccessListener(new OnSuccessListener<String>() { // from class: com.hcg.cok.fcm.FcmPush.5
                @Override // com.google.android.gms.tasks.OnSuccessListener
                public void onSuccess(String str) {
                    Log.d(FcmPush.TAG, "FCM Get Token[normal]: " + str);
                    FcmPush.isFCMSupport = true;
                    Native.nativeSetFcmRegisterId(str);
                    PushInfoManager.uploadGoogleFcmPush(str, "0");
                }
            });
        }
    }
}
