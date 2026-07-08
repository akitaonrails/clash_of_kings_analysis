package com.google.android.gms.internal.ads;

import android.text.TextUtils;
import com.amazonaws.services.s3.model.InstructionFileId;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzemg {
    final String zza;
    final String zzb;
    int zzc;
    long zzd;
    final Integer zze;

    zzemg(String str, String str2, int i, long j, Integer num) {
        this.zza = str;
        this.zzb = str2;
        this.zzc = i;
        this.zzd = j;
        this.zze = num;
    }

    public final String toString() {
        String str = this.zza + InstructionFileId.DOT + this.zzc + InstructionFileId.DOT + this.zzd;
        if (!TextUtils.isEmpty(this.zzb)) {
            str = str + InstructionFileId.DOT + this.zzb;
        }
        if (!((Boolean) com.google.android.gms.ads.internal.client.zzba.zzc().zza(zzbgc.zzbC)).booleanValue() || this.zze == null || TextUtils.isEmpty(this.zzb)) {
            return str;
        }
        return str + InstructionFileId.DOT + this.zze;
    }
}
