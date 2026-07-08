package com.sobot.web.utils;

import android.app.ActivityManager;
import android.app.KeyguardManager;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.Matrix;
import android.media.ExifInterface;
import android.os.Environment;
import android.os.Looper;
import android.text.TextUtils;
import com.alibaba.fastjson.asm.Opcodes;
import com.google.android.gms.ads.RequestConfiguration;
import com.sobot.web.model.SobotConfigBuilder;
import java.io.File;
import java.io.IOException;
import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.text.DecimalFormat;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/* JADX INFO: loaded from: classes5.dex */
public class CommonUtils {
    private static final String CACHE_DIR = "cache";
    private static final String ROOT_DIR = "sobot";

    /* JADX WARN: Removed duplicated region for block: B:40:0x0049 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static long getFileSize(java.lang.String r4) throws java.lang.Throwable {
        /*
            java.io.File r0 = new java.io.File
            r0.<init>(r4)
            r1 = 0
            r4 = 0
            boolean r3 = r0.exists()     // Catch: java.lang.Throwable -> L31 java.lang.Exception -> L35
            if (r3 == 0) goto L1c
            java.io.FileInputStream r3 = new java.io.FileInputStream     // Catch: java.lang.Throwable -> L31 java.lang.Exception -> L35
            r3.<init>(r0)     // Catch: java.lang.Throwable -> L31 java.lang.Exception -> L35
            int r4 = r3.available()     // Catch: java.lang.Exception -> L1a java.lang.Throwable -> L46
            long r1 = (long) r4
            r4 = r3
            goto L26
        L1a:
            r4 = move-exception
            goto L38
        L1c:
            r0.createNewFile()     // Catch: java.lang.Throwable -> L31 java.lang.Exception -> L35
            java.io.PrintStream r0 = java.lang.System.out     // Catch: java.lang.Throwable -> L31 java.lang.Exception -> L35
            java.lang.String r3 = "文件不存在"
            r0.println(r3)     // Catch: java.lang.Throwable -> L31 java.lang.Exception -> L35
        L26:
            if (r4 == 0) goto L30
            r4.close()     // Catch: java.io.IOException -> L2c
            goto L30
        L2c:
            r4 = move-exception
            r4.printStackTrace()
        L30:
            return r1
        L31:
            r0 = move-exception
            r3 = r4
            r4 = r0
            goto L47
        L35:
            r0 = move-exception
            r3 = r4
            r4 = r0
        L38:
            r4.printStackTrace()     // Catch: java.lang.Throwable -> L46
            if (r3 == 0) goto L45
            r3.close()     // Catch: java.io.IOException -> L41
            goto L45
        L41:
            r4 = move-exception
            r4.printStackTrace()
        L45:
            return r1
        L46:
            r4 = move-exception
        L47:
            if (r3 == 0) goto L51
            r3.close()     // Catch: java.io.IOException -> L4d
            goto L51
        L4d:
            r0 = move-exception
            r0.printStackTrace()
        L51:
            throw r4
        */
        throw new UnsupportedOperationException("Method not decompiled: com.sobot.web.utils.CommonUtils.getFileSize(java.lang.String):long");
    }

    public static String formetFileSize(long j) {
        DecimalFormat decimalFormat = new DecimalFormat("#.00");
        if (j < 1024) {
            return decimalFormat.format(j) + "B";
        }
        if (j < 1048576) {
            return decimalFormat.format(j / 1024.0d) + "K";
        }
        if (j < 1073741824) {
            return decimalFormat.format(j / 1048576.0d) + "M";
        }
        return decimalFormat.format(j / 1.073741824E9d) + RequestConfiguration.MAX_AD_CONTENT_RATING_G;
    }

    public static boolean isExitsSdcard() {
        return Environment.getExternalStorageState().equals("mounted");
    }

    public static String getSDCardRootPath(Context context) {
        if (isExitsSdcard()) {
            String str = context.getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS).getPath() + File.separator + CACHE_DIR + File.separator;
            LogUtils.i("SD卡已装入 存储路径：" + str);
            return str;
        }
        String str2 = context.getFilesDir().getPath() + File.separator + ROOT_DIR;
        LogUtils.i("外部存储不可用 存储路径：" + str2);
        return str2;
    }

    public static String getRootDir(Context context) {
        return Environment.getExternalStorageDirectory().getPath() + File.separator + ROOT_DIR + File.separator + encode((context != null ? context.getPackageName() : "") + File.separator + CACHE_DIR);
    }

    public static String getPrivatePath(Context context) {
        return context.getFilesDir().getPath();
    }

    public static int getVersion(Context context) {
        try {
            return context.getPackageManager().getPackageInfo(context.getPackageName(), 0).versionCode;
        } catch (PackageManager.NameNotFoundException unused) {
            return 0;
        }
    }

    public static String getPartnerId(Context context) {
        return getDeviceId(context);
    }

    public static String getDeviceId(Context context) {
        StringBuilder sb = new StringBuilder();
        String stringData = SharedPreferencesUtil.getStringData(context, "deviceId", "");
        if (!TextUtils.isEmpty(stringData)) {
            sb.append(stringData);
            LogUtils.i("deviceId:" + sb.toString());
            return sb.toString();
        }
        String str = UUID.randomUUID().toString() + System.currentTimeMillis();
        sb.append(str);
        SharedPreferencesUtil.saveStringData(context, "deviceId", str);
        LogUtils.i("deviceId:" + sb.toString());
        return sb.toString();
    }

    public static String getPackageName(Context context) {
        try {
            return context.getPackageManager().getPackageInfo(context.getPackageName(), 0).packageName;
        } catch (PackageManager.NameNotFoundException unused) {
            return null;
        }
    }

    public static String getVersionName(Context context) {
        try {
            return context.getPackageManager().getPackageInfo(context.getPackageName(), 0).versionName;
        } catch (Exception unused) {
            return "";
        }
    }

    public static synchronized String getAppName(Context context) {
        try {
            int i = context.getPackageManager().getPackageInfo(context.getPackageName(), 0).applicationInfo.labelRes;
            if (i > 0) {
                String string = context.getResources().getString(i);
                if (!TextUtils.isEmpty(string)) {
                    return string;
                }
                return ((Object) context.getPackageManager().getApplicationInfo(getPackageName(context), 128).loadLabel(context.getPackageManager())) + "";
            }
            return ((Object) context.getPackageManager().getApplicationInfo(getPackageName(context), 128).loadLabel(context.getPackageManager())) + "";
        } catch (Exception unused) {
            return "";
        }
    }

    public static String encode(String str) {
        if (str != null) {
            Matcher matcher = Pattern.compile("[\\u4e00-\\u9fa5]").matcher(str);
            while (matcher.find()) {
                String strGroup = matcher.group();
                try {
                    str = str.replaceAll(strGroup, URLEncoder.encode(strGroup, "UTF-8"));
                } catch (UnsupportedEncodingException e) {
                    e.printStackTrace();
                }
            }
        }
        return str;
    }

    public static String encodeStr(String str) {
        if (!TextUtils.isEmpty(str)) {
            try {
                return URLEncoder.encode(str, "UTF-8");
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return str;
    }

    public static String getCurrentDateTime() {
        return new SimpleDateFormat("HH:mm").format(new Date());
    }

    public static String getSobotCloudChatAppKey(Context context) {
        return getPackageName(context) + ".SobotCloudChatAppKey";
    }

    public static Bitmap rotaingImageView(int i, Bitmap bitmap) {
        Matrix matrix = new Matrix();
        matrix.postRotate(i);
        return Bitmap.createBitmap(bitmap, 0, 0, bitmap.getWidth(), bitmap.getHeight(), matrix, true);
    }

    public static int getBitmapDegree(String str) {
        try {
            int attributeInt = new ExifInterface(str).getAttributeInt(androidx.exifinterface.media.ExifInterface.TAG_ORIENTATION, 1);
            if (attributeInt == 3) {
                return Opcodes.GETFIELD;
            }
            if (attributeInt != 6) {
                return attributeInt != 8 ? 0 : 270;
            }
            return 90;
        } catch (IOException e) {
            e.printStackTrace();
            return 0;
        }
    }

    public static boolean isMobileNO(String str) {
        return Pattern.compile("^((13[0-9])|(15[^4,\\D])|(18[0,5-9]))\\d{8}$").matcher(str).matches();
    }

    public static boolean isEmail(String str) {
        return Pattern.compile("^([a-zA-Z0-9_\\-\\.]+)@((\\[[0-9]{1,3}\\.[0-9]{1,3}\\.[0-9]{1,3}\\.)|(([a-zA-Z0-9\\-]+\\.)+))([a-zA-Z]{2,4}|[0-9]{1,3})(\\]?)$").matcher(str).matches();
    }

    public static boolean isServiceWork(Context context, String str) {
        List<ActivityManager.RunningServiceInfo> runningServices = ((ActivityManager) context.getSystemService("activity")).getRunningServices(40);
        if (runningServices.size() <= 0) {
            return false;
        }
        for (int i = 0; i < runningServices.size(); i++) {
            if (runningServices.get(i).service.getClassName().toString().equals(str)) {
                return true;
            }
        }
        return false;
    }

    public static void sendBroadcast(Context context, Intent intent) {
        String packageName = context.getPackageName();
        if (!TextUtils.isEmpty(packageName)) {
            intent.setPackage(packageName);
        }
        context.sendBroadcast(intent);
    }

    public static boolean isScreenLock(Context context) {
        return ((KeyguardManager) context.getSystemService("keyguard")).inKeyguardRestrictedInputMode();
    }

    public static int getTargetSdkVersion(Context context) {
        try {
            return context.getPackageManager().getPackageInfo(context.getPackageName(), 0).applicationInfo.targetSdkVersion;
        } catch (PackageManager.NameNotFoundException e) {
            e.printStackTrace();
            return 0;
        }
    }

    public static String getApplicationName(Context context) {
        PackageManager packageManager;
        ApplicationInfo applicationInfo = null;
        try {
            packageManager = context.getPackageManager();
            try {
                applicationInfo = packageManager.getApplicationInfo(context.getPackageName(), 0);
            } catch (PackageManager.NameNotFoundException unused) {
            }
        } catch (PackageManager.NameNotFoundException unused2) {
            packageManager = null;
        }
        if (applicationInfo == null) {
            return "";
        }
        return (String) packageManager.getApplicationLabel(applicationInfo);
    }

    public static boolean inMainProcess(Context context) {
        try {
            return Looper.getMainLooper().getThread() == Thread.currentThread();
        } catch (Exception unused) {
            return false;
        }
    }

    public static final boolean isClassExists(String str) {
        try {
            Class.forName(str);
            return true;
        } catch (ClassNotFoundException unused) {
            return false;
        }
    }

    public static String appendParametersToUrl(String str, Map<String, Object> map) {
        String str2;
        if (map == null || map.isEmpty()) {
            return str;
        }
        StringBuilder sb = new StringBuilder(str);
        boolean zContains = str.contains("?");
        for (Map.Entry<String, Object> entry : map.entrySet()) {
            if (entry.getValue() != null) {
                if (!zContains) {
                    str2 = "?";
                } else {
                    str2 = "&";
                }
                sb.append(str2);
                sb.append(entry.getKey());
                sb.append("=");
                sb.append(entry.getValue().toString());
                zContains = true;
            }
        }
        return sb.toString();
    }

    public static String appendConfigParametersToUrl(String str, SobotConfigBuilder sobotConfigBuilder) {
        if (sobotConfigBuilder == null) {
            return str;
        }
        StringBuilder sb = new StringBuilder(str);
        boolean zContains = str.contains("?");
        if (sobotConfigBuilder.getLocal() != null && !sobotConfigBuilder.getLocal().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("local=");
            sb.append(sobotConfigBuilder.getLocal());
            zContains = true;
        }
        if (sobotConfigBuilder.getPartnerid() != null && !sobotConfigBuilder.getPartnerid().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("partnerid=");
            sb.append(sobotConfigBuilder.getPartnerid());
            zContains = true;
        }
        if (sobotConfigBuilder.getUname() != null && !sobotConfigBuilder.getUname().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("uname=");
            sb.append(sobotConfigBuilder.getUname());
            zContains = true;
        }
        if (sobotConfigBuilder.getRealname() != null && !sobotConfigBuilder.getRealname().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("realname=");
            sb.append(sobotConfigBuilder.getRealname());
            zContains = true;
        }
        if (sobotConfigBuilder.getEmail() != null && !sobotConfigBuilder.getEmail().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("email=");
            sb.append(sobotConfigBuilder.getEmail());
            zContains = true;
        }
        if (sobotConfigBuilder.getTel() != null && !sobotConfigBuilder.getTel().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("tel=");
            sb.append(sobotConfigBuilder.getTel());
            zContains = true;
        }
        if (sobotConfigBuilder.getRobotid() != null && !sobotConfigBuilder.getRobotid().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("robotid=");
            sb.append(sobotConfigBuilder.getRobotid());
            zContains = true;
        }
        if (sobotConfigBuilder.getQq() != null && !sobotConfigBuilder.getQq().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("qq=");
            sb.append(sobotConfigBuilder.getQq());
            zContains = true;
        }
        if (sobotConfigBuilder.getRemark() != null && !sobotConfigBuilder.getRemark().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("remark=");
            sb.append(sobotConfigBuilder.getRemark());
            zContains = true;
        }
        if (sobotConfigBuilder.getFace() != null && !sobotConfigBuilder.getFace().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("face=");
            sb.append(sobotConfigBuilder.getFace());
            zContains = true;
        }
        if (sobotConfigBuilder.getGroupid() != null && !sobotConfigBuilder.getGroupid().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("groupid=");
            sb.append(sobotConfigBuilder.getGroupid());
            zContains = true;
        }
        if (sobotConfigBuilder.getIs_vip() != null && !sobotConfigBuilder.getIs_vip().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("is_vip=");
            sb.append(sobotConfigBuilder.getIs_vip());
            zContains = true;
        }
        if (sobotConfigBuilder.getVip_level() != null && !sobotConfigBuilder.getVip_level().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("vip_level=");
            sb.append(sobotConfigBuilder.getVip_level());
            zContains = true;
        }
        if (sobotConfigBuilder.getColor() != null && !sobotConfigBuilder.getColor().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("color=");
            sb.append(sobotConfigBuilder.getColor());
            zContains = true;
        }
        if (sobotConfigBuilder.getLocal() != null && !sobotConfigBuilder.getLocal().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("locale=");
            sb.append(sobotConfigBuilder.getLocal());
            zContains = true;
        }
        if (sobotConfigBuilder.getType() != null && !sobotConfigBuilder.getType().isEmpty()) {
            sb.append(zContains ? "&" : "?");
            sb.append("type=");
            sb.append(sobotConfigBuilder.getType());
            zContains = true;
        }
        if (sobotConfigBuilder.getParams() != null && !sobotConfigBuilder.getParams().isEmpty()) {
            for (Map.Entry<String, String> entry : sobotConfigBuilder.getParams().entrySet()) {
                if (entry.getValue() != null && !entry.getValue().isEmpty()) {
                    sb.append(zContains ? "&" : "?");
                    sb.append(entry.getKey());
                    sb.append("=");
                    sb.append(entry.getValue());
                    zContains = true;
                }
            }
        }
        if (sobotConfigBuilder.getCustomer_fields() != null && !sobotConfigBuilder.getCustomer_fields().isEmpty()) {
            for (Map.Entry<String, String> entry2 : sobotConfigBuilder.getCustomer_fields().entrySet()) {
                if (entry2.getValue() != null && !entry2.getValue().isEmpty()) {
                    sb.append(zContains ? "&" : "?");
                    sb.append(entry2.getKey());
                    sb.append("=");
                    sb.append(entry2.getValue());
                    zContains = true;
                }
            }
        }
        return sb.toString();
    }
}
