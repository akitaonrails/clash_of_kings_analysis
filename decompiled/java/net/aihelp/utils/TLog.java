package net.aihelp.utils;

import android.text.TextUtils;
import android.util.Log;
import com.facebook.internal.security.CertificateUtil;

/* JADX INFO: loaded from: classes6.dex */
public class TLog {
    private static boolean DEBUG = false;
    private static final int MAX_LENGTH = 3072;

    public static void initLog(boolean z) {
        DEBUG = z;
    }

    private static synchronized String getTAG(String... strArr) {
        StringBuilder sb = new StringBuilder();
        for (StackTraceElement stackTraceElement : Thread.currentThread().getStackTrace()) {
            if (!stackTraceElement.isNativeMethod() && !stackTraceElement.getClassName().equals(Thread.class.getName()) && !stackTraceElement.getClassName().equals(TLog.class.getName())) {
                String str = "AIHelp ";
                if (strArr != null && strArr.length > 0) {
                    str = String.format("%s ", strArr[0]);
                }
                sb.append(str);
                sb.append(">> (");
                sb.append(stackTraceElement.getFileName());
                sb.append(CertificateUtil.DELIMITER);
                sb.append(stackTraceElement.getLineNumber());
                sb.append(")");
                return sb.toString();
            }
        }
        return "";
    }

    public static synchronized void e(String str) {
        e("", str);
    }

    public static synchronized void e(String str, String str2) {
        if (DEBUG && !TextUtils.isEmpty(str2)) {
            for (String str3 : splitStr(str2)) {
                Log.e(getTAG(str), str3);
            }
        }
    }

    public static synchronized void json(String str, String str2) {
        if (DEBUG && !TextUtils.isEmpty(str2)) {
            String tag = getTAG(new String[0]);
            try {
                for (String str3 : splitStr(formatJson(str, str2))) {
                    Log.e(getTAG(new String[0]), str3);
                }
            } catch (Exception e) {
                e.printStackTrace();
                Log.e(tag, e.toString());
            }
        }
    }

    private static String[] splitStr(String str) {
        try {
            int length = str.length();
            int i = (length / MAX_LENGTH) + 1;
            String[] strArr = new String[i];
            int i2 = 0;
            for (int i3 = 0; i3 < i; i3++) {
                int i4 = i2 + MAX_LENGTH;
                if (i4 < length) {
                    strArr[i3] = str.substring(i2, i4);
                    i2 = i4;
                } else {
                    strArr[i3] = str.substring(i2, length);
                    i2 = length;
                }
            }
            return strArr;
        } catch (Exception e) {
            e.printStackTrace();
            return new String[0];
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:23:0x003f  */
    /* JADX WARN: Removed duplicated region for block: B:28:0x005a  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static java.lang.String formatJson(java.lang.String r9, java.lang.String r10) {
        /*
            java.lang.String r0 = ""
            if (r10 == 0) goto L95
            boolean r1 = r0.equals(r10)
            if (r1 == 0) goto Lc
            goto L95
        Lc:
            java.lang.StringBuilder r0 = new java.lang.StringBuilder
            r0.<init>()
            r1 = 0
            r2 = 0
            r3 = 0
            r4 = 0
        L15:
            int r5 = r10.length()
            if (r1 >= r5) goto L90
            char r5 = r10.charAt(r1)
            r6 = 34
            r7 = 92
            if (r5 == r6) goto L85
            r6 = 44
            r8 = 10
            if (r5 == r6) goto L77
            r2 = 91
            if (r5 == r2) goto L5a
            r2 = 93
            if (r5 == r2) goto L3f
            r2 = 123(0x7b, float:1.72E-43)
            if (r5 == r2) goto L5a
            r2 = 125(0x7d, float:1.75E-43)
            if (r5 == r2) goto L3f
            r0.append(r5)
            goto L8c
        L3f:
            if (r3 != 0) goto L49
            r0.append(r8)
            int r4 = r4 + (-1)
            addIndentBlank(r0, r4)
        L49:
            r0.append(r5)
            int r2 = r10.length()
            int r2 = r2 + (-1)
            if (r1 != r2) goto L8c
            java.lang.String r2 = "\n\t"
            r0.append(r2)
            goto L8c
        L5a:
            if (r1 != 0) goto L69
            java.lang.String r2 = "\t\n"
            r0.append(r2)
            r0.append(r9)
            java.lang.String r2 = ": \n\n"
            r0.append(r2)
        L69:
            r0.append(r5)
            if (r3 != 0) goto L8c
            r0.append(r8)
            int r4 = r4 + 1
            addIndentBlank(r0, r4)
            goto L8c
        L77:
            r0.append(r5)
            if (r2 == r7) goto L8c
            if (r3 != 0) goto L8c
            r0.append(r8)
            addIndentBlank(r0, r4)
            goto L8c
        L85:
            if (r2 == r7) goto L89
            r3 = r3 ^ 1
        L89:
            r0.append(r5)
        L8c:
            int r1 = r1 + 1
            r2 = r5
            goto L15
        L90:
            java.lang.String r9 = r0.toString()
            return r9
        L95:
            return r0
        */
        throw new UnsupportedOperationException("Method not decompiled: net.aihelp.utils.TLog.formatJson(java.lang.String, java.lang.String):java.lang.String");
    }

    private static void addIndentBlank(StringBuilder sb, int i) {
        for (int i2 = 0; i2 < i; i2++) {
            sb.append('\t');
        }
    }

    public static void l(String str, boolean z) {
        if (DEBUG) {
            getTAG(new String[0]);
        }
    }
}
