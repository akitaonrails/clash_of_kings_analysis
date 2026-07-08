package com.sina.weibo.sdk;

import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import android.content.pm.Signature;

/* JADX INFO: loaded from: classes5.dex */
public final class a {

    /* JADX INFO: renamed from: com.sina.weibo.sdk.a$a, reason: collision with other inner class name */
    public static class C0128a {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public String f525a = "com.sina.weibo";
        public int b;
    }

    public static boolean a(Context context, Intent intent) {
        PackageManager packageManager;
        ResolveInfo resolveInfoResolveActivity;
        if (context == null || (packageManager = context.getPackageManager()) == null || (resolveInfoResolveActivity = packageManager.resolveActivity(intent, 0)) == null) {
            return false;
        }
        try {
            Signature[] signatureArr = packageManager.getPackageInfo(resolveInfoResolveActivity.activityInfo.packageName, 64).signatures;
            if (signatureArr == null) {
                return false;
            }
            for (Signature signature : signatureArr) {
                if ("18da2bf10352443a00a5e046d9fca6bd".equals(o.a(signature.toByteArray()))) {
                    return true;
                }
            }
            return false;
        } catch (PackageManager.NameNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:37:0x0083 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:51:0x0035 A[SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static com.sina.weibo.sdk.a.C0128a a(android.content.Context r9) {
        /*
            java.lang.String r0 = "com.sina.weibo"
            java.lang.String r1 = "com.sina.weibog3"
            java.lang.String[] r0 = new java.lang.String[]{r0, r1}
            r1 = 0
            r2 = 0
        La:
            r3 = 0
            r4 = 2
            if (r2 >= r4) goto L87
            r4 = r0[r2]
            android.content.Intent r5 = new android.content.Intent
            java.lang.String r6 = "com.sina.weibo.action.sdkidentity"
            r5.<init>(r6)
            r5.setPackage(r4)
            java.lang.String r6 = "android.intent.category.DEFAULT"
            r5.addCategory(r6)
            if (r9 == 0) goto L84
            android.content.pm.PackageManager r6 = r9.getPackageManager()
            java.util.List r5 = r6.queryIntentServices(r5, r1)
            if (r5 == 0) goto L84
            boolean r6 = r5.isEmpty()
            if (r6 != 0) goto L84
            java.util.Iterator r5 = r5.iterator()
        L35:
            boolean r6 = r5.hasNext()
            if (r6 == 0) goto L84
            java.lang.Object r6 = r5.next()
            android.content.pm.ResolveInfo r6 = (android.content.pm.ResolveInfo) r6
            android.content.pm.ServiceInfo r7 = r6.serviceInfo
            if (r7 == 0) goto L35
            android.content.pm.ApplicationInfo r8 = r7.applicationInfo
            if (r8 == 0) goto L35
            java.lang.String r7 = r7.packageName
            boolean r7 = android.text.TextUtils.isEmpty(r7)
            if (r7 == 0) goto L52
            goto L35
        L52:
            android.content.pm.ServiceInfo r6 = r6.serviceInfo
            java.lang.String r6 = r6.packageName
            boolean r7 = android.text.TextUtils.equals(r4, r6)
            if (r7 == 0) goto L35
            boolean r7 = android.text.TextUtils.isEmpty(r6)
            if (r7 == 0) goto L64
        L62:
            r7 = r3
            goto L81
        L64:
            com.sina.weibo.sdk.a$a r7 = new com.sina.weibo.sdk.a$a     // Catch: java.lang.Exception -> L78
            r7.<init>()     // Catch: java.lang.Exception -> L78
            r7.f525a = r6     // Catch: java.lang.Exception -> L78
            android.content.pm.PackageManager r8 = r9.getPackageManager()     // Catch: java.lang.Exception -> L78
            android.content.pm.PackageInfo r6 = r8.getPackageInfo(r6, r1)     // Catch: java.lang.Exception -> L78
            int r6 = r6.versionCode     // Catch: java.lang.Exception -> L78
            r7.b = r6     // Catch: java.lang.Exception -> L78
            goto L81
        L78:
            r6 = move-exception
            java.lang.String r7 = com.sina.weibo.sdk.n.b
            java.lang.String r8 = "check app info fail"
            com.sina.weibo.sdk.n.a(r7, r8, r6)
            goto L62
        L81:
            if (r7 == 0) goto L35
            return r7
        L84:
            int r2 = r2 + 1
            goto La
        L87:
            return r3
        */
        throw new UnsupportedOperationException("Method not decompiled: com.sina.weibo.sdk.a.a(android.content.Context):com.sina.weibo.sdk.a$a");
    }
}
