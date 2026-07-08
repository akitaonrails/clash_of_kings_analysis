package org.hcg.IF.crash;

import android.content.Context;
import android.os.Process;
import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.COKPackageManager;
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;
import org.cocos2dx.ext.Device;

/* JADX INFO: loaded from: classes7.dex */
public class CrashReportManager {

    public interface CrashReportApi {
        void buglyLog(int i, String str, String str2);

        void init(Context context);

        void setUserId(String str);
    }

    public static void init(Context context) {
        Factory.create().init(context);
    }

    public static void buglyLog(int i, String str, String str2) {
        Factory.create().buglyLog(i, str, str2);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static String getProcessName(int i) {
        BufferedReader bufferedReader;
        try {
            bufferedReader = new BufferedReader(new FileReader("/proc/" + i + "/cmdline"));
            try {
                String line = bufferedReader.readLine();
                if (!TextUtils.isEmpty(line)) {
                    line = line.trim();
                }
                try {
                    bufferedReader.close();
                } catch (IOException e) {
                    e.printStackTrace();
                }
                return line;
            } catch (Throwable th) {
                th = th;
                try {
                    th.printStackTrace();
                    return null;
                } finally {
                    if (bufferedReader != null) {
                        try {
                            bufferedReader.close();
                        } catch (IOException e2) {
                            e2.printStackTrace();
                        }
                    }
                }
            }
        } catch (Throwable th2) {
            th = th2;
            bufferedReader = null;
        }
    }

    public static class Factory {
        public static CrashReportApi create() {
            return new BuglyCrashReportApi();
        }
    }

    static class BuglyCrashReportApi implements CrashReportApi {
        private static final String BUGLY_APP_ID = "eea811122a";
        private static final int DELAY_TIME = 20000;
        private static final String TAG = "BuglyCrashReportApi";

        BuglyCrashReportApi() {
        }

        @Override // org.hcg.IF.crash.CrashReportManager.CrashReportApi
        public void init(Context context) {
            try {
                String packageName = context.getPackageName();
                String processName = CrashReportManager.getProcessName(Process.myPid());
                Class<?> cls = Class.forName("com.tencent.bugly.crashreport.CrashReport$UserStrategy");
                Object objNewInstance = cls.getConstructor(Context.class).newInstance(context);
                cls.getMethod("setUploadProcess", Boolean.TYPE).invoke(objNewInstance, Boolean.valueOf(processName == null || processName.equals(packageName)));
                cls.getMethod("setAppReportDelay", Long.TYPE).invoke(objNewInstance, Integer.valueOf(DELAY_TIME));
                SDKLog.i(TAG, "packageName: " + packageName + ", processName: " + processName + ", isDebug: " + isDebug(context));
                Log.i(TAG, "packageName: " + packageName + ", processName: " + processName + ", isDebug: " + isDebug(context));
                if (!isDebug(context)) {
                    Class<?> cls2 = Class.forName("com.tencent.bugly.crashreport.CrashReport");
                    cls2.getMethod("initCrashReport", Context.class, String.class, Boolean.TYPE, cls).invoke(null, context.getApplicationContext(), BUGLY_APP_ID, false, objNewInstance);
                    cls2.getMethod("putUserData", Context.class, String.class, String.class).invoke(null, context.getApplicationContext(), "versionCode", Device.getVersionCode());
                }
                SDKLog.d(TAG, "init success");
            } catch (Exception e) {
                SDKLog.e(TAG, "init err: ", e);
            }
        }

        private boolean isDebug(Context context) {
            return COKPackageManager.isInner(context);
        }

        @Override // org.hcg.IF.crash.CrashReportManager.CrashReportApi
        public void setUserId(String str) {
            try {
                Log.i(TAG, "setUserId:" + str);
                Class.forName("com.tencent.bugly.crashreport.CrashReport").getMethod("setUserId", String.class).invoke(null, str);
            } catch (Exception e) {
                SDKLog.e(TAG, "setUserId err: ", e);
            }
        }

        @Override // org.hcg.IF.crash.CrashReportManager.CrashReportApi
        public void buglyLog(int i, String str, String str2) {
            try {
                Class<?> cls = Class.forName("com.tencent.bugly.crashreport.BuglyLog");
                String str3 = "v";
                if (i != 2) {
                    if (i == 3) {
                        str3 = "d";
                    } else if (i == 4) {
                        str3 = "i";
                    } else if (i == 5) {
                        str3 = "w";
                    } else if (i == 6) {
                        str3 = "e";
                    }
                }
                cls.getMethod(str3, String.class, String.class).invoke(null, str, str2);
            } catch (Exception e) {
                SDKLog.e(TAG, "buglyLog err: ", e);
            }
        }
    }
}
