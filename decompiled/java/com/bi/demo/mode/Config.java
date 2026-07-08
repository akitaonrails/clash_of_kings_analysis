package com.bi.demo.mode;

import android.content.Context;
import android.text.TextUtils;
import android.util.Log;
import com.bi.demo.bean.CacheDataEntity;
import com.bi.demo.db.DbManager;
import com.bi.demo.utils.AppUtils;
import com.bi.demo.utils.BiUtils;
import com.bi.demo.utils.SharedUtils;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class Config {
    private static final String TAG = "Config";
    public static String TempID = "";
    public static final String URL = "https://bi-us-app.elexapp.com/client/loading";
    public static final String URL_SWITCH = "https://bisdk.elexapp.com/clientloading_switch_android.php";
    public static final String URL_US = "https://bi-us-app.elexapp.com/client/loading";
    public static final String URL_US_SWITCH = "https://bisdk-us.elexapp.com/clientloading_switch_android.php";
    public static String androidid = "";
    public static String appVersionCode = "";
    public static String appVersionName = "";
    public static boolean biState = true;
    public static String channel = "";
    public static String connection = "0";
    public static String country = "";
    public static boolean debug = false;
    public static String deviceId = "";
    public static String deviceId_App = "";
    public static String gpid = null;
    public static String ip = "";
    public static String networkStatus = "";
    public static String packageName = null;
    public static String platform = "android";
    public static String prod = "999999";
    public static final String sdkVersion = "1.0.6";
    public static final String sdkVersionName = "proto_android";
    public static String systemLanguage = "";
    public static String systemName = "";
    public static String systemVersion = "";
    public static String uid = "";
    public static String unionid = "";
    public static String url = "https://bi-us-app.elexapp.com/client/loading";
    public static String url_switch = "https://bisdk.elexapp.com/clientloading_switch_android.php";
    public static String version = "";
    public static Long startTime = 0L;
    public static int index = 0;
    public static JSONObject systemInfo = null;
    public static Context context = null;
    public static String[] white_switch_array = null;
    public static String[] black_switch_array = null;
    public static Boolean isEncrypt = false;
    public static String publicKey = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAr4dhEWIa9Vpy+Fz5ejf+a0wt8I8FboB13uRWbzABb5AtEXjQzvwpYMPlas3YZDw7yZfkepud2SEkIsfE4NfztUQAA3GJQdOClV5R/c2pnlHt92NoOCkV/DfC4wLTBHljl4yhf/s7tbZD6SuhoNt8mlCEMuokb+tD65WTf3oo15Yw5CRS9Q0bjC+5ezTahtb85hY7BHH6Uax6P+6yAZWrwqvRudpahqgjxoSz2rlNfT5gEYqJnYs31dCfh8BkVOHIc89rIxGhSb9MQ5UssAqCLrDyq06c70OARhsEYX6C04ehOSfA0oNA55M/LxtqwaGVl32pEw3U3sKvA0vWiqLw9QIDAQAB";
    public static int keyVersion = 1;
    public static volatile String mMode = "NORMAL";
    private static String normal = "NORMAL";
    private static String compliance = "COMPLIANCE";

    public static void initConfig(Context context2) {
        try {
            TempID = BiUtils.createDeviceUUID(context2);
            startTime = Long.valueOf(System.currentTimeMillis());
            Log.i(TAG, "BISDK initConfig TempID:" + TempID);
            packageName = AppUtils.getPackageName(context2);
            platform = AppUtils.getPackageName(context2);
            systemInfo = AppUtils.getSystemInfo();
            systemLanguage = AppUtils.getSystemLanguage();
            systemVersion = AppUtils.getSystemVersion();
            systemName = AppUtils.getSystemName();
            appVersionName = AppUtils.getAppVersionName(context2);
            appVersionCode = AppUtils.getAppVersionCode(context2);
            deviceId = AppUtils.getDeviceId(context2);
            networkStatus = AppUtils.getNetworkType(context2);
            country = AppUtils.getSystemCountry();
            if (mMode.equals("NORMAL")) {
                gpid = SharedUtils.getString(context2, "gpid", "");
                AppUtils.getGpid(context2);
                if (TextUtils.isEmpty(androidid)) {
                    androidid = AppUtils.getAndroidId(context2);
                }
            }
            Log.d(TAG, "BISDK initConfig success with DataMode = " + mMode + "   androidid==" + androidid + "   gpid===" + gpid);
            biState = true;
            uid = "";
            deviceId_App = "";
            unionid = "";
            CacheDataEntity cacheDataEnity = DbManager.getManager(context2).getCacheDataEnity("uid");
            if (cacheDataEnity != null) {
                uid = cacheDataEnity.getData();
            }
            CacheDataEntity cacheDataEnity2 = DbManager.getManager(context2).getCacheDataEnity("deviceId");
            if (cacheDataEnity2 != null) {
                deviceId_App = cacheDataEnity2.getData();
            }
            CacheDataEntity cacheDataEnity3 = DbManager.getManager(context2).getCacheDataEnity("unionid");
            if (cacheDataEnity3 != null) {
                unionid = cacheDataEnity3.getData();
            }
            connection = "0";
            index = 0;
            white_switch_array = null;
            black_switch_array = null;
            Log.d(TAG, "BISDK initConfig success");
        } catch (Exception e) {
            Log.e("initConfig", e.getMessage());
        }
    }
}
