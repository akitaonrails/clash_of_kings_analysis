package com.naver.glink.android.sdk.login.neoid;

import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import android.os.Build;
import android.telephony.TelephonyManager;
import android.text.TextUtils;
import android.util.Log;
import com.naver.glink.android.sdk.ChannelCodes;
import java.util.Iterator;

/* JADX INFO: compiled from: DeviceAppInfo.java */
/* JADX INFO: loaded from: classes5.dex */
public class a {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f163a = "a";

    public static boolean a(Context context) {
        return context.getResources().getConfiguration().locale.getLanguage().startsWith(ChannelCodes.KOREAN);
    }

    public static String b(Context context) {
        return ("Android" + Build.VERSION.RELEASE).replaceAll("\\s", "");
    }

    public static String c(Context context) {
        String str;
        String str2 = "Android/" + Build.VERSION.RELEASE;
        String str3 = "Model/" + Build.MODEL;
        StringBuilder sb = new StringBuilder();
        String str4 = "";
        sb.append(str2.replaceAll("\\s", ""));
        sb.append(" ");
        sb.append(str3.replaceAll("\\s", ""));
        String string = sb.toString();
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
                    return string + " " + String.format("%s/%s(%d,uid:%d%s)", packageName, packageInfo.versionName, Integer.valueOf(packageInfo.versionCode), Integer.valueOf(packageInfo.applicationInfo.uid), str).replaceAll("\\s", "") + " " + ("NeoIdSignInMod/" + NeoIdSdkManager.a()).replaceAll("\\s", "");
                } catch (PackageManager.NameNotFoundException unused) {
                    str4 = packageName;
                    Log.e(f163a, "not installed app : " + str4);
                    return string;
                }
            } catch (Exception e) {
                e.printStackTrace();
                return string;
            }
        } catch (PackageManager.NameNotFoundException unused2) {
        }
    }

    public static String d(Context context) {
        String string = context.getResources().getConfiguration().locale.toString();
        return TextUtils.isEmpty(string) ? "ko_KR" : string;
    }

    public static boolean a(Context context, String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                return false;
            }
            return context.getPackageManager().getLaunchIntentForPackage(str) != null;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public static boolean b(Context context, String str) {
        Iterator<ResolveInfo> it = context.getPackageManager().queryIntentActivities(new Intent(str), 128).iterator();
        if (!it.hasNext()) {
            return false;
        }
        it.next();
        return true;
    }

    public static String e(Context context) {
        String strG = g(context);
        if (strG == null) {
            return "";
        }
        try {
            return String.valueOf(Integer.parseInt(strG.substring(0, 3)));
        } catch (Exception e) {
            Log.e(f163a, "getMccString exception: " + e.getMessage());
            return "";
        }
    }

    public static String f(Context context) {
        String strG = g(context);
        if (strG == null) {
            return "";
        }
        try {
            return String.valueOf(Integer.parseInt(strG.substring(3)));
        } catch (Exception e) {
            Log.e(f163a, "getMccString exception: " + e.getMessage());
            return "";
        }
    }

    private static String g(Context context) {
        return ((TelephonyManager) context.getSystemService("phone")).getNetworkOperator();
    }
}
