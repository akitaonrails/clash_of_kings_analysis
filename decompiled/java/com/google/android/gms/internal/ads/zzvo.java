package com.google.android.gms.internal.ads;

import android.net.Uri;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzvo implements zzzg, zzug {
    final /* synthetic */ zzvt zza;
    private final Uri zzc;
    private final zzhx zzd;
    private final zzvi zze;
    private final zzacx zzf;
    private final zzeo zzg;
    private volatile boolean zzi;
    private long zzk;
    private zzaea zzm;
    private boolean zzn;
    private final zzadr zzh = new zzadr();
    private boolean zzj = true;
    private final long zzb = zzui.zza();
    private zzhb zzl = zzi(0);

    public zzvo(zzvt zzvtVar, Uri uri, zzgw zzgwVar, zzvi zzviVar, zzacx zzacxVar, zzeo zzeoVar) {
        this.zza = zzvtVar;
        this.zzc = uri;
        this.zzd = new zzhx(zzgwVar);
        this.zze = zzviVar;
        this.zzf = zzacxVar;
        this.zzg = zzeoVar;
    }

    static /* bridge */ /* synthetic */ void zzf(zzvo zzvoVar, long j, long j2) {
        zzvoVar.zzh.zza = j;
        zzvoVar.zzk = j2;
        zzvoVar.zzj = true;
        zzvoVar.zzn = false;
    }

    private final zzhb zzi(long j) {
        zzgz zzgzVar = new zzgz();
        zzgzVar.zzd(this.zzc);
        zzgzVar.zzc(j);
        zzgzVar.zza(6);
        zzgzVar.zzb(zzvt.zzb);
        return zzgzVar.zze();
    }

    @Override // com.google.android.gms.internal.ads.zzzg
    public final void zzg() {
        this.zzi = true;
    }

    /* JADX WARN: Removed duplicated region for block: B:112:0x01a2 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:130:0x0227 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:131:? A[LOOP:0: B:3:0x0004->B:131:?, LOOP_END, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:134:0x01e5 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:32:0x009e A[Catch: all -> 0x0207, TryCatch #1 {all -> 0x0207, blocks: (B:6:0x000b, B:16:0x003c, B:17:0x0041, B:20:0x0057, B:21:0x005d, B:30:0x0093, B:32:0x009e, B:34:0x00aa, B:36:0x00b4, B:38:0x00c0, B:40:0x00ca, B:42:0x00d6, B:44:0x00e0, B:46:0x00f2, B:48:0x00fc, B:49:0x0102, B:58:0x0132, B:59:0x0139, B:61:0x0146, B:63:0x014e, B:65:0x016b, B:67:0x0186, B:68:0x018b, B:70:0x018f, B:52:0x010c, B:55:0x0120, B:25:0x0069, B:28:0x007f), top: B:114:0x000b }] */
    /* JADX WARN: Removed duplicated region for block: B:33:0x00a8  */
    /* JADX WARN: Removed duplicated region for block: B:36:0x00b4 A[Catch: all -> 0x0207, TryCatch #1 {all -> 0x0207, blocks: (B:6:0x000b, B:16:0x003c, B:17:0x0041, B:20:0x0057, B:21:0x005d, B:30:0x0093, B:32:0x009e, B:34:0x00aa, B:36:0x00b4, B:38:0x00c0, B:40:0x00ca, B:42:0x00d6, B:44:0x00e0, B:46:0x00f2, B:48:0x00fc, B:49:0x0102, B:58:0x0132, B:59:0x0139, B:61:0x0146, B:63:0x014e, B:65:0x016b, B:67:0x0186, B:68:0x018b, B:70:0x018f, B:52:0x010c, B:55:0x0120, B:25:0x0069, B:28:0x007f), top: B:114:0x000b }] */
    /* JADX WARN: Removed duplicated region for block: B:37:0x00be  */
    /* JADX WARN: Removed duplicated region for block: B:40:0x00ca A[Catch: all -> 0x0207, TryCatch #1 {all -> 0x0207, blocks: (B:6:0x000b, B:16:0x003c, B:17:0x0041, B:20:0x0057, B:21:0x005d, B:30:0x0093, B:32:0x009e, B:34:0x00aa, B:36:0x00b4, B:38:0x00c0, B:40:0x00ca, B:42:0x00d6, B:44:0x00e0, B:46:0x00f2, B:48:0x00fc, B:49:0x0102, B:58:0x0132, B:59:0x0139, B:61:0x0146, B:63:0x014e, B:65:0x016b, B:67:0x0186, B:68:0x018b, B:70:0x018f, B:52:0x010c, B:55:0x0120, B:25:0x0069, B:28:0x007f), top: B:114:0x000b }] */
    /* JADX WARN: Removed duplicated region for block: B:41:0x00d4  */
    /* JADX WARN: Removed duplicated region for block: B:44:0x00e0 A[Catch: all -> 0x0207, TryCatch #1 {all -> 0x0207, blocks: (B:6:0x000b, B:16:0x003c, B:17:0x0041, B:20:0x0057, B:21:0x005d, B:30:0x0093, B:32:0x009e, B:34:0x00aa, B:36:0x00b4, B:38:0x00c0, B:40:0x00ca, B:42:0x00d6, B:44:0x00e0, B:46:0x00f2, B:48:0x00fc, B:49:0x0102, B:58:0x0132, B:59:0x0139, B:61:0x0146, B:63:0x014e, B:65:0x016b, B:67:0x0186, B:68:0x018b, B:70:0x018f, B:52:0x010c, B:55:0x0120, B:25:0x0069, B:28:0x007f), top: B:114:0x000b }] */
    /* JADX WARN: Removed duplicated region for block: B:45:0x00f0  */
    /* JADX WARN: Removed duplicated region for block: B:48:0x00fc A[Catch: all -> 0x0207, TRY_LEAVE, TryCatch #1 {all -> 0x0207, blocks: (B:6:0x000b, B:16:0x003c, B:17:0x0041, B:20:0x0057, B:21:0x005d, B:30:0x0093, B:32:0x009e, B:34:0x00aa, B:36:0x00b4, B:38:0x00c0, B:40:0x00ca, B:42:0x00d6, B:44:0x00e0, B:46:0x00f2, B:48:0x00fc, B:49:0x0102, B:58:0x0132, B:59:0x0139, B:61:0x0146, B:63:0x014e, B:65:0x016b, B:67:0x0186, B:68:0x018b, B:70:0x018f, B:52:0x010c, B:55:0x0120, B:25:0x0069, B:28:0x007f), top: B:114:0x000b }] */
    /* JADX WARN: Removed duplicated region for block: B:56:0x012e  */
    /* JADX WARN: Removed duplicated region for block: B:58:0x0132 A[Catch: all -> 0x0207, TryCatch #1 {all -> 0x0207, blocks: (B:6:0x000b, B:16:0x003c, B:17:0x0041, B:20:0x0057, B:21:0x005d, B:30:0x0093, B:32:0x009e, B:34:0x00aa, B:36:0x00b4, B:38:0x00c0, B:40:0x00ca, B:42:0x00d6, B:44:0x00e0, B:46:0x00f2, B:48:0x00fc, B:49:0x0102, B:58:0x0132, B:59:0x0139, B:61:0x0146, B:63:0x014e, B:65:0x016b, B:67:0x0186, B:68:0x018b, B:70:0x018f, B:52:0x010c, B:55:0x0120, B:25:0x0069, B:28:0x007f), top: B:114:0x000b }] */
    /* JADX WARN: Removed duplicated region for block: B:61:0x0146 A[Catch: all -> 0x0207, TryCatch #1 {all -> 0x0207, blocks: (B:6:0x000b, B:16:0x003c, B:17:0x0041, B:20:0x0057, B:21:0x005d, B:30:0x0093, B:32:0x009e, B:34:0x00aa, B:36:0x00b4, B:38:0x00c0, B:40:0x00ca, B:42:0x00d6, B:44:0x00e0, B:46:0x00f2, B:48:0x00fc, B:49:0x0102, B:58:0x0132, B:59:0x0139, B:61:0x0146, B:63:0x014e, B:65:0x016b, B:67:0x0186, B:68:0x018b, B:70:0x018f, B:52:0x010c, B:55:0x0120, B:25:0x0069, B:28:0x007f), top: B:114:0x000b }] */
    /* JADX WARN: Removed duplicated region for block: B:64:0x016a  */
    /* JADX WARN: Removed duplicated region for block: B:67:0x0186 A[Catch: all -> 0x0207, TryCatch #1 {all -> 0x0207, blocks: (B:6:0x000b, B:16:0x003c, B:17:0x0041, B:20:0x0057, B:21:0x005d, B:30:0x0093, B:32:0x009e, B:34:0x00aa, B:36:0x00b4, B:38:0x00c0, B:40:0x00ca, B:42:0x00d6, B:44:0x00e0, B:46:0x00f2, B:48:0x00fc, B:49:0x0102, B:58:0x0132, B:59:0x0139, B:61:0x0146, B:63:0x014e, B:65:0x016b, B:67:0x0186, B:68:0x018b, B:70:0x018f, B:52:0x010c, B:55:0x0120, B:25:0x0069, B:28:0x007f), top: B:114:0x000b }] */
    /* JADX WARN: Removed duplicated region for block: B:70:0x018f A[Catch: all -> 0x0207, TRY_LEAVE, TryCatch #1 {all -> 0x0207, blocks: (B:6:0x000b, B:16:0x003c, B:17:0x0041, B:20:0x0057, B:21:0x005d, B:30:0x0093, B:32:0x009e, B:34:0x00aa, B:36:0x00b4, B:38:0x00c0, B:40:0x00ca, B:42:0x00d6, B:44:0x00e0, B:46:0x00f2, B:48:0x00fc, B:49:0x0102, B:58:0x0132, B:59:0x0139, B:61:0x0146, B:63:0x014e, B:65:0x016b, B:67:0x0186, B:68:0x018b, B:70:0x018f, B:52:0x010c, B:55:0x0120, B:25:0x0069, B:28:0x007f), top: B:114:0x000b }] */
    /* JADX WARN: Removed duplicated region for block: B:76:0x019d  */
    /* JADX WARN: Removed duplicated region for block: B:92:0x01e8  */
    /* JADX WARN: Removed duplicated region for block: B:93:0x01ea  */
    @Override // com.google.android.gms.internal.ads.zzzg
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final void zzh() throws java.lang.Throwable {
        /*
            Method dump skipped, instruction units count: 552
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzvo.zzh():void");
    }

    @Override // com.google.android.gms.internal.ads.zzug
    public final void zza(zzfp zzfpVar) {
        long jMax = !this.zzn ? this.zzk : Math.max(zzvt.zzr(this.zza, true), this.zzk);
        int iZzb = zzfpVar.zzb();
        zzaea zzaeaVar = this.zzm;
        zzaeaVar.getClass();
        zzady.zzb(zzaeaVar, zzfpVar, iZzb);
        zzaeaVar.zzt(jMax, 1, iZzb, 0, null);
        this.zzn = true;
    }
}
