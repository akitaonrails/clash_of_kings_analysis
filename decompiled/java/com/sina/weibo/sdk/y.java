package com.sina.weibo.sdk;

import android.net.Uri;
import android.text.TextUtils;
import com.sina.weibo.sdk.api.WeiboMultiMessage;

/* JADX INFO: loaded from: classes5.dex */
public final class y extends e {
    public WeiboMultiMessage b;
    public String c;
    public String d;
    public String e;

    public y(int i) {
    }

    @Override // com.sina.weibo.sdk.e
    public final String a() {
        Uri.Builder builderBuildUpon = Uri.parse("https://service.weibo.com/share/mobilesdk.php").buildUpon();
        builderBuildUpon.appendQueryParameter("title", this.e);
        builderBuildUpon.appendQueryParameter("version", "0041005000");
        String appKey = this.f531a.f556a.getAppKey();
        if (!TextUtils.isEmpty(appKey)) {
            builderBuildUpon.appendQueryParameter("source", appKey);
        }
        if (!TextUtils.isEmpty(this.c)) {
            builderBuildUpon.appendQueryParameter("access_token", this.c);
        }
        if (!TextUtils.isEmpty(this.d)) {
            builderBuildUpon.appendQueryParameter("packagename", this.d);
        }
        if (!TextUtils.isEmpty(null)) {
            builderBuildUpon.appendQueryParameter("picinfo", null);
        }
        builderBuildUpon.appendQueryParameter("luicode", "10000360");
        builderBuildUpon.appendQueryParameter("lfid", "OP_" + appKey);
        return builderBuildUpon.build().toString();
    }

    /* JADX WARN: Removed duplicated region for block: B:42:0x0091  */
    @Override // com.sina.weibo.sdk.e
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final void a(android.os.Bundle r8) throws java.lang.Throwable {
        /*
            r7 = this;
            com.sina.weibo.sdk.api.WeiboMultiMessage r0 = new com.sina.weibo.sdk.api.WeiboMultiMessage
            r0.<init>()
            r7.b = r0
            r0.readFromBundle(r8)
            java.lang.String r0 = "token"
            java.lang.String r0 = r8.getString(r0)
            r7.c = r0
            java.lang.String r0 = "packageName"
            java.lang.String r8 = r8.getString(r0)
            r7.d = r8
            java.lang.StringBuilder r8 = new java.lang.StringBuilder
            r8.<init>()
            com.sina.weibo.sdk.api.WeiboMultiMessage r0 = r7.b
            com.sina.weibo.sdk.api.TextObject r0 = r0.textObject
            if (r0 == 0) goto L2a
            java.lang.String r0 = r0.text
            r8.append(r0)
        L2a:
            com.sina.weibo.sdk.api.WeiboMultiMessage r0 = r7.b
            com.sina.weibo.sdk.api.ImageObject r0 = r0.imageObject
            if (r0 == 0) goto L9b
            java.lang.String r1 = r0.imagePath
            boolean r2 = android.text.TextUtils.isEmpty(r1)
            if (r2 != 0) goto L91
            java.io.File r2 = new java.io.File
            r2.<init>(r1)
            boolean r1 = r2.exists()
            if (r1 == 0) goto L91
            boolean r1 = r2.canRead()
            if (r1 == 0) goto L91
            long r3 = r2.length()
            r5 = 0
            int r1 = (r3 > r5 ? 1 : (r3 == r5 ? 0 : -1))
            if (r1 <= 0) goto L91
            long r3 = r2.length()
            int r1 = (int) r3
            byte[] r1 = new byte[r1]
            r3 = 0
            java.io.FileInputStream r4 = new java.io.FileInputStream     // Catch: java.lang.Throwable -> L74 java.lang.Exception -> L76
            r4.<init>(r2)     // Catch: java.lang.Throwable -> L74 java.lang.Exception -> L76
            r4.read(r1)     // Catch: java.lang.Throwable -> L6f java.lang.Exception -> L71
            com.sina.weibo.sdk.d0.a(r1)     // Catch: java.lang.Throwable -> L6f java.lang.Exception -> L71
            r4.close()     // Catch: java.io.IOException -> L6a
            goto L9b
        L6a:
            r0 = move-exception
            r0.printStackTrace()
            goto L9b
        L6f:
            r8 = move-exception
            goto L86
        L71:
            r1 = move-exception
            r3 = r4
            goto L77
        L74:
            r8 = move-exception
            goto L85
        L76:
            r1 = move-exception
        L77:
            r1.printStackTrace()     // Catch: java.lang.Throwable -> L74
            if (r3 == 0) goto L91
            r3.close()     // Catch: java.io.IOException -> L80
            goto L91
        L80:
            r1 = move-exception
            r1.printStackTrace()
            goto L91
        L85:
            r4 = r3
        L86:
            if (r4 == 0) goto L90
            r4.close()     // Catch: java.io.IOException -> L8c
            goto L90
        L8c:
            r0 = move-exception
            r0.printStackTrace()
        L90:
            throw r8
        L91:
            byte[] r0 = r0.imageData
            if (r0 == 0) goto L9b
            int r1 = r0.length
            if (r1 <= 0) goto L9b
            com.sina.weibo.sdk.d0.a(r0)
        L9b:
            java.lang.String r8 = r8.toString()
            r7.e = r8
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: com.sina.weibo.sdk.y.a(android.os.Bundle):void");
    }
}
