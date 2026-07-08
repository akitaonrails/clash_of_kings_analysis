package net.aihelp.utils;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkCapabilities;
import android.net.NetworkInfo;
import android.net.Uri;
import android.os.Build;
import android.text.TextUtils;
import com.google.android.gms.drive.DriveFile;
import net.aihelp.common.Const;

/* JADX INFO: loaded from: classes6.dex */
public class AppInfoUtil {
    public static String getAppName(Context context) {
        String string;
        try {
            string = context.getPackageManager().getApplicationLabel(context.getApplicationInfo()).toString();
        } catch (Exception e) {
            e.printStackTrace();
            string = null;
        }
        return string == null ? "AIHelp" : string;
    }

    public static String getAppVersion(Context context) {
        if (context == null) {
            return "Context is null!";
        }
        try {
            return context.getPackageManager().getPackageInfo(context.getPackageName(), 0).versionName;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public static Intent getLaunchIntent(Context context, String str) {
        try {
            return context.getPackageManager().getLaunchIntentForPackage(str);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public static void goRateApp(Context context) {
        Intent intent = new Intent("android.intent.action.VIEW");
        intent.setData(Uri.parse("market://details?id=" + context.getPackageName()));
        if (intent.resolveActivity(context.getPackageManager()) != null) {
            context.startActivity(intent);
            return;
        }
        intent.setData(Uri.parse("https://play.google.com/store/apps/details?id=" + context.getPackageName()));
        if (intent.resolveActivity(context.getPackageManager()) != null) {
            context.startActivity(intent);
        }
    }

    public static boolean isUrlStillNeedResponding(Context context, String str) {
        if (TextUtils.isEmpty(str) || !validateNetwork(context)) {
            return false;
        }
        if (str.contains("js-bridge=enable") && Const.sOnSpecificUrlClickedListener != null) {
            Const.sOnSpecificUrlClickedListener.onSpecificUrlClicked(str);
            return false;
        }
        if (context == null || str.startsWith("http")) {
            return true;
        }
        openWithBrowser(context, str);
        return false;
    }

    public static void openWithBrowser(Context context, String str) {
        if (TextUtils.isEmpty(str) || !str.startsWith("/")) {
            try {
                Intent intent = new Intent("android.intent.action.VIEW", Uri.parse(str));
                if (intent.resolveActivity(context.getPackageManager()) != null) {
                    if (context instanceof Activity) {
                        context.startActivity(intent);
                        return;
                    } else {
                        intent.setFlags(DriveFile.MODE_READ_ONLY);
                        context.getApplicationContext().startActivity(intent);
                        return;
                    }
                }
                Intent uri = Intent.parseUri(str, 1);
                if (uri != null) {
                    uri.addCategory("android.intent.category.BROWSABLE");
                    uri.setComponent(null);
                    uri.setSelector(null);
                    if (context.getPackageManager().resolveActivity(uri, 65536) != null) {
                        context.startActivity(uri);
                    }
                }
            } catch (Exception unused) {
            }
        }
    }

    public static boolean isNetworkAvailable(Context context) {
        NetworkCapabilities networkCapabilities;
        if (context == null) {
            return true;
        }
        ConnectivityManager connectivityManager = (ConnectivityManager) context.getApplicationContext().getSystemService("connectivity");
        if (connectivityManager == null) {
            return false;
        }
        if (Build.VERSION.SDK_INT >= 23) {
            Network activeNetwork = connectivityManager.getActiveNetwork();
            return (activeNetwork == null || (networkCapabilities = connectivityManager.getNetworkCapabilities(activeNetwork)) == null || (!networkCapabilities.hasTransport(0) && !networkCapabilities.hasTransport(1) && !networkCapabilities.hasTransport(3))) ? false : true;
        }
        NetworkInfo activeNetworkInfo = connectivityManager.getActiveNetworkInfo();
        return activeNetworkInfo != null && activeNetworkInfo.isConnected();
    }

    public static boolean validateNetwork(Context context) {
        boolean zIsNetworkAvailable = isNetworkAvailable(context);
        if (!zIsNetworkAvailable) {
            ToastUtil.INSTANCE.makeRawToast(context, ResResolver.getString("aihelp_network_no_connect"));
        }
        return zIsNetworkAvailable;
    }
}
