package com.google.android.gms.internal.ads;

import android.os.HandlerThread;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzse implements zzsq {
    private final zzfxu zzb;
    private final zzfxu zzc;
    private boolean zzd;

    public zzse(int i) {
        zzsc zzscVar = new zzsc(i);
        zzsd zzsdVar = new zzsd(i);
        this.zzb = zzscVar;
        this.zzc = zzsdVar;
        this.zzd = true;
    }

    static /* synthetic */ HandlerThread zza(int i) {
        return new HandlerThread(zzsg.zzr(i, "ExoPlayer:MediaCodecAsyncAdapter:"));
    }

    static /* synthetic */ HandlerThread zzb(int i) {
        return new HandlerThread(zzsg.zzr(i, "ExoPlayer:MediaCodecQueueingThread:"));
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:12:0x0038 A[Catch: Exception -> 0x0065, TryCatch #1 {Exception -> 0x0065, blocks: (B:4:0x001c, B:6:0x0020, B:9:0x0029, B:11:0x0031, B:13:0x0048, B:12:0x0038), top: B:29:0x001c }] */
    /* JADX WARN: Type inference failed for: r2v0, types: [com.google.android.gms.internal.ads.zzsf] */
    /* JADX WARN: Type inference failed for: r2v1, types: [com.google.android.gms.internal.ads.zzsg] */
    /* JADX WARN: Type inference failed for: r2v2 */
    /* JADX WARN: Type inference failed for: r2v3 */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final com.google.android.gms.internal.ads.zzsg zzc(com.google.android.gms.internal.ads.zzsp r7) throws java.lang.Exception {
        /*
            r6 = this;
            java.lang.String r0 = "createCodec:"
            com.google.android.gms.internal.ads.zzsv r1 = r7.zza
            java.lang.String r1 = r1.zza
            r2 = 0
            java.lang.StringBuilder r3 = new java.lang.StringBuilder     // Catch: java.lang.Exception -> L67
            r3.<init>(r0)     // Catch: java.lang.Exception -> L67
            r3.append(r1)     // Catch: java.lang.Exception -> L67
            java.lang.String r0 = r3.toString()     // Catch: java.lang.Exception -> L67
            int r3 = com.google.android.gms.internal.ads.zzfy.zza     // Catch: java.lang.Exception -> L67
            android.os.Trace.beginSection(r0)     // Catch: java.lang.Exception -> L67
            android.media.MediaCodec r0 = android.media.MediaCodec.createByCodecName(r1)     // Catch: java.lang.Exception -> L67
            boolean r1 = r6.zzd     // Catch: java.lang.Exception -> L65
            if (r1 == 0) goto L38
            com.google.android.gms.internal.ads.zzam r1 = r7.zzc     // Catch: java.lang.Exception -> L65
            int r3 = com.google.android.gms.internal.ads.zzfy.zza     // Catch: java.lang.Exception -> L65
            r4 = 34
            if (r3 >= r4) goto L29
            goto L38
        L29:
            java.lang.String r1 = r1.zzm     // Catch: java.lang.Exception -> L65
            boolean r1 = com.google.android.gms.internal.ads.zzcb.zzh(r1)     // Catch: java.lang.Exception -> L65
            if (r1 == 0) goto L38
            com.google.android.gms.internal.ads.zztq r1 = new com.google.android.gms.internal.ads.zztq     // Catch: java.lang.Exception -> L65
            r1.<init>(r0)     // Catch: java.lang.Exception -> L65
            r3 = 4
            goto L48
        L38:
            com.google.android.gms.internal.ads.zzsk r1 = new com.google.android.gms.internal.ads.zzsk     // Catch: java.lang.Exception -> L65
            com.google.android.gms.internal.ads.zzfxu r3 = r6.zzc     // Catch: java.lang.Exception -> L65
            com.google.android.gms.internal.ads.zzsd r3 = (com.google.android.gms.internal.ads.zzsd) r3     // Catch: java.lang.Exception -> L65
            int r3 = r3.zza     // Catch: java.lang.Exception -> L65
            android.os.HandlerThread r3 = zzb(r3)     // Catch: java.lang.Exception -> L65
            r1.<init>(r0, r3)     // Catch: java.lang.Exception -> L65
            r3 = 0
        L48:
            com.google.android.gms.internal.ads.zzsg r4 = new com.google.android.gms.internal.ads.zzsg     // Catch: java.lang.Exception -> L65
            com.google.android.gms.internal.ads.zzfxu r5 = r6.zzb     // Catch: java.lang.Exception -> L65
            com.google.android.gms.internal.ads.zzsc r5 = (com.google.android.gms.internal.ads.zzsc) r5     // Catch: java.lang.Exception -> L65
            int r5 = r5.zza     // Catch: java.lang.Exception -> L65
            android.os.HandlerThread r5 = zza(r5)     // Catch: java.lang.Exception -> L65
            r4.<init>(r0, r5, r1, r2)     // Catch: java.lang.Exception -> L65
            android.os.Trace.endSection()     // Catch: java.lang.Exception -> L62
            android.media.MediaFormat r1 = r7.zzb     // Catch: java.lang.Exception -> L62
            android.view.Surface r7 = r7.zzd     // Catch: java.lang.Exception -> L62
            com.google.android.gms.internal.ads.zzsg.zzh(r4, r1, r7, r2, r3)     // Catch: java.lang.Exception -> L62
            return r4
        L62:
            r7 = move-exception
            r2 = r4
            goto L69
        L65:
            r7 = move-exception
            goto L69
        L67:
            r7 = move-exception
            r0 = r2
        L69:
            if (r2 != 0) goto L71
            if (r0 == 0) goto L74
            r0.release()
            goto L74
        L71:
            r2.zzl()
        L74:
            throw r7
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzse.zzc(com.google.android.gms.internal.ads.zzsp):com.google.android.gms.internal.ads.zzsg");
    }

    public final void zzd(boolean z) {
        this.zzd = true;
    }
}
