package org.hcg.util;

import android.app.Activity;
import android.app.ActivityManager;
import android.content.Context;
import android.content.Intent;
import android.net.ConnectivityManager;
import android.net.NetworkInfo;
import android.net.Uri;
import android.os.Build;
import android.telephony.TelephonyManager;
import android.text.format.Formatter;
import android.util.DisplayMetrics;
import android.util.Log;
import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.appcoins.sdk.billing.analytics.AnalyticsSuperLabels;
import com.facebook.share.internal.MessengerShareContentUtility;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import com.smartfoxserver.v2.entities.data.SFSObject;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.io.InputStream;
import java.util.Locale;
import org.cocos2dx.ext.Device;

/* JADX INFO: loaded from: classes7.dex */
public class DeviceUtil {
    public static String TAG = "DeviceInfo";
    public static float dmDensity;

    static class CMDExecute {
        CMDExecute() {
        }

        public static synchronized String run(String[] strArr, String str) throws IOException {
            String str2;
            InputStream inputStream;
            str2 = "";
            try {
                ProcessBuilder processBuilder = new ProcessBuilder(strArr);
                if (str != null) {
                    processBuilder.directory(new File(str));
                    processBuilder.redirectErrorStream(true);
                    inputStream = processBuilder.start().getInputStream();
                    byte[] bArr = new byte[1024];
                    while (inputStream.read(bArr) != -1) {
                        str2 = str2 + new String(bArr);
                    }
                } else {
                    inputStream = null;
                }
                if (inputStream != null) {
                    inputStream.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
            return str2;
        }
    }

    public static int getDevicePerAppHeapMemory(Context context) {
        ActivityManager activityManager = (ActivityManager) context.getSystemService("activity");
        if (activityManager != null) {
            return activityManager.getMemoryClass();
        }
        return -1;
    }

    public static String getDeviceAvaialbeMemorySize(Context context) {
        return formateFileSize(context, getDeviceAvaiableMemory(context));
    }

    public static long getDeviceAvaiableMemory(Context context) {
        ActivityManager activityManager = (ActivityManager) context.getSystemService("activity");
        ActivityManager.MemoryInfo memoryInfo = new ActivityManager.MemoryInfo();
        activityManager.getMemoryInfo(memoryInfo);
        return memoryInfo.availMem;
    }

    public static String formateFileSize(Context context, long j) {
        return Formatter.formatFileSize(context, j);
    }

    public static String getDeviceTotalMemory(Context context) {
        long jIntValue = 0;
        try {
            BufferedReader bufferedReader = new BufferedReader(new FileReader("/proc/meminfo"), 8192);
            String line = bufferedReader.readLine();
            String[] strArrSplit = line.split("\\s+");
            for (String str : strArrSplit) {
                Log.i(line, str + "\t");
            }
            jIntValue = Integer.valueOf(strArrSplit[1]).intValue() * 1024;
            bufferedReader.close();
        } catch (IOException unused) {
        }
        return Formatter.formatFileSize(context, jIntValue);
    }

    public static String getDeviceInfos() {
        StringBuffer stringBuffer = new StringBuffer();
        String versionName = Device.getVersionName();
        stringBuffer.append(Build.MODEL + ",os:" + Build.DISPLAY + ",sdk-ver:" + Build.VERSION.SDK_INT);
        StringBuilder sb = new StringBuilder("|App-ver:");
        sb.append(versionName);
        stringBuffer.append(sb.toString());
        StringBuilder sb2 = new StringBuilder("|lang:");
        sb2.append(Locale.getDefault().getLanguage());
        stringBuffer.append(sb2.toString());
        stringBuffer.append(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + Locale.getDefault().getCountry());
        return stringBuffer.toString();
    }

    public static String getDeviceInfos(Context context) {
        StringBuffer stringBuffer = new StringBuffer();
        String versionName = Device.getVersionName();
        DisplayMetrics displayMetrics = new DisplayMetrics();
        ((Activity) context).getWindowManager().getDefaultDisplay().getMetrics(displayMetrics);
        String str = displayMetrics.widthPixels + "x" + displayMetrics.heightPixels;
        stringBuffer.append(Build.MODEL + ",os:" + Build.DISPLAY + ",sdk-ver:" + Build.VERSION.SDK_INT);
        stringBuffer.append(AESEncryptionHelper.SEPARATOR).append(str).append(",dpi:").append(displayMetrics.density);
        String deviceTotalMemory = getDeviceTotalMemory(context);
        stringBuffer.append("|memory:" + getDeviceAvaialbeMemorySize(context) + "/" + deviceTotalMemory);
        String deviceCPUInfo = getDeviceCPUInfo();
        StringBuilder sb = new StringBuilder(AESEncryptionHelper.SEPARATOR);
        sb.append(deviceCPUInfo);
        stringBuffer.append(sb.toString());
        stringBuffer.append("|App-ver:" + versionName);
        stringBuffer.append("|lang:" + Locale.getDefault().getLanguage());
        stringBuffer.append(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + Locale.getDefault().getCountry());
        return stringBuffer.toString();
    }

    public static String getDeviceCPUInfo() {
        StringBuffer stringBuffer = new StringBuffer();
        try {
            for (String str : CMDExecute.run(new String[]{"/system/bin/cat", "/proc/cpuinfo"}, "/system/bin/").split("\n")) {
                if (str.startsWith("Processor")) {
                    stringBuffer.append(" ").append(str);
                } else if (str.startsWith("BogoMIPS")) {
                    stringBuffer.append(",").append(str);
                } else if (str.startsWith("Hardware")) {
                    stringBuffer.append(",").append(str);
                }
            }
            return stringBuffer.toString();
        } catch (IOException e) {
            e.printStackTrace();
            return "";
        }
    }

    public static boolean isEmulator(Context context) {
        Intent intent = new Intent();
        intent.setData(Uri.parse("tel:123456"));
        intent.setAction("android.intent.action.DIAL");
        boolean z = intent.resolveActivity(context.getPackageManager()) != null;
        if (Build.FINGERPRINT.startsWith(MessengerShareContentUtility.TEMPLATE_GENERIC_TYPE) || Build.FINGERPRINT.toLowerCase().contains("vbox") || Build.FINGERPRINT.toLowerCase().contains("test-keys") || Build.MODEL.contains("google_sdk") || Build.MODEL.contains("Emulator") || Build.MODEL.contains("MuMu") || Build.MODEL.contains("virtual") || Build.SERIAL.equalsIgnoreCase("android") || Build.MANUFACTURER.contains("Genymotion")) {
            return true;
        }
        return (Build.BRAND.startsWith(MessengerShareContentUtility.TEMPLATE_GENERIC_TYPE) && Build.DEVICE.startsWith(MessengerShareContentUtility.TEMPLATE_GENERIC_TYPE)) || "google_sdk".equals(Build.PRODUCT) || ((TelephonyManager) context.getSystemService("phone")).getNetworkOperatorName().toLowerCase().equals("android") || !z;
    }

    public static String getSimpleDeviceInfo(Context context) {
        DisplayMetrics displayMetrics = new DisplayMetrics();
        ((Activity) context).getWindowManager().getDefaultDisplay().getMetrics(displayMetrics);
        StringBuilder sb = new StringBuilder();
        sb.append("screen:" + displayMetrics.widthPixels + "x" + displayMetrics.heightPixels);
        StringBuilder sb2 = new StringBuilder(" density:");
        sb2.append(displayMetrics.densityDpi);
        sb.append(sb2.toString());
        sb.append("\n");
        sb.append("isNetworkAvailable:" + AOEUtil.isNetworkAvailable(context));
        sb.append("\n");
        int netWorkType = getNetWorkType(context);
        sb.append("networkType:" + netWorkType);
        sb.append("\n");
        sb.append("networkName:" + getNetWorkTypeName(context));
        sb.append("\n");
        if (netWorkType != 1 && netWorkType != 6) {
            try {
                TelephonyManager telephonyManager = (TelephonyManager) context.getSystemService("phone");
                int networkType = telephonyManager.getNetworkType();
                sb.append("operator_name:");
                sb.append(telephonyManager.getNetworkOperatorName());
                sb.append("\n");
                sb.append("network_type:");
                sb.append(networkType);
                sb.append("\n");
                sb.append("network_name:");
                sb.append(getMobileNetworkType(networkType));
                sb.append("\n");
            } catch (Exception unused) {
                sb.append("operators:UNKNOWN\nnetwork_type:0\n");
            }
        }
        return sb.toString();
    }

    public static String getNetWorkTypeName(Context context) {
        NetworkInfo activeNetworkInfo;
        ConnectivityManager connectivityManager = (ConnectivityManager) context.getApplicationContext().getSystemService("connectivity");
        if (connectivityManager == null || (activeNetworkInfo = connectivityManager.getActiveNetworkInfo()) == null) {
            return "UNKNOWN";
        }
        return activeNetworkInfo.getTypeName();
    }

    public static int getNetWorkType(Context context) {
        NetworkInfo activeNetworkInfo;
        ConnectivityManager connectivityManager = (ConnectivityManager) context.getApplicationContext().getSystemService("connectivity");
        if (connectivityManager == null || (activeNetworkInfo = connectivityManager.getActiveNetworkInfo()) == null) {
            return -1;
        }
        return activeNetworkInfo.getType();
    }

    public static String getMobileNetworkType(int i) {
        String str;
        if (i != 4) {
            str = "UNKNOWN";
        } else {
            str = "CDMA";
        }
        if (i == 2) {
            str = "EDGE";
        }
        if (i == 5) {
            str = "EVDO_0";
        }
        if (i == 6) {
            str = "EVDO_A";
        }
        if (i == 1) {
            str = "GPRS";
        }
        if (i == 8) {
            str = "HSDPA";
        }
        if (i == 10) {
            str = "HSPA";
        }
        if (i == 9) {
            str = "HSUPA";
        }
        if (i == 3) {
            str = "UMTS";
        }
        return i == 0 ? "UNKNOWN" : str;
    }

    public static ISFSObject getDeviceInfo(Context context) {
        String str;
        SFSObject sFSObject = new SFSObject();
        sFSObject.putUtfString("model", Build.MODEL);
        String str2 = Build.VERSION.RELEASE;
        if (str2.equals("N")) {
            sFSObject.putUtfString(AnalyticsSuperLabels.OS_VERSION, "7.0.0");
        } else if (str2.equals("O")) {
            sFSObject.putUtfString(AnalyticsSuperLabels.OS_VERSION, "8.0.0");
        } else if (str2.indexOf(InstructionFileId.DOT) != -1) {
            sFSObject.putUtfString(AnalyticsSuperLabels.OS_VERSION, str2);
        } else {
            sFSObject.putUtfString(AnalyticsSuperLabels.OS_VERSION, "9.9.9");
        }
        sFSObject.putUtfString("os_build", Build.DISPLAY);
        sFSObject.putUtfString("os_fgpt", Build.FINGERPRINT);
        if (Build.VERSION.SDK_INT >= 26) {
            str = "unknown";
        } else {
            str = Build.SERIAL;
        }
        sFSObject.putUtfString("os_serial", str);
        DisplayMetrics displayMetrics = new DisplayMetrics();
        ((Activity) context).getWindowManager().getDefaultDisplay().getMetrics(displayMetrics);
        sFSObject.putInt("screen_w", displayMetrics.widthPixels);
        sFSObject.putInt("screen_h", displayMetrics.heightPixels);
        sFSObject.putInt("screen_density", displayMetrics.densityDpi);
        try {
            TelephonyManager telephonyManager = (TelephonyManager) context.getSystemService("phone");
            sFSObject.putUtfString("operator_name", telephonyManager.getNetworkOperatorName());
            sFSObject.putInt("network_type", telephonyManager.getNetworkType());
        } catch (Exception unused) {
            sFSObject.putUtfString("operators", "UNKNOWN");
            sFSObject.putInt("network_type", 0);
        }
        return sFSObject;
    }

    public static float getScreenDensity() {
        if (dmDensity == 0.0f) {
            try {
                DisplayMetrics displayMetrics = new DisplayMetrics();
                GameContext.getActivityInstance().getWindowManager().getDefaultDisplay().getMetrics(displayMetrics);
                dmDensity = displayMetrics.density;
            } catch (Exception unused) {
                dmDensity = 160.0f;
            }
        }
        return dmDensity;
    }

    public static int hdpiPixelsToScreenDpiPixels(int i) {
        return (int) ((i / 1.5f) * getScreenDensity());
    }

    public static String getDeviceBoard() {
        String str = Build.MODEL;
        return (str.contains("GT-I9300") || str.contains("GT-I9100") || str.contains("GT-S5360") || str.contains("GT-N7000") || str.contains("Nexus 7") || str.contains("GT-N7100") || str.contains("GT-S5830i") || str.contains("GT-S5360L") || str.contains("GT-S5830") || str.contains("GT-P5110")) ? str : "";
    }

    public static boolean isAvailableShortCutSystem() {
        String str = Build.BOARD;
        return (str.contains("MI") || str.contains("mx")) ? false : true;
    }
}
