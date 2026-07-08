package com.clash.of.kings;

import android.content.Intent;
import android.content.IntentFilter;
import android.content.SharedPreferences;
import android.os.Build;
import android.os.Bundle;
import android.util.Log;
import com.amazonaws.services.s3.internal.Constants;
import com.clash.of.pay.PayCatappult;
import com.clash.of.pay.PayCatappultNative;
import com.clash.of.publish.GlobalPublishImpl;
import com.clash.of.util.IabBroadcastReceiver;
import com.google.ads.conversiontracking.AdWordsAutomatedUsageReporter;
import com.google.ads.conversiontracking.AdWordsConversionReporter;
import com.google.android.gms.GoogleGameServiceHelper;
import com.google.android.gms.instantapps.InstantApps;
import com.google.android.gms.measurement.AppMeasurement;
import com.google.firebase.analytics.FirebaseAnalytics;
import org.cocos2dx.ext.CppCallJava;
import org.cocos2dx.ext.Native;
import org.hcg.notifies.LocalNotificationManager;
import org.hcg.stac.empire.common.activity.CommonActivity;
import org.hcg.stac.empire.core.util.DebugLog;
import org.hcg.stac.empire.publish.IPublishChannel;

/* JADX INFO: loaded from: classes.dex */
public class EmpireActivity extends CommonActivity {
    public static final String TAG = "COK_Catappult";
    private static String instantAppClientCookie = "";
    private static FirebaseAnalytics mFirebaseAnalytics;
    private String extraPlatformId = null;
    private IabBroadcastReceiver.IabBroadcastListener mBroadcastListener;
    private IabBroadcastReceiver mBroadcastReceiver;
    private GoogleGameServiceHelper mGameServiceHelper;

    @Override // org.hcg.IF.IF
    public void saveLastcmd(String str) {
    }

    @Override // org.hcg.IF.IF
    protected void recordCmd(String str) {
        SharedPreferences.Editor editorEdit = getSharedPreferences("crashCommand", 0).edit();
        editorEdit.putString("name", str);
        editorEdit.commit();
    }

    @Override // org.hcg.stac.empire.common.activity.CommonActivity, org.hcg.IF.IF, org.cocos2dx.lib.Cocos2dxActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        try {
            GoogleGameServiceHelper googleGameServiceHelper = new GoogleGameServiceHelper(this);
            this.mGameServiceHelper = googleGameServiceHelper;
            googleGameServiceHelper.setMaxAutoSignInAttempts(0);
        } catch (Exception e) {
            e.printStackTrace();
        }
        try {
            if (isGooglePlayServicesAvailable()) {
                Log.d(DebugLog.GAME_TAG, "FirebaseAnalytics init");
                mFirebaseAnalytics = FirebaseAnalytics.getInstance(this);
            }
        } catch (Exception e2) {
            e2.printStackTrace();
        }
        AdWordsConversionReporter.reportWithConversionId(getApplicationContext(), "950451480", "qrUPCIiNhWUQmPqaxQM", "0.00", false);
        AdWordsConversionReporter.reportWithConversionId(getApplicationContext(), "922123225", "6L-FCNmUtXQQ2ffZtwM", "0.00", false);
        if (EmpireApplication.useNativePayment) {
            this.m_payment = new PayCatappultNative();
        } else {
            this.m_payment = new PayCatappult();
        }
        this.mBroadcastListener = new IabBroadcastReceiver.IabBroadcastListener() { // from class: com.clash.of.kings.EmpireActivity.1
            @Override // com.clash.of.util.IabBroadcastReceiver.IabBroadcastListener
            public void receivedBroadcast() {
                if (EmpireActivity.this.m_payment != null) {
                    EmpireActivity.this.m_payment.queryPurchaseOrder();
                }
                Log.d(DebugLog.GAME_TAG, "COK IabBroadcastListener");
            }
        };
        this.mBroadcastReceiver = new IabBroadcastReceiver(this.mBroadcastListener);
        IntentFilter intentFilter = new IntentFilter("com.android.vending.billing.PURCHASES_UPDATED");
        if (Build.VERSION.SDK_INT >= 34) {
            registerReceiver(this.mBroadcastReceiver, intentFilter, 2);
        } else {
            registerReceiver(this.mBroadcastReceiver, intentFilter);
        }
        this.m_payment.init(this);
        Log.d(AppMeasurement.CRASH_ORIGIN, "test crash start init....");
        String string = getSharedPreferences(LocalNotificationManager.CACHE_GAME_UID_KEY, 0).getString("GAMEUID", "");
        getSharedPreferences("crashCommand", 0).getString("name", "");
        Log.d("COK UID", string);
        byte[] instantAppCookie = InstantApps.getPackageManagerCompat(this).getInstantAppCookie();
        if (instantAppCookie != null) {
            if (instantAppCookie.length == 0) {
                instantAppClientCookie = "instantAppCookieLengthIsZero";
                Log.d("instantAppCookie", "instantAppCookieLengthIsZero");
                return;
            } else {
                String str = new String(instantAppCookie);
                instantAppClientCookie = str;
                Log.d("instantAppCookie", str);
                return;
            }
        }
        instantAppClientCookie = "noInstantAppCookie";
        Log.d("instantAppCookie", "无法获取instantAppCookie！");
    }

    @Override // androidx.activity.ComponentActivity, android.app.Activity
    public void startActivityForResult(Intent intent, int i) {
        Log.d(DebugLog.GAME_TAG, "startActivityForResult");
        try {
            super.startActivityForResult(intent, i);
        } catch (Exception e) {
            e.printStackTrace();
            Log.d(DebugLog.GAME_TAG, "startActivityForResult Exception");
        }
    }

    @Override // org.hcg.IF.IF
    public boolean isGoogleSignedIn() {
        GoogleGameServiceHelper googleGameServiceHelper = this.mGameServiceHelper;
        if (googleGameServiceHelper != null) {
            return googleGameServiceHelper.isSignedIn();
        }
        return false;
    }

    @Override // org.hcg.IF.IF
    public void doGoogleSignIn() {
        GoogleGameServiceHelper googleGameServiceHelper = this.mGameServiceHelper;
        if (googleGameServiceHelper != null) {
            googleGameServiceHelper.signIn();
        }
    }

    @Override // org.hcg.IF.IF
    public String getGoogleLoginInfo() {
        GoogleGameServiceHelper googleGameServiceHelper = this.mGameServiceHelper;
        if (googleGameServiceHelper != null) {
            return googleGameServiceHelper.getLoginInfo_GoogleGameService();
        }
        return "";
    }

    @Override // org.hcg.IF.IF
    public void doGoogleSignOut() {
        GoogleGameServiceHelper googleGameServiceHelper = this.mGameServiceHelper;
        if (googleGameServiceHelper != null) {
            googleGameServiceHelper.signOut();
        }
    }

    @Override // org.hcg.IF.IF
    public boolean isGooglePlayServicesAvailable() {
        GoogleGameServiceHelper googleGameServiceHelper = this.mGameServiceHelper;
        if (googleGameServiceHelper != null) {
            return googleGameServiceHelper.isGooglePlayServicesAvailable();
        }
        return false;
    }

    @Override // org.hcg.IF.IF
    public void openLeaderBoards() {
        GoogleGameServiceHelper googleGameServiceHelper = this.mGameServiceHelper;
        if (googleGameServiceHelper != null) {
            googleGameServiceHelper.openLeaderBoards();
        }
    }

    @Override // org.hcg.IF.IF
    public void openAchievements() {
        GoogleGameServiceHelper googleGameServiceHelper = this.mGameServiceHelper;
        if (googleGameServiceHelper != null) {
            googleGameServiceHelper.openAchievements();
        }
    }

    @Override // org.hcg.IF.IF
    public void submitScore(int i) {
        GoogleGameServiceHelper googleGameServiceHelper = this.mGameServiceHelper;
        if (googleGameServiceHelper != null) {
            googleGameServiceHelper.submitScore(i);
        }
    }

    @Override // org.hcg.IF.IF
    public void unlockAchievements(String str) {
        GoogleGameServiceHelper googleGameServiceHelper = this.mGameServiceHelper;
        if (googleGameServiceHelper != null) {
            googleGameServiceHelper.unlockAchievements(str);
        }
    }

    @Override // org.hcg.IF.IF, androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onStart() {
        super.onStart();
        GoogleGameServiceHelper googleGameServiceHelper = this.mGameServiceHelper;
        if (googleGameServiceHelper != null) {
            googleGameServiceHelper.onStart(this);
        }
    }

    @Override // org.hcg.stac.empire.common.activity.CommonActivity, org.hcg.IF.IF, androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onStop() {
        super.onStop();
    }

    @Override // org.hcg.stac.empire.common.activity.CommonActivity, org.hcg.IF.IF, org.cocos2dx.lib.Cocos2dxActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onPause() {
        super.onPause();
    }

    @Override // org.hcg.stac.empire.common.activity.CommonActivity, org.hcg.IF.IF, org.cocos2dx.lib.Cocos2dxActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onResume() {
        super.onResume();
        AdWordsAutomatedUsageReporter.enableAutomatedUsageReporting(getApplicationContext(), "946485327");
    }

    @Override // org.hcg.stac.empire.common.activity.CommonActivity, org.hcg.IF.IF, org.cocos2dx.lib.Cocos2dxActivity, androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        GoogleGameServiceHelper googleGameServiceHelper = this.mGameServiceHelper;
        if (googleGameServiceHelper != null) {
            googleGameServiceHelper.onStop();
        }
        IabBroadcastReceiver iabBroadcastReceiver = this.mBroadcastReceiver;
        if (iabBroadcastReceiver != null) {
            unregisterReceiver(iabBroadcastReceiver);
        }
        super.onDestroy();
    }

    @Override // org.hcg.IF.IF, androidx.activity.ComponentActivity, android.app.Activity
    public void onBackPressed() {
        super.onBackPressed();
    }

    @Override // org.hcg.stac.empire.common.activity.CommonActivity, org.hcg.IF.IF
    public IPublishChannel getPublishImpl() {
        return new GlobalPublishImpl();
    }

    @Override // org.hcg.stac.empire.common.activity.CommonActivity, org.hcg.IF.IF, org.cocos2dx.lib.Cocos2dxActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        StringBuilder sb = new StringBuilder("requestCode/resultCode/data = ");
        sb.append(i);
        sb.append("/");
        sb.append(i2);
        sb.append("/");
        sb.append(intent == null ? Constants.NULL_VERSION_ID : intent.toString());
        Log.d(TAG, sb.toString());
        PayCatappult.onActivityResult(i, i2, intent, this);
        GoogleGameServiceHelper googleGameServiceHelper = this.mGameServiceHelper;
        if (googleGameServiceHelper != null) {
            try {
                googleGameServiceHelper.onActivityResult(i, i2, intent);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    @Override // org.hcg.IF.IF, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
    }

    public static void postFirebaseAnalyticsEvents(String str) {
        Log.d(DebugLog.GAME_TAG, "postFirebaseAnalyticsEvents");
        if (mFirebaseAnalytics != null) {
            Log.d(DebugLog.GAME_TAG, "postFirebaseAnalyticsEvents " + str);
            Bundle bundle = new Bundle();
            bundle.putString("gaid", CppCallJava.getGaid());
            bundle.putString("serverid", String.valueOf(Native.nativeGetServerId()));
            mFirebaseAnalytics.logEvent(str, bundle);
        }
    }

    @Override // org.hcg.IF.IF
    public void saveKeyValue(String str, String str2) {
        Log.d("saveKeyValue", str2);
    }

    @Override // org.hcg.IF.IF
    public void saveCrashlyticsLog(String str) {
        Log.d("saveCrashlyticsLog", str);
    }

    public static String getInstantAppClientCookie() {
        return instantAppClientCookie;
    }
}
