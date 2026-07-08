package com.bi.demo.utils;

import android.content.Context;
import android.content.pm.PackageManager;
import android.net.wifi.WifiManager;
import android.os.AsyncTask;
import android.os.Build;
import android.provider.Settings;
import android.telephony.TelephonyManager;
import android.text.TextUtils;
import android.util.Log;
import com.appcoins.sdk.billing.analytics.AnalyticsSuperLabels;
import com.bi.demo.mode.Config;
import java.io.BufferedReader;
import java.io.FileReader;
import java.util.Locale;
import java.util.TimeZone;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class AppUtils {
    public static String getPackageName(Context context) {
        return context.getPackageName();
    }

    public static String getMacAddress(Context context) {
        String rawMacAddress = getRawMacAddress(context);
        if (rawMacAddress == null) {
            rawMacAddress = getDeviceId(context);
            if (TextUtils.isEmpty(rawMacAddress)) {
                rawMacAddress = SharedUtils.getString(context, "gpid");
            }
        }
        if (rawMacAddress == null) {
            return "00:02:00:00:00:00";
        }
        return removeSpaceString(rawMacAddress.toUpperCase(Locale.US));
    }

    private static String getRawMacAddress(Context context) {
        String strLoadAddress = loadAddress("wlan0");
        if (strLoadAddress != null) {
            return strLoadAddress;
        }
        String strLoadAddress2 = loadAddress("eth0");
        if (strLoadAddress2 != null) {
            return strLoadAddress2;
        }
        try {
            String macAddress = ((WifiManager) context.getSystemService("wifi")).getConnectionInfo().getMacAddress();
            if (macAddress != null) {
                return macAddress;
            }
            return null;
        } catch (Exception unused) {
            return null;
        }
    }

    private static String loadAddress(final String interfaceName) {
        try {
            StringBuilder sb = new StringBuilder(1000);
            BufferedReader bufferedReader = new BufferedReader(new FileReader("/sys/class/net/" + interfaceName + "/address"), 1024);
            char[] cArr = new char[1024];
            while (true) {
                int i = bufferedReader.read(cArr);
                if (i != -1) {
                    sb.append(String.valueOf(cArr, 0, i));
                } else {
                    bufferedReader.close();
                    return sb.toString();
                }
            }
        } catch (Exception unused) {
            return null;
        }
    }

    public static void getGpid(Context context) {
        new InitGpidRequest().execute(context);
    }

    private static class InitGpidRequest extends AsyncTask<Context, Void, Void> {
        /* JADX INFO: Access modifiers changed from: protected */
        @Override // android.os.AsyncTask
        public void onPostExecute(Void result) {
        }

        private InitGpidRequest() {
        }

        /* JADX INFO: Access modifiers changed from: protected */
        @Override // android.os.AsyncTask
        public Void doInBackground(Context... params) {
            Context context = params[0];
            try {
                String id = AdvertisingIdClient.getAdvertisingIdInfo(context).getId();
                Log.i("TAG", "googleAdId==" + id);
                if (TextUtils.isEmpty(id) || "00000000-0000-0000-0000-000000000000".equals(id)) {
                    return null;
                }
                SharedUtils.setString(context, "gpid", id);
                Config.gpid = id;
                return null;
            } catch (Exception e) {
                e.printStackTrace();
                return null;
            }
        }
    }

    public static String getDeviceId(Context context) {
        return "";
    }

    private static String removeSpaceString(final String inputString) {
        if (inputString == null) {
            return null;
        }
        String strReplaceAll = inputString.replaceAll("\\s", "");
        if (TextUtils.isEmpty(strReplaceAll)) {
            return null;
        }
        return strReplaceAll;
    }

    public static String getSystemLanguage() {
        return Locale.getDefault().getLanguage();
    }

    public static String getSystemVersion() {
        return Build.VERSION.RELEASE;
    }

    public static String getSystemName() {
        return Build.MODEL;
    }

    public static String getAppVersionName(Context context) {
        try {
            return context.getPackageManager().getPackageInfo(context.getPackageName(), 0).versionName;
        } catch (PackageManager.NameNotFoundException e) {
            e.printStackTrace();
            return "";
        }
    }

    public static String getAppVersionCode(Context context) {
        try {
            return String.valueOf(context.getPackageManager().getPackageInfo(context.getPackageName(), 0).versionCode);
        } catch (PackageManager.NameNotFoundException e) {
            e.printStackTrace();
            return "";
        }
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Removed duplicated region for block: B:29:0x0085 A[PHI: r2
      0x0085: PHI (r2v2 java.lang.String) = 
      (r2v1 java.lang.String)
      (r2v3 java.lang.String)
      (r2v4 java.lang.String)
      (r2v1 java.lang.String)
      (r2v1 java.lang.String)
      (r2v1 java.lang.String)
     binds: [B:25:0x007a, B:28:0x0083, B:27:0x0080, B:31:0x008b, B:33:0x0093, B:36:0x009d] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static java.lang.String getNetworkType(android.content.Context r8) {
        /*
            Method dump skipped, instruction units count: 262
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.bi.demo.utils.AppUtils.getNetworkType(android.content.Context):java.lang.String");
    }

    public String getNetOperator(Context context) {
        try {
            String simOperator = ((TelephonyManager) context.getSystemService("phone")).getSimOperator();
            String str = simOperator.length() > 0 ? (simOperator.equals("46000") || simOperator.equals("46002")) ? "中国移动" : simOperator.equals("46003") ? "中国电信" : simOperator.equals("46001") ? "中国联通" : "未知" : "";
            if (Config.debug) {
                Log.e("BISDK", "运营商 : ".concat(str));
            }
            return str;
        } catch (Exception e) {
            if (Config.debug) {
                Log.e("BISDK", "getNetOperator : " + e.getMessage());
            }
            return "";
        }
    }

    public static String getAndroidId(Context context) {
        try {
            return Settings.Secure.getString(context.getContentResolver(), "android_id");
        } catch (Exception e) {
            e.printStackTrace();
            return "";
        }
    }

    public static String getSystemCountry() {
        return Locale.getDefault().getCountry();
    }

    public static String getSerial() {
        try {
            return Build.class.getField("SERIAL").get(null).toString();
        } catch (IllegalAccessException e) {
            e.printStackTrace();
            return "";
        } catch (NoSuchFieldException e2) {
            e2.printStackTrace();
            return "";
        }
    }

    public static String getCurrentTimeZone() {
        try {
            TimeZone timeZone = TimeZone.getDefault();
            return timeZone.getDisplayName(false, 0) + " Timezon id :: " + timeZone.getID();
        } catch (Exception e) {
            if (Config.debug) {
                Log.e("BISDK", "Config getCurrentTimeZone error : " + e.getMessage());
                return "";
            }
            return "";
        }
    }

    public static JSONObject getSystemInfo() {
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.put("model", Build.MODEL);
            jSONObject.put("brand", Build.BRAND);
            jSONObject.put(AnalyticsSuperLabels.LANGUAGE, getSystemLanguage());
            jSONObject.put("version", getSystemVersion());
            jSONObject.put("country", getSystemCountry());
            jSONObject.put("serial", getSerial());
            jSONObject.put("display", Build.DISPLAY);
            jSONObject.put("host", Build.HOST);
            jSONObject.put("hardware", Build.HARDWARE);
            jSONObject.put("timeZone", getCurrentTimeZone());
            return jSONObject;
        } catch (Exception e) {
            if (Config.debug) {
                Log.e("BISDK", "Config getSystemInfo error : " + e.getMessage());
            }
            return jSONObject;
        }
    }
}
