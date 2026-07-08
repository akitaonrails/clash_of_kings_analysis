package com.sobot.web.utils;

import android.content.Context;
import android.content.pm.PackageManager;
import android.text.TextUtils;
import android.util.Log;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.text.SimpleDateFormat;
import java.util.Date;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
public class LogUtils {
    private static final int MAX_LENGTH = 3072;
    public static boolean allowD = false;
    public static boolean allowE = false;
    public static boolean allowI = false;
    public static boolean allowV = false;
    public static boolean allowW = false;
    public static boolean allowWtf = false;
    private static File file = null;
    public static boolean isCache = true;
    public static boolean isDebug = false;
    private static String mAppName = "sobot_chat";
    public static int maxTime = 3;
    public static String path;

    private LogUtils() {
    }

    public static void init(Context context) {
        PackageManager packageManager = context.getApplicationContext().getPackageManager();
        try {
            mAppName = (String) packageManager.getApplicationLabel(packageManager.getApplicationInfo(context.getPackageName(), 0));
        } catch (PackageManager.NameNotFoundException e) {
            e.printStackTrace();
        }
        if (isCache) {
            setSaveDir(CommonUtils.getSDCardRootPath(context));
        }
    }

    public static void setSaveDir(String str) {
        String str2 = str + "logs";
        path = str2 + File.separator + "sobot_log.txt";
        file = new File(str2);
    }

    public static void setCacheTime(int i) {
        if (i < 0) {
            return;
        }
        maxTime = i;
    }

    private static String generateTag() {
        return "sobot_log";
    }

    public static void setIsDebug(boolean z) {
        isDebug = z;
    }

    public static void setIsCache(boolean z) {
        isCache = z;
    }

    public static synchronized void deleteLogFiles() {
        try {
            File[] fileArrListFiles = file.listFiles();
            if (fileArrListFiles != null && fileArrListFiles.length > 0) {
                for (int i = 0; i < fileArrListFiles.length; i++) {
                    if (fileArrListFiles[i].isFile()) {
                        fileArrListFiles[i].delete();
                    }
                }
            }
        } catch (Exception unused) {
        }
    }

    public static synchronized String getFileContent() {
        File file2 = new File(path);
        if (!file2.exists()) {
            return null;
        }
        String str = "";
        if (!file2.isDirectory() && file2.getName().endsWith("txt")) {
            try {
                FileInputStream fileInputStream = new FileInputStream(file2);
                BufferedReader bufferedReader = new BufferedReader(new InputStreamReader(fileInputStream, "UTF-8"));
                while (true) {
                    String line = bufferedReader.readLine();
                    if (line == null) {
                        break;
                    }
                    str = str + line + "\n";
                }
                fileInputStream.close();
            } catch (FileNotFoundException unused) {
                Log.d("TestFile", "The File doesn't not exist.");
            } catch (IOException e) {
                Log.d("TestFile", e.getMessage());
            }
        }
        return str;
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r3v0 */
    /* JADX WARN: Type inference failed for: r3v1 */
    /* JADX WARN: Type inference failed for: r3v12 */
    /* JADX WARN: Type inference failed for: r3v13 */
    /* JADX WARN: Type inference failed for: r3v14 */
    /* JADX WARN: Type inference failed for: r3v2, types: [java.io.BufferedReader] */
    /* JADX WARN: Type inference failed for: r3v4 */
    /* JADX WARN: Type inference failed for: r3v6 */
    public static synchronized String getLogContent() {
        File file2 = new File(path);
        ?? r3 = 0;
        JSONObject jSONObject = null;
        BufferedReader bufferedReader = null;
        if (!file2.exists()) {
            return null;
        }
        JSONArray jSONArray = new JSONArray();
        try {
            try {
                BufferedReader bufferedReader2 = new BufferedReader(new FileReader(file2));
                while (true) {
                    try {
                        String line = bufferedReader2.readLine();
                        if (line != null) {
                            JSONObject jSONObject2 = new JSONObject(line);
                            jSONArray.put(jSONObject2);
                            jSONObject = jSONObject2;
                        } else {
                            try {
                                break;
                            } catch (IOException e) {
                                e = e;
                                e.printStackTrace();
                            }
                        }
                    } catch (Exception e2) {
                        e = e2;
                        bufferedReader = bufferedReader2;
                        e.printStackTrace();
                        r3 = bufferedReader;
                        if (bufferedReader != null) {
                            try {
                                bufferedReader.close();
                                r3 = bufferedReader;
                            } catch (IOException e3) {
                                e = e3;
                                e.printStackTrace();
                            }
                        }
                    } catch (Throwable th) {
                        th = th;
                        r3 = bufferedReader2;
                        if (r3 != 0) {
                            try {
                                r3.close();
                            } catch (IOException e4) {
                                e4.printStackTrace();
                            }
                        }
                        throw th;
                    }
                }
                bufferedReader2.close();
                r3 = jSONObject;
            } catch (Throwable th2) {
                th = th2;
            }
        } catch (Exception e5) {
            e = e5;
        }
        return jSONArray.toString();
    }

    public static String getLogFilePath() {
        return path;
    }

    public static File getLogFile() {
        return file;
    }

    public static String getLogFileByDate(String str) {
        if (TextUtils.isEmpty(str)) {
            return null;
        }
        File file2 = new File(file, mAppName + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + str + "_log.txt");
        if (file2.exists()) {
            return file2.getAbsolutePath();
        }
        return null;
    }

    public static void printLogPath() {
        Log.i(generateTag(), file.getPath());
    }

    private static String getCurrentTime(String str) {
        return new SimpleDateFormat(str).format(new Date());
    }

    public static void d(String str) {
        if (isDebug && allowD) {
            Log.d(generateTag(), str);
        }
    }

    public static void d(String str, Throwable th) {
        if (isDebug && allowD) {
            Log.d(generateTag(), str, th);
        }
    }

    public static void e(String str) {
        if (isDebug && allowE) {
            Log.e(generateTag(), str);
        }
    }

    public static void e(String str, Throwable th) {
        if (isDebug && allowE) {
            Log.e(generateTag(), str, th);
        }
    }

    public static void i(String str) {
        if (str == null || str.length() <= 30720) {
            try {
                if (isDebug && allowI) {
                    String strGenerateTag = generateTag();
                    if (str.length() > MAX_LENGTH) {
                        Log.i(strGenerateTag + "分段打印开始", str.substring(0, MAX_LENGTH));
                        String strSubstring = str.substring(MAX_LENGTH, str.length());
                        if (str.length() - MAX_LENGTH > MAX_LENGTH) {
                            i(strSubstring);
                            return;
                        }
                        Log.i(strGenerateTag + "分段打印结束", strSubstring);
                        return;
                    }
                    Log.i(strGenerateTag, str);
                }
            } catch (OutOfMemoryError unused) {
            }
        }
    }

    public static void i(String str, Throwable th) {
        if (isDebug && allowI) {
            Log.i(generateTag(), str, th);
        }
    }

    public static void v(String str) {
        if (isDebug && allowV) {
            Log.v(generateTag(), str);
        }
    }

    public static void v(String str, Throwable th) {
        if (isDebug && allowV) {
            Log.v(generateTag(), str, th);
        }
    }

    public static void w(String str) {
        if (isDebug && allowW) {
            Log.w(generateTag(), str);
        }
    }

    public static void w(String str, Throwable th) {
        if (isDebug && allowW) {
            Log.w(generateTag(), str, th);
        }
    }

    public static void w(Throwable th) {
        if (isDebug && allowW) {
            Log.w(generateTag(), th);
        }
    }

    public static void wtf(String str) {
        if (isDebug && allowWtf) {
            Log.wtf(generateTag(), str);
        }
    }

    public static void wtf(String str, Throwable th) {
        if (isDebug && allowWtf) {
            Log.wtf(generateTag(), str, th);
        }
    }

    public static void wtf(Throwable th) {
        if (isDebug && allowWtf) {
            Log.wtf(generateTag(), th);
        }
    }
}
