package com.vk.api.sdk.utils;

import kotlin.Metadata;

/* JADX INFO: compiled from: VKLoader.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u0012\n\u0000\n\u0002\u0010\u000e\n\u0000\bÀ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J\u0010\u0010\u0003\u001a\u0004\u0018\u00010\u00042\u0006\u0010\u0005\u001a\u00020\u0006¨\u0006\u0007"}, d2 = {"Lcom/vk/api/sdk/utils/VKLoader;", "", "()V", "load", "", "url", "", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class VKLoader {
    public static final VKLoader INSTANCE = new VKLoader();

    private VKLoader() {
    }

    /* JADX WARN: Removed duplicated region for block: B:14:0x0038 A[PHI: r0 r4
      0x0038: PHI (r0v6 byte[]) = (r0v1 byte[]), (r0v10 byte[]) binds: [B:21:0x0048, B:13:0x0036] A[DONT_GENERATE, DONT_INLINE]
      0x0038: PHI (r4v6 okhttp3.ResponseBody) = (r4v5 okhttp3.ResponseBody), (r4v11 okhttp3.ResponseBody) binds: [B:21:0x0048, B:13:0x0036] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final byte[] load(java.lang.String r4) throws java.lang.Throwable {
        /*
            r3 = this;
            java.lang.String r0 = "url"
            kotlin.jvm.internal.Intrinsics.checkNotNullParameter(r4, r0)
            r0 = 0
            okhttp3.Request$Builder r1 = new okhttp3.Request$Builder     // Catch: java.lang.Throwable -> L3c java.lang.Exception -> L46
            r1.<init>()     // Catch: java.lang.Throwable -> L3c java.lang.Exception -> L46
            okhttp3.Request$Builder r4 = r1.url(r4)     // Catch: java.lang.Throwable -> L3c java.lang.Exception -> L46
            okhttp3.Request r4 = r4.build()     // Catch: java.lang.Throwable -> L3c java.lang.Exception -> L46
            com.vk.api.sdk.VKOkHttpProvider$DefaultProvider r1 = new com.vk.api.sdk.VKOkHttpProvider$DefaultProvider     // Catch: java.lang.Throwable -> L3c java.lang.Exception -> L46
            r1.<init>()     // Catch: java.lang.Throwable -> L3c java.lang.Exception -> L46
            okhttp3.OkHttpClient r1 = r1.getClient()     // Catch: java.lang.Throwable -> L3c java.lang.Exception -> L46
            okhttp3.Call r4 = r1.newCall(r4)     // Catch: java.lang.Throwable -> L3c java.lang.Exception -> L46
            okhttp3.Response r4 = r4.execute()     // Catch: java.lang.Throwable -> L3c java.lang.Exception -> L46
            if (r4 != 0) goto L27
            return r0
        L27:
            okhttp3.ResponseBody r4 = r4.body()     // Catch: java.lang.Throwable -> L3c java.lang.Exception -> L46
            if (r4 == 0) goto L36
            byte[] r0 = r4.bytes()     // Catch: java.lang.Throwable -> L32 java.lang.Exception -> L34
            goto L36
        L32:
            r0 = move-exception
            goto L40
        L34:
            goto L48
        L36:
            if (r4 == 0) goto L4b
        L38:
            r4.close()
            goto L4b
        L3c:
            r4 = move-exception
            r2 = r0
            r0 = r4
            r4 = r2
        L40:
            if (r4 == 0) goto L45
            r4.close()
        L45:
            throw r0
        L46:
            r4 = r0
        L48:
            if (r4 == 0) goto L4b
            goto L38
        L4b:
            return r0
        */
        throw new UnsupportedOperationException("Method not decompiled: com.vk.api.sdk.utils.VKLoader.load(java.lang.String):byte[]");
    }
}
