package com.google.android.gms.internal.measurement;

/* JADX INFO: compiled from: com.google.android.gms:play-services-measurement-base@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public class zzji {
    public static final /* synthetic */ int zza = 0;
    private static volatile int zzb = 100;

    /* synthetic */ zzji(zzjh zzjhVar) {
    }

    public static int zzb(int i) {
        return (-(i & 1)) ^ (i >>> 1);
    }

    public static long zzc(long j) {
        return (-(j & 1)) ^ (j >>> 1);
    }
}
