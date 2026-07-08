package com.clash.of.kings;

import android.util.Log;
import androidx.multidex.MultiDexApplication;
import com.clash.of.publish.VnttSDKManager;
import com.google.android.gms.ads.identifier.AdvertisingIdClient;
import com.google.android.gms.common.GoogleApiAvailability;
import com.google.android.gms.common.GooglePlayServicesNotAvailableException;
import com.google.android.gms.common.GooglePlayServicesRepairableException;
import java.io.IOException;
import org.cocos2dx.ext.CppCallJava;
import org.hcg.IF.UtilApplication;

/* JADX INFO: loaded from: classes.dex */
public class EmpireApplication extends MultiDexApplication {
    public static final String APPCOINS_PAY_KEY = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA0cXxPtZIrm3rGnNtYOuC5SqLvRcEa/KK05yST8mFUR+oy2AfUmFB431P568tC1GyIxBXwHTZdiFGcBe105fSdRkF+nWjfZiXMOSLqWbNbaG6xIZQoAKuu9u+XOVikwW9HQRY5Iy1O/yfWP0PlVKk78/OiXW3LSEjvnyZvSpLTAiyKBs9sh/UHixnO+tj8290BZsZueK0buw+xtMWGqMm003MrHDUAsnkTotSxuU/278xBkJmloLGG4JL/MRnaC6QvzUn8shVVETjnu7MvO8tf9mJIhwaVj5ZB7tY4rDAJ32XlczJcogwepJNSUDjuSX+V+DwP/+WUVmmH3E2h5JQpwIDAQAB";
    public static boolean useNativePayment = false;

    @Override // android.app.Application
    public void onCreate() {
        Log.d("COK_EmpireApplication", "enter onCreate");
        super.onCreate();
        try {
            Class.forName("com.hcg.catappultpaysdk.CatappultPayApplication");
            useNativePayment = true;
        } catch (Exception unused) {
        }
        try {
            int iIsGooglePlayServicesAvailable = GoogleApiAvailability.getInstance().isGooglePlayServicesAvailable(this);
            Log.d("COK_EmpireApplication", "gaaCode=" + iIsGooglePlayServicesAvailable);
            if (iIsGooglePlayServicesAvailable == 0) {
                new Thread(new Runnable() { // from class: com.clash.of.kings.EmpireApplication.1
                    @Override // java.lang.Runnable
                    public void run() {
                        try {
                            CppCallJava.ASYNC_GAID = AdvertisingIdClient.getAdvertisingIdInfo(EmpireApplication.this).getId();
                        } catch (GooglePlayServicesNotAvailableException e) {
                            CppCallJava.ASYNC_GAID = null;
                            e.printStackTrace();
                        } catch (GooglePlayServicesRepairableException e2) {
                            CppCallJava.ASYNC_GAID = null;
                            e2.printStackTrace();
                        } catch (IOException e3) {
                            CppCallJava.ASYNC_GAID = null;
                            e3.printStackTrace();
                        } catch (IllegalStateException e4) {
                            CppCallJava.ASYNC_GAID = null;
                            e4.printStackTrace();
                        } catch (Exception e5) {
                            CppCallJava.ASYNC_GAID = null;
                            e5.printStackTrace();
                        }
                    }
                }).start();
            }
        } catch (Exception unused2) {
        }
        UtilApplication.onCreate(this);
        UtilCOKApplication.onCreate(this);
        VnttSDKManager.init(this);
    }
}
