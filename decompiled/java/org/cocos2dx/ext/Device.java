package org.cocos2dx.ext;

import android.app.ActivityManager;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.net.Uri;
import android.os.Build;
import android.os.Debug;
import android.os.Environment;
import android.os.StatFs;
import android.text.ClipboardManager;
import android.util.Log;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.facebook.internal.security.CertificateUtil;
import com.naver.glink.android.sdk.ChannelCodes;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.net.Inet4Address;
import java.net.InterfaceAddress;
import java.net.NetworkInterface;
import java.util.ArrayList;
import java.util.Enumeration;
import java.util.Locale;
import java.util.TimeZone;
import org.hcg.IF.IF;
import org.hcg.util.GameContext;

/* JADX INFO: loaded from: classes7.dex */
public class Device {
    private static Context _context;
    private static ClipboardManager clipboard;

    public static void init(Context context) {
        _context = context;
        clipboard = (ClipboardManager) context.getSystemService("clipboard");
    }

    public static String getLanguage() {
        String language = Locale.getDefault().getLanguage();
        if (language.compareTo("zh") != 0) {
            return language;
        }
        String string = Locale.getDefault().toString();
        if (string.startsWith(ChannelCodes.CHINESE_SIMPLIFIED) || string.endsWith("Hans")) {
            return "zh-Hans";
        }
        return "zh-Hant";
    }

    public static int getAndroidSdkLevel() {
        return Build.VERSION.SDK_INT;
    }

    public static String clipboardGetText() {
        try {
            return clipboard.getText().toString();
        } catch (Exception e) {
            Tracker.reportException(Jni.getGameActivity(), e);
            return "";
        }
    }

    public static void clipboardSetText(final String str) {
        Jni.getGameActivity().runOnUiThread(new Runnable() { // from class: org.cocos2dx.ext.Device.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    Device.clipboard.setText(str);
                } catch (Exception e) {
                    Tracker.reportException(Jni.getGameActivity(), e);
                }
            }
        });
    }

    public static String getHandSetInfo() {
        try {
            String str = "Model:" + Build.MODEL + ",SDKVersion:" + Build.VERSION.SDK + ",SYSVersion:" + Build.VERSION.RELEASE;
            Log.i(Jni.LOG_TAG, "-------HandSetInfo:" + str);
            return str;
        } catch (Exception e) {
            Tracker.reportException(Jni.getGameActivity(), e);
            return "";
        }
    }

    public static String getVersionName() {
        try {
            String str = Jni.getGameActivity().getPackageManager().getPackageInfo(Jni.getGameActivity().getPackageName(), 16384).versionName;
            Log.d("COK_VersionName1", str);
            String[] strArrSplit = str.split("\\.");
            String str2 = strArrSplit[0] + InstructionFileId.DOT + strArrSplit[1] + InstructionFileId.DOT + strArrSplit[2];
            Log.d("COK_VersionName2", str2);
            return str2;
        } catch (Exception e) {
            Tracker.reportException(Jni.getGameActivity(), e);
            return "";
        }
    }

    public static String getVersionCode() {
        try {
            int i = Jni.getGameActivity().getPackageManager().getPackageInfo(Jni.getGameActivity().getPackageName(), 16384).versionCode;
            Log.i(Jni.LOG_TAG, "-------versionCode:" + i);
            return String.valueOf(i);
        } catch (Exception e) {
            Tracker.reportException(Jni.getGameActivity(), e);
            return "";
        }
    }

    public static String getAccountInfo() {
        return "";
    }

    public static String getUid() throws Throwable {
        String publishChannel = IF.getInstance().getPublishImpl().getPublishChannel();
        IF.getInstance().getPublishImpl();
        if (publishChannel == "amazon") {
            return Udid.getPacketUid();
        }
        String uid = Udid.getUid();
        Log.d("KOC", "HelloWorld=" + uid);
        return uid;
    }

    public static String readOldUid() {
        return Udid.readUid();
    }

    public static void saveFabriccmd(String str) {
        IF.getInstance().saveLastcmd(str);
    }

    public static void saveFabricKV(String str, String str2) {
        IF.getInstance().saveKeyValue(str, str2);
    }

    public static void saveCrashlyticsLog(String str) {
        IF.getInstance().saveCrashlyticsLog(str);
    }

    public static String readNewUid() {
        return Udid.readPacketUid();
    }

    public static void saveOldDeviceID(String str) throws Throwable {
        Udid.SaveOldtUid(str);
    }

    public static void saveDeviceID(String str) throws Throwable {
        Udid.SaveWholePacketUid(str);
    }

    public static String getCurrentAndroidUDID() {
        return Udid.getUidFromCloudSharedPreferences();
    }

    public static void saveDataToCloud() throws Throwable {
        Udid.saveDataToCloud();
    }

    public static String[] getProcessName() {
        try {
            ArrayList arrayList = new ArrayList();
            ActivityManager activityManager = (ActivityManager) _context.getSystemService("activity");
            if (activityManager == null) {
                return new String[0];
            }
            for (ActivityManager.RunningAppProcessInfo runningAppProcessInfo : activityManager.getRunningAppProcesses()) {
                if (runningAppProcessInfo != null && runningAppProcessInfo.processName != null) {
                    arrayList.add(runningAppProcessInfo.processName);
                }
            }
            return (String[]) arrayList.toArray(new String[arrayList.size()]);
        } catch (Exception unused) {
            return new String[0];
        }
    }

    public static String[] getAppPackageList() {
        if (IF.isPrivacyAgreed) {
            try {
                System.out.println("getAppPackageList");
                PackageManager packageManager = Jni.getGameActivity().getPackageManager();
                ArrayList arrayList = new ArrayList();
                for (ApplicationInfo applicationInfo : packageManager.getInstalledApplications(8192)) {
                    if ((applicationInfo.flags & 1) <= 0) {
                        String str = applicationInfo.loadLabel(packageManager).toString() + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + applicationInfo.packageName;
                        arrayList.add(str);
                        System.out.println(str);
                    } else if ((applicationInfo.flags & 128) != 0) {
                        String str2 = applicationInfo.loadLabel(packageManager).toString() + "-" + applicationInfo.packageName;
                        arrayList.add(str2);
                        System.out.println(str2);
                    }
                }
                return (String[]) arrayList.toArray(new String[arrayList.size()]);
            } catch (Exception unused) {
            }
        }
        return new String[0];
    }

    public static int getDeviceTimeZone() {
        return TimeZone.getDefault().getRawOffset() / 3600000;
    }

    public static String[] getLocalIP() {
        ArrayList arrayList = new ArrayList();
        try {
            Enumeration<NetworkInterface> networkInterfaces = NetworkInterface.getNetworkInterfaces();
            while (networkInterfaces.hasMoreElements()) {
                for (InterfaceAddress interfaceAddress : networkInterfaces.nextElement().getInterfaceAddresses()) {
                    if (interfaceAddress.getAddress() instanceof Inet4Address) {
                        Inet4Address inet4Address = (Inet4Address) interfaceAddress.getAddress();
                        if (!inet4Address.isLoopbackAddress()) {
                            arrayList.add(inet4Address.toString());
                        }
                    }
                }
            }
        } catch (IOException unused) {
        }
        return (String[]) arrayList.toArray(new String[arrayList.size()]);
    }

    public static String getChannel() {
        return "Android";
    }

    public static boolean hasEnoughSpace(int i) {
        StatFs statFs = new StatFs(_context.getCacheDir().getAbsolutePath());
        long availableBlocksLong = (statFs.getAvailableBlocksLong() / 1024) * statFs.getBlockSizeLong();
        if (i <= availableBlocksLong) {
            return true;
        }
        Log.i(Jni.LOG_TAG, "-------need size:" + i);
        Log.i(Jni.LOG_TAG, "-------free size:" + availableBlocksLong);
        return false;
    }

    public static String getPackageName() {
        return GameContext.getGamePublisher().getPackageName();
    }

    public static String getDeviceType() {
        int i = GameContext.getActivityInstance().getResources().getConfiguration().screenLayout & 15;
        if (i == 1 || i == 2) {
            return "phone";
        }
        if (i == 3 || i == 4) {
            return "tablet";
        }
        return null;
    }

    public static String getDeviceName() {
        return Build.MODEL;
    }

    public static String getDeviceManufacturer() {
        return Build.MANUFACTURER;
    }

    public static String getOsName() {
        return "android";
    }

    public static String getOsVersion() {
        return Build.VERSION.RELEASE;
    }

    public static String getCountry() {
        return GameContext.getActivityInstance().getResources().getConfiguration().locale.getCountry();
    }

    public static String getDisplayWidth() {
        return String.valueOf(GameContext.getActivityInstance().getResources().getDisplayMetrics().widthPixels);
    }

    public static String getDisplayHeight() {
        return String.valueOf(GameContext.getActivityInstance().getResources().getDisplayMetrics().heightPixels);
    }

    public static String getFacebookAttributionId() throws Throwable {
        Cursor cursorQuery;
        Cursor cursor = null;
        try {
            cursorQuery = GameContext.getActivityInstance().getContentResolver().query(Uri.parse("content://com.facebook.katana.provider.AttributionIdProvider"), new String[]{"aid"}, null, null, null);
            if (cursorQuery == null) {
                if (cursorQuery != null) {
                    cursorQuery.close();
                }
                return null;
            }
            try {
                if (!cursorQuery.moveToFirst()) {
                    if (cursorQuery != null) {
                        cursorQuery.close();
                    }
                    return null;
                }
                String string = cursorQuery.getString(cursorQuery.getColumnIndex("aid"));
                if (cursorQuery != null) {
                    cursorQuery.close();
                }
                return string;
            } catch (Exception unused) {
                if (cursorQuery != null) {
                    cursorQuery.close();
                }
                return null;
            } catch (Throwable th) {
                th = th;
                cursor = cursorQuery;
                if (cursor != null) {
                    cursor.close();
                }
                throw th;
            }
        } catch (Exception unused2) {
            cursorQuery = null;
        } catch (Throwable th2) {
            th = th2;
        }
    }

    public static boolean isLowMemory() {
        Context context = _context;
        if (context == null) {
            return false;
        }
        return new ActivityManager.MemoryInfo().lowMemory;
    }

    public static boolean isLowMemDevice() {
        int deviceMem = getDeviceMem();
        Log.d("cocos2d-x debug info", "isLowMemDevice() 2");
        if (deviceMem == 0) {
            return false;
        }
        Log.d("totlaMomery", "total mem fuck size Device is " + deviceMem);
        return deviceMem < 800;
    }

    public static int getDeviceMem() {
        Log.d("cocos2d-x debug info", "isLowMemDevice() 2");
        try {
            BufferedReader bufferedReader = new BufferedReader(new FileReader("/proc/meminfo"), 8192);
            String line = bufferedReader.readLine();
            String[] strArrSplit = line.split("\\s+");
            for (String str : strArrSplit) {
                Log.i(line, str + "\t");
            }
            int iIntValue = Integer.valueOf(strArrSplit[1]).intValue() / 1024;
            bufferedReader.close();
            Log.d("totlaMomery", "total mem fuck size Device is " + iIntValue);
            return iIntValue;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public static String cpuInfo() {
        StringBuilder sb = new StringBuilder();
        sb.append(Build.CPU_ABI);
        sb.append(",");
        if (new File("/proc/cpuinfo").exists()) {
            try {
                BufferedReader bufferedReader = new BufferedReader(new FileReader(new File("/proc/cpuinfo")));
                String line = bufferedReader.readLine();
                if (line != null) {
                    int iIndexOf = line.indexOf(CertificateUtil.DELIMITER);
                    if (-1 != iIndexOf) {
                        line = line.substring(iIndexOf + 1);
                    }
                    sb.append(line);
                }
                bufferedReader.close();
            } catch (IOException e) {
                e.printStackTrace();
            }
        }
        return sb.toString();
    }

    public static long diskTotal() {
        StatFs statFs = new StatFs(Environment.getRootDirectory().getAbsolutePath());
        return statFs.getBlockCountLong() * statFs.getBlockSizeLong();
    }

    public static long diskFree() {
        StatFs statFs = new StatFs(Environment.getRootDirectory().getAbsolutePath());
        return statFs.getAvailableBlocksLong() * statFs.getBlockSizeLong();
    }

    public static float availMem() {
        ActivityManager activityManager;
        Context context = _context;
        if (context == null || (activityManager = (ActivityManager) context.getSystemService("activity")) == null) {
            return 0.0f;
        }
        activityManager.getMemoryInfo(new ActivityManager.MemoryInfo());
        double d = r1.availMem / 1048576.0d;
        Log.d("memStats", String.format("availMem: %.2f", Double.valueOf(d)));
        return (float) d;
    }

    public static float totalMem() {
        ActivityManager activityManager;
        Context context = _context;
        if (context == null || (activityManager = (ActivityManager) context.getSystemService("activity")) == null) {
            return 0.0f;
        }
        activityManager.getMemoryInfo(new ActivityManager.MemoryInfo());
        double d = r1.totalMem / 1048576.0d;
        Log.d("memStats", String.format("totalMem: %.2f", Double.valueOf(d)));
        return (float) d;
    }

    public static float usedMem() {
        Debug.getMemoryInfo(new Debug.MemoryInfo());
        Log.d("memStats", String.format("usedMem: %.2f", Float.valueOf(r0.getTotalPss() / 1024.0f)));
        return r0.getTotalPss() / 1024.0f;
    }

    public static String getCpuTemparature() {
        String string;
        try {
            String line = new BufferedReader(new FileReader("/sys/class/thermal/thermal_zone0/type")).readLine();
            if (line == null) {
                line = null;
            }
            String line2 = new BufferedReader(new FileReader("/sys/class/thermal/thermal_zone0/temp")).readLine();
            if (line2 == null) {
                return null;
            }
            long j = Long.parseLong(line2);
            if (j < 0) {
                string = "Unknow";
            } else {
                if (j > 1000) {
                    j /= 1000;
                }
                StringBuilder sb = new StringBuilder();
                sb.append(j);
                sb.append("");
                string = sb.toString();
            }
            return line + " : " + string;
        } catch (IOException e) {
            e.printStackTrace();
            return "error";
        }
    }

    public static void showWebView(String str) {
        try {
            Intent intent = new Intent("android.intent.action.VIEW");
            intent.setData(Uri.parse(str));
            IF.getInstance().startActivity(intent);
        } catch (Exception unused) {
        }
    }
}
