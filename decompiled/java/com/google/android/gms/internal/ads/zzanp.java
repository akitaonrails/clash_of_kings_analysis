package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzanp implements zzaol {
    private final zzamy zza;
    private final zzfo zzb = new zzfo(new byte[10], 10);
    private int zzc = 0;
    private int zzd;
    private zzfw zze;
    private boolean zzf;
    private boolean zzg;
    private boolean zzh;
    private int zzi;
    private int zzj;
    private boolean zzk;

    public zzanp(zzamy zzamyVar) {
        this.zza = zzamyVar;
    }

    private final void zzd(int i) {
        this.zzc = i;
        this.zzd = 0;
    }

    private final boolean zze(zzfp zzfpVar, byte[] bArr, int i) {
        int iMin = Math.min(zzfpVar.zzb(), i - this.zzd);
        if (iMin <= 0) {
            return true;
        }
        if (bArr == null) {
            zzfpVar.zzL(iMin);
        } else {
            zzfpVar.zzG(bArr, this.zzd, iMin);
        }
        int i2 = this.zzd + iMin;
        this.zzd = i2;
        return i2 == i;
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r6v0 */
    /* JADX WARN: Type inference failed for: r6v1, types: [boolean, int] */
    /* JADX WARN: Type inference failed for: r6v3 */
    /* JADX WARN: Type inference fix 'apply assigned field type' failed
    java.lang.UnsupportedOperationException: ArgType.getObject(), call class: class jadx.core.dex.instructions.args.ArgType$UnknownArg
    	at jadx.core.dex.instructions.args.ArgType.getObject(ArgType.java:593)
    	at jadx.core.dex.attributes.nodes.ClassTypeVarsAttr.getTypeVarsMapFor(ClassTypeVarsAttr.java:35)
    	at jadx.core.dex.nodes.utils.TypeUtils.replaceClassGenerics(TypeUtils.java:177)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.insertExplicitUseCast(FixTypesVisitor.java:397)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.tryFieldTypeWithNewCasts(FixTypesVisitor.java:359)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.applyFieldType(FixTypesVisitor.java:309)
    	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.visit(FixTypesVisitor.java:94)
     */
    @Override // com.google.android.gms.internal.ads.zzaol
    public final void zza(zzfp zzfpVar, int i) throws zzcc {
        int i2;
        long jZzb;
        int i3;
        zzek.zzb(this.zze);
        int i4 = -1;
        int i5 = 2;
        ?? r6 = 0;
        int i6 = 1;
        if ((i & 1) != 0) {
            int i7 = this.zzc;
            if (i7 != 0 && i7 != 1) {
                if (i7 != 2) {
                    int i8 = this.zzj;
                    if (i8 != -1) {
                        zzff.zzf("PesReader", "Unexpected start indicator: expected " + i8 + " more bytes");
                    }
                    this.zza.zzc(zzfpVar.zze() == 0);
                } else {
                    zzff.zzf("PesReader", "Unexpected start indicator reading extended header");
                }
            }
            zzd(1);
        }
        int i9 = i;
        while (zzfpVar.zzb() > 0) {
            int i10 = this.zzc;
            if (i10 == 0) {
                zzfpVar.zzL(zzfpVar.zzb());
            } else if (i10 != i6) {
                if (i10 != i5) {
                    int iZzb = zzfpVar.zzb();
                    int i11 = this.zzj;
                    int i12 = i11 == i4 ? 0 : iZzb - i11;
                    if (i12 > 0) {
                        iZzb -= i12;
                        zzfpVar.zzJ(zzfpVar.zzd() + iZzb);
                    }
                    this.zza.zza(zzfpVar);
                    int i13 = this.zzj;
                    if (i13 != i4) {
                        int i14 = i13 - iZzb;
                        this.zzj = i14;
                        if (i14 == 0) {
                            this.zza.zzc(r6);
                            zzd(i6);
                        }
                    }
                } else {
                    if (zze(zzfpVar, this.zzb.zza, Math.min(10, this.zzi)) && zze(zzfpVar, null, this.zzi)) {
                        this.zzb.zzk(r6);
                        if (this.zzf) {
                            this.zzb.zzm(4);
                            long jZzd = this.zzb.zzd(3);
                            this.zzb.zzm(i6);
                            int iZzd = this.zzb.zzd(15) << 15;
                            this.zzb.zzm(i6);
                            long jZzd2 = this.zzb.zzd(15);
                            this.zzb.zzm(i6);
                            if (this.zzh || !this.zzg) {
                                i3 = iZzd;
                            } else {
                                this.zzb.zzm(4);
                                long jZzd3 = ((long) this.zzb.zzd(3)) << 30;
                                this.zzb.zzm(i6);
                                int iZzd2 = this.zzb.zzd(15) << 15;
                                this.zzb.zzm(i6);
                                long jZzd4 = this.zzb.zzd(15);
                                this.zzb.zzm(i6);
                                i3 = iZzd;
                                this.zze.zzb(jZzd3 | ((long) iZzd2) | jZzd4);
                                this.zzh = true;
                            }
                            jZzb = this.zze.zzb((jZzd << 30) | ((long) i3) | jZzd2);
                        } else {
                            jZzb = -9223372036854775807L;
                        }
                        i9 |= true != this.zzk ? 0 : 4;
                        this.zza.zzd(jZzb, i9);
                        zzd(3);
                        i4 = -1;
                    }
                }
            } else if (zze(zzfpVar, this.zzb.zza, 9)) {
                this.zzb.zzk(0);
                int iZzd3 = this.zzb.zzd(24);
                if (iZzd3 != 1) {
                    zzff.zzf("PesReader", "Unexpected start code prefix: " + iZzd3);
                    i4 = -1;
                    this.zzj = -1;
                    i2 = 0;
                } else {
                    this.zzb.zzm(8);
                    zzfo zzfoVar = this.zzb;
                    int iZzd4 = zzfoVar.zzd(16);
                    zzfoVar.zzm(5);
                    this.zzk = this.zzb.zzo();
                    this.zzb.zzm(2);
                    this.zzf = this.zzb.zzo();
                    this.zzg = this.zzb.zzo();
                    this.zzb.zzm(6);
                    int iZzd5 = this.zzb.zzd(8);
                    this.zzi = iZzd5;
                    if (iZzd4 == 0) {
                        this.zzj = -1;
                    } else {
                        int i15 = (iZzd4 - 3) - iZzd5;
                        this.zzj = i15;
                        if (i15 < 0) {
                            zzff.zzf("PesReader", "Found negative packet payload size: " + i15);
                            i4 = -1;
                            this.zzj = -1;
                        }
                        i2 = 2;
                    }
                    i4 = -1;
                    i2 = 2;
                }
                zzd(i2);
            } else {
                i4 = -1;
            }
            i5 = 2;
            r6 = 0;
            i6 = 1;
        }
    }

    @Override // com.google.android.gms.internal.ads.zzaol
    public final void zzb(zzfw zzfwVar, zzacx zzacxVar, zzaok zzaokVar) {
        this.zze = zzfwVar;
        this.zza.zzb(zzacxVar, zzaokVar);
    }

    @Override // com.google.android.gms.internal.ads.zzaol
    public final void zzc() {
        this.zzc = 0;
        this.zzd = 0;
        this.zzh = false;
        this.zza.zze();
    }
}
