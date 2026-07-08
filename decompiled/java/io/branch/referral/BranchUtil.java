package io.branch.referral;

import android.app.ActivityManager;
import android.content.Context;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.content.res.Resources;
import android.graphics.drawable.Drawable;
import io.branch.referral.BranchJsonConfig;
import java.io.IOException;
import java.io.InputStream;
import java.util.Iterator;
import java.util.jar.JarFile;
import net.sf.json.xml.JSONTypes;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public class BranchUtil {
    private static boolean isTestModeEnabled_ = false;
    private static Boolean testModeEnabledViaCompileTimeConfiguration;

    public static boolean isDebugEnabled() {
        return false;
    }

    static void shutDown() {
        isTestModeEnabled_ = false;
        testModeEnabledViaCompileTimeConfiguration = null;
    }

    static boolean checkTestMode(Context context) {
        if (!isTestModeEnabled_ && testModeEnabledViaCompileTimeConfiguration == null) {
            BranchJsonConfig branchJsonConfig = BranchJsonConfig.getInstance(context);
            if (branchJsonConfig.isValid(BranchJsonConfig.BranchJsonKey.useTestInstance)) {
                Boolean useTestInstance = branchJsonConfig.getUseTestInstance();
                isTestModeEnabled_ = useTestInstance != null ? useTestInstance.booleanValue() : false;
            } else {
                isTestModeEnabled_ = readTestMode(context);
            }
            testModeEnabledViaCompileTimeConfiguration = Boolean.valueOf(isTestModeEnabled_);
        }
        return isTestModeEnabled_;
    }

    private static boolean readTestMode(Context context) {
        boolean z;
        try {
            ApplicationInfo applicationInfo = context.getPackageManager().getApplicationInfo(context.getPackageName(), 128);
            if (applicationInfo.metaData != null && applicationInfo.metaData.containsKey("io.branch.sdk.TestMode")) {
                z = applicationInfo.metaData.getBoolean("io.branch.sdk.TestMode", false);
            } else {
                Resources resources = context.getResources();
                z = Boolean.parseBoolean(resources.getString(resources.getIdentifier("io.branch.sdk.TestMode", JSONTypes.STRING, context.getPackageName())));
            }
            return z;
        } catch (Exception unused) {
            return isTestModeEnabled_;
        }
    }

    public static String readBranchKey(Context context) {
        BranchJsonConfig branchJsonConfig = BranchJsonConfig.getInstance(context);
        String branchKey = branchJsonConfig.isValid() ? branchJsonConfig.getBranchKey() : null;
        if (branchKey != null) {
            return branchKey;
        }
        String str = isTestModeEnabled() ? "io.branch.sdk.BranchKey.test" : "io.branch.sdk.BranchKey";
        try {
            ApplicationInfo applicationInfo = context.getPackageManager().getApplicationInfo(context.getPackageName(), 128);
            if (applicationInfo.metaData != null && (branchKey = applicationInfo.metaData.getString(str)) == null && isTestModeEnabled()) {
                branchKey = applicationInfo.metaData.getString("io.branch.sdk.BranchKey");
            }
        } catch (PackageManager.NameNotFoundException unused) {
        }
        if (branchKey != null) {
            return branchKey;
        }
        Resources resources = context.getResources();
        return resources.getString(resources.getIdentifier(str, JSONTypes.STRING, context.getPackageName()));
    }

    public static boolean isTestModeEnabled() {
        return isTestModeEnabled_;
    }

    static void setTestMode(boolean z) {
        isTestModeEnabled_ = z;
    }

    public static String decodeResourceId(Context context, int i) {
        if (i == -1) {
            return null;
        }
        try {
            return context.getResources().getString(i);
        } catch (Exception unused) {
            return null;
        }
    }

    public static class JsonReader {
        private final JSONObject jsonObject;

        public JsonReader(JSONObject jSONObject) {
            JSONObject jSONObject2 = new JSONObject();
            try {
                jSONObject2 = new JSONObject(jSONObject.toString());
            } catch (JSONException unused) {
            }
            this.jsonObject = jSONObject2;
        }

        public JSONObject getJsonObject() {
            return this.jsonObject;
        }

        public int readOutInt(String str) {
            int iOptInt = this.jsonObject.optInt(str);
            this.jsonObject.remove(str);
            return iOptInt;
        }

        public Integer readOutInt(String str, Integer num) {
            if (!this.jsonObject.has(str)) {
                return num;
            }
            Integer numValueOf = Integer.valueOf(this.jsonObject.optInt(str));
            this.jsonObject.remove(str);
            return numValueOf;
        }

        public String readOutString(String str) {
            String strOptString = this.jsonObject.optString(str);
            this.jsonObject.remove(str);
            return strOptString;
        }

        public String readOutString(String str, String str2) {
            String strOptString = this.jsonObject.optString(str, str2);
            this.jsonObject.remove(str);
            return strOptString;
        }

        public long readOutLong(String str) {
            long jOptLong = this.jsonObject.optLong(str);
            this.jsonObject.remove(str);
            return jOptLong;
        }

        public double readOutDouble(String str) {
            double dOptDouble = this.jsonObject.optDouble(str);
            this.jsonObject.remove(str);
            return dOptDouble;
        }

        public Double readOutDouble(String str, Double d) {
            if (!this.jsonObject.has(str)) {
                return d;
            }
            Double dValueOf = Double.valueOf(this.jsonObject.optDouble(str));
            this.jsonObject.remove(str);
            return dValueOf;
        }

        public boolean readOutBoolean(String str) {
            boolean zOptBoolean = this.jsonObject.optBoolean(str);
            this.jsonObject.remove(str);
            return zOptBoolean;
        }

        public JSONArray readOutJsonArray(String str) {
            JSONArray jSONArrayOptJSONArray = this.jsonObject.optJSONArray(str);
            this.jsonObject.remove(str);
            return jSONArrayOptJSONArray;
        }

        public Object readOut(String str) {
            Object objOpt = this.jsonObject.opt(str);
            this.jsonObject.remove(str);
            return objOpt;
        }

        public boolean has(String str) {
            return this.jsonObject.has(str);
        }

        public Iterator<String> keys() {
            return this.jsonObject.keys();
        }
    }

    public static Drawable getDrawable(Context context, int i) {
        return context.getResources().getDrawable(i, context.getTheme());
    }

    public static int dpToPx(Context context, int i) {
        return Math.round(i * (context.getResources().getDisplayMetrics().xdpi / 160.0f));
    }

    public static boolean isLowOnMemory(Context context) {
        ActivityManager activityManager = (ActivityManager) context.getSystemService("activity");
        ActivityManager.MemoryInfo memoryInfo = new ActivityManager.MemoryInfo();
        activityManager.getMemoryInfo(memoryInfo);
        return memoryInfo.lowMemory;
    }

    public static JSONObject getDeepLinkSchemes(Context context) throws Throwable {
        JarFile jarFile;
        InputStream inputStream;
        JSONObject jSONObjectDecompressXMLForValidator = null;
        jSONObjectDecompressXMLForValidator = null;
        jSONObjectDecompressXMLForValidator = null;
        inputStream = null;
        InputStream inputStream2 = null;
        jSONObjectDecompressXMLForValidator = null;
        try {
            if (!isLowOnMemory(context)) {
                try {
                    jarFile = new JarFile(context.getPackageManager().getApplicationInfo(context.getPackageName(), 0).publicSourceDir);
                    try {
                        inputStream = jarFile.getInputStream(jarFile.getEntry("AndroidManifest.xml"));
                        try {
                            byte[] bArr = new byte[inputStream.available()];
                            inputStream.read(bArr);
                            jSONObjectDecompressXMLForValidator = new ApkParser().decompressXMLForValidator(bArr, context);
                            if (inputStream != null) {
                                inputStream.close();
                            }
                        } catch (Exception unused) {
                            if (inputStream != null) {
                                inputStream.close();
                            }
                            if (jarFile != null) {
                            }
                            return jSONObjectDecompressXMLForValidator;
                        } catch (Throwable th) {
                            th = th;
                            inputStream2 = inputStream;
                            if (inputStream2 != null) {
                                try {
                                    inputStream2.close();
                                } catch (IOException unused2) {
                                    throw th;
                                }
                            }
                            if (jarFile != null) {
                                jarFile.close();
                            }
                            throw th;
                        }
                    } catch (Exception unused3) {
                        inputStream = null;
                    } catch (Throwable th2) {
                        th = th2;
                    }
                } catch (Exception unused4) {
                    jarFile = null;
                    inputStream = null;
                } catch (Throwable th3) {
                    th = th3;
                    jarFile = null;
                }
                jarFile.close();
            }
        } catch (IOException unused5) {
        }
        return jSONObjectDecompressXMLForValidator;
    }
}
