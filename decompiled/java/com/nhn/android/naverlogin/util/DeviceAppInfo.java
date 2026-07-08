package com.nhn.android.naverlogin.util;

import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import android.os.Build;
import android.text.TextUtils;
import android.util.Log;
import com.naver.glink.android.sdk.ChannelCodes;
import com.nhn.android.naverlogin.OAuthLogin;
import com.nhn.android.naverlogin.OAuthLoginDefine;
import java.util.Iterator;
import java.util.List;

/* JADX WARN: Classes with same name are omitted, all sources:
  classes5.dex
  com-hcg-cok-gp-762862-75458277-2fa9274302fb15c77bf0c84b9fa674ce.apk:3rdparty_login_library_android_4.1.4_source.jar:com/nhn/android/naverlogin/util/DeviceAppInfo.class
 */
/* JADX INFO: loaded from: classes5.dex */
public class DeviceAppInfo {
    private static final String TAG = "NaverLoginOAuth|DeviceAppInfo";
    private static final DeviceAppInfo mInstance = new DeviceAppInfo();

    public static DeviceAppInfo getBaseInstance() {
        return mInstance;
    }

    private DeviceAppInfo() {
    }

    public boolean isKorean(Context context) {
        return context.getResources().getConfiguration().locale.getLanguage().startsWith(ChannelCodes.KOREAN);
    }

    public String getUserAgent(Context context) {
        String str;
        String str2 = "";
        String str3 = String.valueOf(("Android/" + Build.VERSION.RELEASE).replaceAll("\\s", "")) + " " + ("Model/" + Build.MODEL).replaceAll("\\s", "");
        try {
            try {
                PackageManager packageManager = context.getPackageManager();
                String packageName = context.getPackageName();
                try {
                    PackageInfo packageInfo = packageManager.getPackageInfo(packageName, 448);
                    if (packageInfo.applicationInfo.loadDescription(packageManager) != null) {
                        str = ",appId:" + ((Object) packageInfo.applicationInfo.loadDescription(packageManager));
                    } else {
                        str = "";
                    }
                    return String.valueOf(str3) + " " + String.format("%s/%s(%d,uid:%d%s)", packageName, packageInfo.versionName, Integer.valueOf(packageInfo.versionCode), Integer.valueOf(packageInfo.applicationInfo.uid), str).replaceAll("\\s", "") + " " + ("OAuthLoginMod/" + OAuthLogin.getVersion()).replaceAll("\\s", "");
                } catch (PackageManager.NameNotFoundException unused) {
                    str2 = packageName;
                    Log.e(TAG, "not installed app : " + str2);
                    return str3;
                }
            } catch (Exception e) {
                e.printStackTrace();
                return str3;
            }
        } catch (PackageManager.NameNotFoundException unused2) {
        }
    }

    public String getLocaleString(Context context) {
        String string;
        String str = "ko_KR";
        try {
            string = context.getResources().getConfiguration().locale.toString();
        } catch (Exception unused) {
        }
        try {
            return TextUtils.isEmpty(string) ? "ko_KR" : string;
        } catch (Exception unused2) {
            str = string;
            return str;
        }
    }

    public static boolean isAppExist(Context context, String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                return false;
            }
            if (context.getPackageManager().getLaunchIntentForPackage(str) != null) {
                return true;
            }
            Log.i(TAG, String.valueOf(str) + " is not installed.");
            return false;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public static boolean isIntentFilterExist(Context context, String str) {
        Iterator<ResolveInfo> it = context.getPackageManager().queryIntentActivities(new Intent(str), 128).iterator();
        if (!it.hasNext()) {
            return false;
        }
        ResolveInfo next = it.next();
        if (!OAuthLoginDefine.DEVELOPER_VERSION) {
            return true;
        }
        Log.d(TAG, "intent filter name:" + str);
        Log.d(TAG, "package name:" + next.activityInfo.packageName + ", " + next.activityInfo.name);
        return true;
    }

    public static String getPrimaryNaverOAuth2ndAppPackageName(Context context) {
        try {
            List<ResolveInfo> listQueryIntentActivities = context.getPackageManager().queryIntentActivities(new Intent(OAuthLoginDefine.ACTION_OAUTH_LOGIN_2NDAPP), 128);
            String str = new String[]{"com.nhn.android.appstore"}[0];
            for (ResolveInfo resolveInfo : listQueryIntentActivities) {
                if (OAuthLoginDefine.DEVELOPER_VERSION) {
                    Log.d(TAG, "package name:" + resolveInfo.activityInfo.packageName + ", " + resolveInfo.activityInfo.name);
                }
                if (resolveInfo.activityInfo.packageName.equals(str)) {
                    return resolveInfo.activityInfo.packageName;
                }
            }
            if (!OAuthLoginDefine.DEVELOPER_VERSION) {
                return null;
            }
            Log.d(TAG, "no app assinged in order-list. package name:" + listQueryIntentActivities.get(0).activityInfo.packageName + ", " + listQueryIntentActivities.get(0).activityInfo.name);
            return null;
        } catch (Exception unused) {
            return null;
        }
    }

    public static String getApplicationName(Context context) {
        PackageManager packageManager = context.getPackageManager();
        try {
            return (String) packageManager.getApplicationLabel(packageManager.getApplicationInfo(context.getApplicationInfo().packageName, 0));
        } catch (PackageManager.NameNotFoundException e) {
            e.printStackTrace();
            return "NAVER";
        }
    }

    public static String getPackageName(Context context) {
        return context.getPackageName();
    }
}
