package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzamg {
    public CharSequence zzc;
    public long zza = 0;
    public long zzb = 0;
    public int zzd = 2;
    public float zze = -3.4028235E38f;
    public int zzf = 1;
    public int zzg = 0;
    public float zzh = -3.4028235E38f;
    public int zzi = Integer.MIN_VALUE;
    public float zzj = 1.0f;
    public int zzk = Integer.MIN_VALUE;

    /* JADX WARN: Removed duplicated region for block: B:20:0x0034  */
    /* JADX WARN: Removed duplicated region for block: B:21:0x0036  */
    /* JADX WARN: Removed duplicated region for block: B:29:0x005d  */
    /* JADX WARN: Removed duplicated region for block: B:31:0x0063  */
    /* JADX WARN: Removed duplicated region for block: B:42:0x007f  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final com.google.android.gms.internal.ads.zzea zza() {
        /*
            r13 = this;
            float r0 = r13.zzh
            r1 = 1056964608(0x3f000000, float:0.5)
            r2 = 0
            r3 = 5
            r4 = 4
            r5 = 1065353216(0x3f800000, float:1.0)
            r6 = -8388609(0xffffffffff7fffff, float:-3.4028235E38)
            int r7 = (r0 > r6 ? 1 : (r0 == r6 ? 0 : -1))
            if (r7 == 0) goto L11
            goto L1e
        L11:
            int r0 = r13.zzd
            if (r0 == r4) goto L1d
            if (r0 == r3) goto L1a
            r0 = 1056964608(0x3f000000, float:0.5)
            goto L1e
        L1a:
            r0 = 1065353216(0x3f800000, float:1.0)
            goto L1e
        L1d:
            r0 = 0
        L1e:
            int r7 = r13.zzi
            r8 = -2147483648(0xffffffff80000000, float:-0.0)
            r9 = 3
            r10 = 2
            r11 = 1
            if (r7 == r8) goto L28
            goto L37
        L28:
            int r7 = r13.zzd
            if (r7 == r11) goto L36
            if (r7 == r9) goto L34
            if (r7 == r4) goto L36
            if (r7 == r3) goto L34
            r7 = 1
            goto L37
        L34:
            r7 = 2
            goto L37
        L36:
            r7 = 0
        L37:
            com.google.android.gms.internal.ads.zzea r8 = new com.google.android.gms.internal.ads.zzea
            r8.<init>()
            int r12 = r13.zzd
            if (r12 == r11) goto L63
            if (r12 == r10) goto L60
            if (r12 == r9) goto L5d
            if (r12 == r4) goto L63
            if (r12 == r3) goto L5d
            java.lang.StringBuilder r3 = new java.lang.StringBuilder
            java.lang.String r4 = "Unknown textAlignment: "
            r3.<init>(r4)
            r3.append(r12)
            java.lang.String r3 = r3.toString()
            java.lang.String r4 = "WebvttCueParser"
            com.google.android.gms.internal.ads.zzff.zzf(r4, r3)
            r3 = 0
            goto L65
        L5d:
            android.text.Layout$Alignment r3 = android.text.Layout.Alignment.ALIGN_OPPOSITE
            goto L65
        L60:
            android.text.Layout$Alignment r3 = android.text.Layout.Alignment.ALIGN_CENTER
            goto L65
        L63:
            android.text.Layout$Alignment r3 = android.text.Layout.Alignment.ALIGN_NORMAL
        L65:
            r8.zzm(r3)
            float r3 = r13.zze
            int r4 = r13.zzf
            int r9 = (r3 > r6 ? 1 : (r3 == r6 ? 0 : -1))
            if (r9 == 0) goto L7b
            if (r4 != 0) goto L7b
            int r2 = (r3 > r2 ? 1 : (r3 == r2 ? 0 : -1))
            if (r2 < 0) goto L7f
            int r2 = (r3 > r5 ? 1 : (r3 == r5 ? 0 : -1))
            if (r2 <= 0) goto L7b
            goto L7f
        L7b:
            if (r9 != 0) goto L82
            if (r4 != 0) goto L83
        L7f:
            r6 = 1065353216(0x3f800000, float:1.0)
            goto L83
        L82:
            r6 = r3
        L83:
            r8.zze(r6, r4)
            int r2 = r13.zzg
            r8.zzf(r2)
            r8.zzh(r0)
            r8.zzi(r7)
            float r2 = r13.zzj
            if (r7 == 0) goto Lae
            if (r7 == r11) goto La4
            if (r7 != r10) goto L9a
            goto Lb0
        L9a:
            java.lang.IllegalStateException r0 = new java.lang.IllegalStateException
            java.lang.String r1 = java.lang.String.valueOf(r7)
            r0.<init>(r1)
            throw r0
        La4:
            int r1 = (r0 > r1 ? 1 : (r0 == r1 ? 0 : -1))
            if (r1 > 0) goto Laa
            float r0 = r0 + r0
            goto Lb0
        Laa:
            float r5 = r5 - r0
            float r0 = r5 + r5
            goto Lb0
        Lae:
            float r0 = r5 - r0
        Lb0:
            float r0 = java.lang.Math.min(r2, r0)
            r8.zzk(r0)
            int r0 = r13.zzk
            r8.zzo(r0)
            java.lang.CharSequence r0 = r13.zzc
            if (r0 == 0) goto Lc3
            r8.zzl(r0)
        Lc3:
            return r8
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzamg.zza():com.google.android.gms.internal.ads.zzea");
    }
}
