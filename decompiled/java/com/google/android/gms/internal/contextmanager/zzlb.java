package com.google.android.gms.internal.contextmanager;

import java.io.IOException;
import java.nio.charset.Charset;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
class zzlb extends zzla {
    protected final byte[] zza;

    zzlb(byte[] bArr) {
        bArr.getClass();
        this.zza = bArr;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzld
    public final boolean equals(Object obj) {
        if (obj == this) {
            return true;
        }
        if (!(obj instanceof zzld) || zzd() != ((zzld) obj).zzd()) {
            return false;
        }
        if (zzd() == 0) {
            return true;
        }
        if (!(obj instanceof zzlb)) {
            return obj.equals(this);
        }
        zzlb zzlbVar = (zzlb) obj;
        int iZzl = zzl();
        int iZzl2 = zzlbVar.zzl();
        if (iZzl != 0 && iZzl2 != 0 && iZzl != iZzl2) {
            return false;
        }
        int iZzd = zzd();
        if (iZzd > zzlbVar.zzd()) {
            int iZzd2 = zzd();
            StringBuilder sb = new StringBuilder(40);
            sb.append("Length too large: ");
            sb.append(iZzd);
            sb.append(iZzd2);
            throw new IllegalArgumentException(sb.toString());
        }
        if (iZzd > zzlbVar.zzd()) {
            int iZzd3 = zzlbVar.zzd();
            StringBuilder sb2 = new StringBuilder(59);
            sb2.append("Ran off end of other: 0, ");
            sb2.append(iZzd);
            sb2.append(", ");
            sb2.append(iZzd3);
            throw new IllegalArgumentException(sb2.toString());
        }
        if (!(zzlbVar instanceof zzlb)) {
            return zzlbVar.zzg(0, iZzd).equals(zzg(0, iZzd));
        }
        byte[] bArr = this.zza;
        byte[] bArr2 = zzlbVar.zza;
        zzlbVar.zzc();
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

    @Override // com.google.android.gms.internal.contextmanager.zzld
    public byte zza(int i) {
        return this.zza[i];
    }

    @Override // com.google.android.gms.internal.contextmanager.zzld
    byte zzb(int i) {
        return this.zza[i];
    }

    protected int zzc() {
        return 0;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzld
    public int zzd() {
        return this.zza.length;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzld
    protected void zze(byte[] bArr, int i, int i2, int i3) {
        System.arraycopy(this.zza, 0, bArr, 0, i3);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzld
    protected final int zzf(int i, int i2, int i3) {
        return zzmn.zzd(i, this.zza, 0, i3);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzld
    public final zzld zzg(int i, int i2) {
        int iZzk = zzk(0, i2, zzd());
        return iZzk == 0 ? zzld.zzb : new zzky(this.zza, 0, iZzk);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzld
    protected final String zzh(Charset charset) {
        return new String(this.zza, 0, zzd(), charset);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzld
    final void zzi(zzkt zzktVar) throws IOException {
        ((zzli) zzktVar).zzc(this.zza, 0, zzd());
    }

    @Override // com.google.android.gms.internal.contextmanager.zzld
    public final boolean zzj() {
        return zzpc.zzf(this.zza, 0, zzd());
    }
}
