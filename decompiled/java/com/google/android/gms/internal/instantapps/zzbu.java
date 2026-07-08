package com.google.android.gms.internal.instantapps;

import java.io.IOException;
import java.nio.charset.Charset;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
class zzbu extends zzbt {
    protected final byte[] zza;

    zzbu(byte[] bArr) {
        bArr.getClass();
        this.zza = bArr;
    }

    @Override // com.google.android.gms.internal.instantapps.zzbw
    public final boolean equals(Object obj) {
        if (obj == this) {
            return true;
        }
        if (!(obj instanceof zzbw) || zzd() != ((zzbw) obj).zzd()) {
            return false;
        }
        if (zzd() == 0) {
            return true;
        }
        if (!(obj instanceof zzbu)) {
            return obj.equals(this);
        }
        zzbu zzbuVar = (zzbu) obj;
        int iZzk = zzk();
        int iZzk2 = zzbuVar.zzk();
        if (iZzk != 0 && iZzk2 != 0 && iZzk != iZzk2) {
            return false;
        }
        int iZzd = zzd();
        if (iZzd > zzbuVar.zzd()) {
            int iZzd2 = zzd();
            StringBuilder sb = new StringBuilder(40);
            sb.append("Length too large: ");
            sb.append(iZzd);
            sb.append(iZzd2);
            throw new IllegalArgumentException(sb.toString());
        }
        if (iZzd > zzbuVar.zzd()) {
            int iZzd3 = zzbuVar.zzd();
            StringBuilder sb2 = new StringBuilder(59);
            sb2.append("Ran off end of other: 0, ");
            sb2.append(iZzd);
            sb2.append(", ");
            sb2.append(iZzd3);
            throw new IllegalArgumentException(sb2.toString());
        }
        if (!(zzbuVar instanceof zzbu)) {
            return zzbuVar.zzf(0, iZzd).equals(zzf(0, iZzd));
        }
        byte[] bArr = this.zza;
        byte[] bArr2 = zzbuVar.zza;
        zzbuVar.zzc();
        int i = 0;
        int i2 = 0;
        while (i < iZzd) {
            if (bArr[i] != bArr2[i2]) {
                return false;
            }
            i++;
            i2++;
        }
        return true;
    }

    @Override // com.google.android.gms.internal.instantapps.zzbw
    public byte zza(int i) {
        return this.zza[i];
    }

    @Override // com.google.android.gms.internal.instantapps.zzbw
    byte zzb(int i) {
        return this.zza[i];
    }

    protected int zzc() {
        return 0;
    }

    @Override // com.google.android.gms.internal.instantapps.zzbw
    public int zzd() {
        return this.zza.length;
    }

    @Override // com.google.android.gms.internal.instantapps.zzbw
    protected final int zze(int i, int i2, int i3) {
        return zzda.zzd(i, this.zza, 0, i3);
    }

    @Override // com.google.android.gms.internal.instantapps.zzbw
    public final zzbw zzf(int i, int i2) {
        int iZzj = zzj(0, i2, zzd());
        return iZzj == 0 ? zzbw.zzb : new zzbr(this.zza, 0, iZzj);
    }

    @Override // com.google.android.gms.internal.instantapps.zzbw
    protected final String zzg(Charset charset) {
        return new String(this.zza, 0, zzd(), charset);
    }

    @Override // com.google.android.gms.internal.instantapps.zzbw
    final void zzh(zzbm zzbmVar) throws IOException {
        ((zzcb) zzbmVar).zzc(this.zza, 0, zzd());
    }

    @Override // com.google.android.gms.internal.instantapps.zzbw
    public final boolean zzi() {
        return zzfl.zzf(this.zza, 0, zzd());
    }
}
