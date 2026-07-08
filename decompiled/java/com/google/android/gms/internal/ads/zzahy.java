package com.google.android.gms.internal.ads;

import android.net.Uri;
import android.util.SparseArray;
import com.alibaba.fastjson.asm.Opcodes;
import com.google.android.gms.drive.DriveFile;
import com.parse.ParseException;
import java.io.IOException;
import java.math.RoundingMode;
import java.nio.ByteBuffer;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import org.checkerframework.checker.nullness.qual.EnsuresNonNull;
import org.checkerframework.checker.nullness.qual.RequiresNonNull;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzahy implements zzacu {
    public static final zzadb zza = new zzadb() { // from class: com.google.android.gms.internal.ads.zzahu
        @Override // com.google.android.gms.internal.ads.zzadb
        public final /* synthetic */ zzacu[] zza(Uri uri, Map map) {
            int i = zzada.zza;
            zzadb zzadbVar = zzahy.zza;
            return new zzacu[]{new zzahy(0)};
        }
    };
    private static final byte[] zzb = {49, 10, 48, 48, 58, 48, 48, 58, 48, 48, 44, 48, 48, 48, 32, 45, 45, 62, 32, 48, 48, 58, 48, 48, 58, 48, 48, 44, 48, 48, 48, 10};
    private static final byte[] zzc;
    private static final byte[] zzd;
    private static final byte[] zze;
    private static final UUID zzf;
    private static final Map zzg;
    private long zzA;
    private zzahx zzB;
    private boolean zzC;
    private int zzD;
    private long zzE;
    private boolean zzF;
    private long zzG;
    private long zzH;
    private long zzI;
    private zzfg zzJ;
    private zzfg zzK;
    private boolean zzL;
    private boolean zzM;
    private int zzN;
    private long zzO;
    private long zzP;
    private int zzQ;
    private int zzR;
    private int[] zzS;
    private int zzT;
    private int zzU;
    private int zzV;
    private int zzW;
    private boolean zzX;
    private long zzY;
    private int zzZ;
    private int zzaa;
    private int zzab;
    private boolean zzac;
    private boolean zzad;
    private boolean zzae;
    private int zzaf;
    private byte zzag;
    private boolean zzah;
    private zzacx zzai;
    private final zzaht zzh;
    private final zzaia zzi;
    private final SparseArray zzj;
    private final boolean zzk;
    private final zzfp zzl;
    private final zzfp zzm;
    private final zzfp zzn;
    private final zzfp zzo;
    private final zzfp zzp;
    private final zzfp zzq;
    private final zzfp zzr;
    private final zzfp zzs;
    private final zzfp zzt;
    private final zzfp zzu;
    private ByteBuffer zzv;
    private long zzw;
    private long zzx;
    private long zzy;
    private long zzz;

    static {
        int i = zzfy.zza;
        zzc = "Format: Start, End, ReadOrder, Layer, Style, Name, MarginL, MarginR, MarginV, Effect, Text".getBytes(zzfwq.zzc);
        zzd = new byte[]{68, 105, 97, 108, 111, 103, 117, 101, 58, 32, 48, 58, 48, 48, 58, 48, 48, 58, 48, 48, 44, 48, 58, 48, 48, 58, 48, 48, 58, 48, 48, 44};
        zze = new byte[]{87, 69, 66, 86, 84, 84, 10, 10, 48, 48, 58, 48, 48, 58, 48, 48, 46, 48, 48, 48, 32, 45, 45, 62, 32, 48, 48, 58, 48, 48, 58, 48, 48, 46, 48, 48, 48, 10};
        zzf = new UUID(72057594037932032L, -9223371306706625679L);
        HashMap map = new HashMap();
        map.put("htc_video_rotA-000", 0);
        map.put("htc_video_rotA-090", 90);
        map.put("htc_video_rotA-180", Integer.valueOf(Opcodes.GETFIELD));
        map.put("htc_video_rotA-270", 270);
        zzg = Collections.unmodifiableMap(map);
    }

    public zzahy() {
        this(0);
    }

    @RequiresNonNull({"#2.output"})
    private final int zzn(zzacv zzacvVar, zzahx zzahxVar, int i, boolean z) throws IOException {
        int i2;
        if ("S_TEXT/UTF8".equals(zzahxVar.zzb)) {
            zzv(zzacvVar, zzb, i);
            int i3 = this.zzaa;
            zzu();
            return i3;
        }
        if ("S_TEXT/ASS".equals(zzahxVar.zzb)) {
            zzv(zzacvVar, zzd, i);
            int i4 = this.zzaa;
            zzu();
            return i4;
        }
        if ("S_TEXT/WEBVTT".equals(zzahxVar.zzb)) {
            zzv(zzacvVar, zze, i);
            int i5 = this.zzaa;
            zzu();
            return i5;
        }
        zzaea zzaeaVar = zzahxVar.zzW;
        if (!this.zzac) {
            if (zzahxVar.zzg) {
                this.zzV &= -1073741825;
                if (!this.zzad) {
                    ((zzack) zzacvVar).zzn(this.zzn.zzM(), 0, 1, false);
                    this.zzZ++;
                    if ((this.zzn.zzM()[0] & 128) == 128) {
                        throw zzcc.zza("Extension bit is set in signal byte", null);
                    }
                    this.zzag = this.zzn.zzM()[0];
                    this.zzad = true;
                }
                byte b = this.zzag;
                if ((b & 1) == 1) {
                    int i6 = b & 2;
                    this.zzV |= 1073741824;
                    if (!this.zzah) {
                        ((zzack) zzacvVar).zzn(this.zzs.zzM(), 0, 8, false);
                        this.zzZ += 8;
                        this.zzah = true;
                        this.zzn.zzM()[0] = (byte) ((i6 != 2 ? 0 : 128) | 8);
                        this.zzn.zzK(0);
                        zzaeaVar.zzs(this.zzn, 1, 1);
                        this.zzaa++;
                        this.zzs.zzK(0);
                        zzaeaVar.zzs(this.zzs, 8, 1);
                        this.zzaa += 8;
                    }
                    if (i6 == 2) {
                        if (!this.zzae) {
                            ((zzack) zzacvVar).zzn(this.zzn.zzM(), 0, 1, false);
                            this.zzZ++;
                            this.zzn.zzK(0);
                            this.zzaf = this.zzn.zzm();
                            this.zzae = true;
                        }
                        int i7 = this.zzaf * 4;
                        this.zzn.zzH(i7);
                        ((zzack) zzacvVar).zzn(this.zzn.zzM(), 0, i7, false);
                        this.zzZ += i7;
                        int i8 = (this.zzaf >> 1) + 1;
                        int i9 = (i8 * 6) + 2;
                        ByteBuffer byteBuffer = this.zzv;
                        if (byteBuffer == null || byteBuffer.capacity() < i9) {
                            this.zzv = ByteBuffer.allocate(i9);
                        }
                        this.zzv.position(0);
                        this.zzv.putShort((short) i8);
                        int i10 = 0;
                        int i11 = 0;
                        while (true) {
                            i2 = this.zzaf;
                            if (i10 >= i2) {
                                break;
                            }
                            int iZzp = this.zzn.zzp();
                            int i12 = iZzp - i11;
                            if (i10 % 2 == 0) {
                                this.zzv.putShort((short) i12);
                            } else {
                                this.zzv.putInt(i12);
                            }
                            i10++;
                            i11 = iZzp;
                        }
                        int i13 = (i - this.zzZ) - i11;
                        if ((i2 & 1) == 1) {
                            this.zzv.putInt(i13);
                        } else {
                            this.zzv.putShort((short) i13);
                            this.zzv.putInt(0);
                        }
                        this.zzt.zzI(this.zzv.array(), i9);
                        zzaeaVar.zzs(this.zzt, i9, 1);
                        this.zzaa += i9;
                    }
                }
            } else {
                byte[] bArr = zzahxVar.zzh;
                if (bArr != null) {
                    this.zzq.zzI(bArr, bArr.length);
                }
            }
            if (!"A_OPUS".equals(zzahxVar.zzb) ? zzahxVar.zzf > 0 : z) {
                this.zzV |= DriveFile.MODE_READ_ONLY;
                this.zzu.zzH(0);
                int iZze = (this.zzq.zze() + i) - this.zzZ;
                this.zzn.zzH(4);
                this.zzn.zzM()[0] = (byte) ((iZze >> 24) & 255);
                this.zzn.zzM()[1] = (byte) ((iZze >> 16) & 255);
                this.zzn.zzM()[2] = (byte) ((iZze >> 8) & 255);
                this.zzn.zzM()[3] = (byte) (iZze & 255);
                zzaeaVar.zzs(this.zzn, 4, 2);
                this.zzaa += 4;
            }
            this.zzac = true;
        }
        int iZze2 = i + this.zzq.zze();
        if (!"V_MPEG4/ISO/AVC".equals(zzahxVar.zzb) && !"V_MPEGH/ISO/HEVC".equals(zzahxVar.zzb)) {
            if (zzahxVar.zzT != null) {
                zzek.zzf(this.zzq.zze() == 0);
                zzahxVar.zzT.zzd(zzacvVar);
            }
            while (true) {
                int i14 = this.zzZ;
                if (i14 >= iZze2) {
                    break;
                }
                int iZzo = zzo(zzacvVar, zzaeaVar, iZze2 - i14);
                this.zzZ += iZzo;
                this.zzaa += iZzo;
            }
        } else {
            byte[] bArrZzM = this.zzm.zzM();
            bArrZzM[0] = 0;
            bArrZzM[1] = 0;
            bArrZzM[2] = 0;
            int i15 = zzahxVar.zzX;
            int i16 = 4 - i15;
            while (this.zzZ < iZze2) {
                int i17 = this.zzab;
                if (i17 == 0) {
                    int iMin = Math.min(i15, this.zzq.zzb());
                    ((zzack) zzacvVar).zzn(bArrZzM, i16 + iMin, i15 - iMin, false);
                    if (iMin > 0) {
                        this.zzq.zzG(bArrZzM, i16, iMin);
                    }
                    this.zzZ += i15;
                    this.zzm.zzK(0);
                    this.zzab = this.zzm.zzp();
                    this.zzl.zzK(0);
                    zzady.zzb(zzaeaVar, this.zzl, 4);
                    this.zzaa += 4;
                } else {
                    int iZzo2 = zzo(zzacvVar, zzaeaVar, i17);
                    this.zzZ += iZzo2;
                    this.zzaa += iZzo2;
                    this.zzab -= iZzo2;
                }
            }
        }
        if ("A_VORBIS".equals(zzahxVar.zzb)) {
            this.zzo.zzK(0);
            zzady.zzb(zzaeaVar, this.zzo, 4);
            this.zzaa += 4;
        }
        int i18 = this.zzaa;
        zzu();
        return i18;
    }

    private final int zzo(zzacv zzacvVar, zzaea zzaeaVar, int i) throws IOException {
        int iZzb = this.zzq.zzb();
        if (iZzb <= 0) {
            return zzady.zza(zzaeaVar, zzacvVar, i, false);
        }
        int iMin = Math.min(i, iZzb);
        zzady.zzb(zzaeaVar, this.zzq, iMin);
        return iMin;
    }

    private final long zzp(long j) throws zzcc {
        long j2 = this.zzy;
        if (j2 != -9223372036854775807L) {
            return zzfy.zzs(j, j2, 1000L, RoundingMode.FLOOR);
        }
        throw zzcc.zza("Can't scale timecode prior to timecodeScale being set.", null);
    }

    @EnsuresNonNull({"cueTimesUs", "cueClusterPositions"})
    private final void zzq(int i) throws zzcc {
        if (this.zzJ == null || this.zzK == null) {
            throw zzcc.zza("Element " + i + " must be in a Cues", null);
        }
    }

    @EnsuresNonNull({"currentTrack"})
    private final void zzr(int i) throws zzcc {
        if (this.zzB != null) {
            return;
        }
        throw zzcc.zza("Element " + i + " must be in a TrackEntry", null);
    }

    /* JADX WARN: Removed duplicated region for block: B:34:0x0090  */
    /* JADX WARN: Removed duplicated region for block: B:37:0x0095  */
    /* JADX WARN: Removed duplicated region for block: B:43:0x00b3  */
    /* JADX WARN: Removed duplicated region for block: B:47:0x00cd  */
    /* JADX WARN: Removed duplicated region for block: B:54:0x00f9  */
    /* JADX WARN: Removed duplicated region for block: B:62:0x00e0 A[EDGE_INSN: B:62:0x00e0->B:51:0x00e0 BREAK  A[LOOP:0: B:45:0x00c5->B:50:0x00dd], SYNTHETIC] */
    @org.checkerframework.checker.nullness.qual.RequiresNonNull({"#1.output"})
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private final void zzs(com.google.android.gms.internal.ads.zzahx r18, long r19, int r21, int r22, int r23) {
        /*
            Method dump skipped, instruction units count: 292
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzahy.zzs(com.google.android.gms.internal.ads.zzahx, long, int, int, int):void");
    }

    private final void zzt(zzacv zzacvVar, int i) throws IOException {
        if (this.zzn.zze() >= i) {
            return;
        }
        if (this.zzn.zzc() < i) {
            zzfp zzfpVar = this.zzn;
            int iZzc = zzfpVar.zzc();
            zzfpVar.zzE(Math.max(iZzc + iZzc, i));
        }
        zzfp zzfpVar2 = this.zzn;
        ((zzack) zzacvVar).zzn(zzfpVar2.zzM(), zzfpVar2.zze(), i - zzfpVar2.zze(), false);
        this.zzn.zzJ(i);
    }

    private final void zzu() {
        this.zzZ = 0;
        this.zzaa = 0;
        this.zzab = 0;
        this.zzac = false;
        this.zzad = false;
        this.zzae = false;
        this.zzaf = 0;
        this.zzag = (byte) 0;
        this.zzah = false;
        this.zzq.zzH(0);
    }

    private final void zzv(zzacv zzacvVar, byte[] bArr, int i) throws IOException {
        int length = bArr.length;
        int i2 = length + i;
        if (this.zzr.zzc() < i2) {
            zzfp zzfpVar = this.zzr;
            byte[] bArrCopyOf = Arrays.copyOf(bArr, i2 + i);
            zzfpVar.zzI(bArrCopyOf, bArrCopyOf.length);
        } else {
            System.arraycopy(bArr, 0, this.zzr.zzM(), 0, length);
        }
        ((zzack) zzacvVar).zzn(this.zzr.zzM(), length, i, false);
        this.zzr.zzK(0);
        this.zzr.zzJ(i2);
    }

    private static byte[] zzw(long j, String str, long j2) {
        zzek.zzd(j != -9223372036854775807L);
        Locale locale = Locale.US;
        int i = (int) (j / 3600000000L);
        Integer numValueOf = Integer.valueOf(i);
        long j3 = j - (((long) i) * 3600000000L);
        int i2 = (int) (j3 / 60000000);
        Integer numValueOf2 = Integer.valueOf(i2);
        long j4 = j3 - (((long) i2) * 60000000);
        int i3 = (int) (j4 / 1000000);
        String str2 = String.format(locale, str, numValueOf, numValueOf2, Integer.valueOf(i3), Integer.valueOf((int) ((j4 - (((long) i3) * 1000000)) / j2)));
        int i4 = zzfy.zza;
        return str2.getBytes(zzfwq.zzc);
    }

    private static int[] zzx(int[] iArr, int i) {
        if (iArr == null) {
            return new int[i];
        }
        int length = iArr.length;
        return length >= i ? iArr : new int[Math.max(length + length, i)];
    }

    @Override // com.google.android.gms.internal.ads.zzacu
    public final int zzb(zzacv zzacvVar, zzadr zzadrVar) throws IOException {
        this.zzM = false;
        while (!this.zzM) {
            if (!this.zzh.zzc(zzacvVar)) {
                for (int i = 0; i < this.zzj.size(); i++) {
                    zzahx zzahxVar = (zzahx) this.zzj.valueAt(i);
                    zzahxVar.zzW.getClass();
                    zzaeb zzaebVar = zzahxVar.zzT;
                    if (zzaebVar != null) {
                        zzaebVar.zza(zzahxVar.zzW, zzahxVar.zzi);
                    }
                }
                return -1;
            }
            long jZzf = zzacvVar.zzf();
            if (this.zzF) {
                this.zzH = jZzf;
                zzadrVar.zza = this.zzG;
                this.zzF = false;
                return 1;
            }
            if (this.zzC) {
                long j = this.zzH;
                if (j != -1) {
                    zzadrVar.zza = j;
                    this.zzH = -1L;
                    return 1;
                }
            }
        }
        return 0;
    }

    @Override // com.google.android.gms.internal.ads.zzacu
    public final void zzc(zzacx zzacxVar) {
        this.zzai = zzacxVar;
    }

    @Override // com.google.android.gms.internal.ads.zzacu
    public final void zzd(long j, long j2) {
        this.zzI = -9223372036854775807L;
        this.zzN = 0;
        this.zzh.zzb();
        this.zzi.zze();
        zzu();
        for (int i = 0; i < this.zzj.size(); i++) {
            zzaeb zzaebVar = ((zzahx) this.zzj.valueAt(i)).zzT;
            if (zzaebVar != null) {
                zzaebVar.zzb();
            }
        }
    }

    @Override // com.google.android.gms.internal.ads.zzacu
    public final boolean zze(zzacv zzacvVar) throws IOException {
        return new zzahz().zza(zzacvVar);
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Failed to restore switch over string. Please report as a decompilation issue */
    /* JADX WARN: Removed duplicated region for block: B:187:0x0312  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    protected final void zzh(int r22) throws com.google.android.gms.internal.ads.zzcc {
        /*
            Method dump skipped, instruction units count: 1148
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzahy.zzh(int):void");
    }

    protected final void zzk(int i, long j, long j2) throws zzcc {
        zzek.zzb(this.zzai);
        if (i == 160) {
            this.zzX = false;
            this.zzY = 0L;
            return;
        }
        if (i == 174) {
            this.zzB = new zzahx();
            return;
        }
        if (i == 187) {
            this.zzL = false;
            return;
        }
        if (i == 19899) {
            this.zzD = -1;
            this.zzE = -1L;
            return;
        }
        if (i == 20533) {
            zzr(i);
            this.zzB.zzg = true;
            return;
        }
        if (i == 21968) {
            zzr(i);
            this.zzB.zzx = true;
            return;
        }
        if (i == 408125543) {
            long j3 = this.zzx;
            if (j3 != -1 && j3 != j) {
                throw zzcc.zza("Multiple Segment elements not supported", null);
            }
            this.zzx = j;
            this.zzw = j2;
            return;
        }
        if (i == 475249515) {
            this.zzJ = new zzfg(32);
            this.zzK = new zzfg(32);
        } else if (i == 524531317 && !this.zzC) {
            if (this.zzk && this.zzG != -1) {
                this.zzF = true;
            } else {
                this.zzai.zzO(new zzadt(this.zzA, 0L));
                this.zzC = true;
            }
        }
    }

    public zzahy(int i) {
        zzahr zzahrVar = new zzahr();
        this.zzx = -1L;
        this.zzy = -9223372036854775807L;
        this.zzz = -9223372036854775807L;
        this.zzA = -9223372036854775807L;
        this.zzG = -1L;
        this.zzH = -1L;
        this.zzI = -9223372036854775807L;
        this.zzh = zzahrVar;
        zzahrVar.zza(new zzahw(this, null));
        this.zzk = true;
        this.zzi = new zzaia();
        this.zzj = new SparseArray();
        this.zzn = new zzfp(4);
        this.zzo = new zzfp(ByteBuffer.allocate(4).putInt(-1).array());
        this.zzp = new zzfp(4);
        this.zzl = new zzfp(zzgm.zza);
        this.zzm = new zzfp(4);
        this.zzq = new zzfp();
        this.zzr = new zzfp();
        this.zzs = new zzfp(8);
        this.zzt = new zzfp();
        this.zzu = new zzfp();
        this.zzS = new int[1];
    }

    protected final void zzl(int i, String str) throws zzcc {
        if (i == 134) {
            zzr(i);
            this.zzB.zzb = str;
            return;
        }
        if (i == 17026) {
            if ("webm".equals(str) || "matroska".equals(str)) {
                return;
            }
            throw zzcc.zza("DocType " + str + " not supported", null);
        }
        if (i == 21358) {
            zzr(i);
            this.zzB.zza = str;
        } else {
            if (i != 2274716) {
                return;
            }
            zzr(i);
            this.zzB.zzZ = str;
        }
    }

    protected final void zzg(int i, int i2, zzacv zzacvVar) throws IOException {
        long j;
        int i3;
        int i4;
        int i5;
        int i6;
        int i7;
        int i8 = i;
        Throwable th = null;
        int i9 = 1;
        if (i8 != 161 && i8 != 163) {
            if (i8 == 165) {
                if (this.zzN != 2) {
                    return;
                }
                zzahx zzahxVar = (zzahx) this.zzj.get(this.zzT);
                if (this.zzW != 4 || !"V_VP9".equals(zzahxVar.zzb)) {
                    ((zzack) zzacvVar).zzo(i2, false);
                    return;
                }
                this.zzu.zzH(i2);
                ((zzack) zzacvVar).zzn(this.zzu.zzM(), 0, i2, false);
                return;
            }
            if (i8 == 16877) {
                zzr(i);
                zzahx zzahxVar2 = this.zzB;
                if (zzahxVar2.zzY != 1685485123 && zzahxVar2.zzY != 1685480259) {
                    ((zzack) zzacvVar).zzo(i2, false);
                    return;
                }
                zzahxVar2.zzN = new byte[i2];
                ((zzack) zzacvVar).zzn(zzahxVar2.zzN, 0, i2, false);
                return;
            }
            if (i8 == 16981) {
                zzr(i);
                zzahx zzahxVar3 = this.zzB;
                zzahxVar3.zzh = new byte[i2];
                ((zzack) zzacvVar).zzn(zzahxVar3.zzh, 0, i2, false);
                return;
            }
            if (i8 == 18402) {
                byte[] bArr = new byte[i2];
                ((zzack) zzacvVar).zzn(bArr, 0, i2, false);
                zzr(i);
                this.zzB.zzi = new zzadz(1, bArr, 0, 0);
                return;
            }
            if (i8 == 21419) {
                Arrays.fill(this.zzp.zzM(), (byte) 0);
                ((zzack) zzacvVar).zzn(this.zzp.zzM(), 4 - i2, i2, false);
                this.zzp.zzK(0);
                this.zzD = (int) this.zzp.zzu();
                return;
            }
            if (i8 == 25506) {
                zzr(i);
                zzahx zzahxVar4 = this.zzB;
                zzahxVar4.zzj = new byte[i2];
                ((zzack) zzacvVar).zzn(zzahxVar4.zzj, 0, i2, false);
                return;
            }
            if (i8 != 30322) {
                throw zzcc.zza("Unexpected id: " + i8, null);
            }
            zzr(i);
            zzahx zzahxVar5 = this.zzB;
            zzahxVar5.zzv = new byte[i2];
            ((zzack) zzacvVar).zzn(zzahxVar5.zzv, 0, i2, false);
            return;
        }
        if (this.zzN == 0) {
            this.zzT = (int) this.zzi.zzd(zzacvVar, false, true, 8);
            this.zzU = this.zzi.zza();
            this.zzP = -9223372036854775807L;
            this.zzN = 1;
            this.zzn.zzH(0);
        }
        zzahx zzahxVar6 = (zzahx) this.zzj.get(this.zzT);
        if (zzahxVar6 == null) {
            ((zzack) zzacvVar).zzo(i2 - this.zzU, false);
            this.zzN = 0;
            return;
        }
        zzahxVar6.zzW.getClass();
        if (this.zzN == 1) {
            zzt(zzacvVar, 3);
            int i10 = (this.zzn.zzM()[2] & 6) >> 1;
            byte b = 255;
            if (i10 == 0) {
                this.zzR = 1;
                int[] iArrZzx = zzx(this.zzS, 1);
                this.zzS = iArrZzx;
                iArrZzx[0] = (i2 - this.zzU) - 3;
            } else {
                zzt(zzacvVar, 4);
                int i11 = (this.zzn.zzM()[3] & 255) + 1;
                this.zzR = i11;
                int[] iArrZzx2 = zzx(this.zzS, i11);
                this.zzS = iArrZzx2;
                if (i10 == 2) {
                    int i12 = (i2 - this.zzU) - 4;
                    int i13 = this.zzR;
                    Arrays.fill(iArrZzx2, 0, i13, i12 / i13);
                } else {
                    if (i10 != 1) {
                        if (i10 != 3) {
                            throw zzcc.zza("Unexpected lacing value: 2", null);
                        }
                        int i14 = 0;
                        int i15 = 4;
                        int i16 = 0;
                        while (true) {
                            int i17 = this.zzR - 1;
                            if (i14 >= i17) {
                                this.zzS[i17] = ((i2 - this.zzU) - i15) - i16;
                                break;
                            }
                            this.zzS[i14] = 0;
                            int i18 = i15 + 1;
                            zzt(zzacvVar, i18);
                            if (this.zzn.zzM()[i15] == 0) {
                                throw zzcc.zza("No valid varint length mask found", th);
                            }
                            int i19 = 0;
                            while (true) {
                                if (i19 >= 8) {
                                    j = 0;
                                    i3 = i18;
                                    break;
                                }
                                int i20 = i9 << (7 - i19);
                                if ((this.zzn.zzM()[i15] & i20) != 0) {
                                    int i21 = i18 + i19;
                                    zzt(zzacvVar, i21);
                                    j = this.zzn.zzM()[i15] & b & (~i20);
                                    int i22 = i15 + 1;
                                    while (i22 < i21) {
                                        j = (j << 8) | ((long) (this.zzn.zzM()[i22] & b));
                                        i22++;
                                        i21 = i21;
                                        b = 255;
                                    }
                                    i3 = i21;
                                    if (i14 > 0) {
                                        j -= (1 << ((i19 * 7) + 6)) - 1;
                                    }
                                } else {
                                    i19++;
                                    i9 = 1;
                                    b = 255;
                                }
                            }
                            if (j < -2147483648L || j > 2147483647L) {
                                break;
                            }
                            int[] iArr = this.zzS;
                            int i23 = (int) j;
                            if (i14 != 0) {
                                i23 += iArr[i14 - 1];
                            }
                            iArr[i14] = i23;
                            i16 += i23;
                            i14++;
                            i15 = i3;
                            th = null;
                            i9 = 1;
                            b = 255;
                        }
                        throw zzcc.zza("EBML lacing sample size out of range.", null);
                    }
                    int i24 = 0;
                    int i25 = 0;
                    int i26 = 4;
                    while (true) {
                        i4 = this.zzR - 1;
                        if (i24 >= i4) {
                            break;
                        }
                        this.zzS[i24] = 0;
                        while (true) {
                            i5 = i26 + 1;
                            zzt(zzacvVar, i5);
                            int i27 = this.zzn.zzM()[i26] & 255;
                            int[] iArr2 = this.zzS;
                            i6 = iArr2[i24] + i27;
                            iArr2[i24] = i6;
                            if (i27 != 255) {
                                break;
                            } else {
                                i26 = i5;
                            }
                        }
                        i25 += i6;
                        i24++;
                        i26 = i5;
                    }
                    this.zzS[i4] = ((i2 - this.zzU) - i26) - i25;
                }
            }
            this.zzO = this.zzI + zzp((this.zzn.zzM()[0] << 8) | (this.zzn.zzM()[1] & 255));
            if (zzahxVar6.zzd == 2) {
                i7 = 1;
                this.zzV = i7;
                this.zzN = 2;
                this.zzQ = 0;
            } else {
                if (i8 == 163) {
                    if ((this.zzn.zzM()[2] & 128) == 128) {
                        i8 = Opcodes.IF_ICMPGT;
                        i7 = 1;
                        this.zzV = i7;
                        this.zzN = 2;
                        this.zzQ = 0;
                    } else {
                        i8 = Opcodes.IF_ICMPGT;
                    }
                }
                i7 = 0;
                this.zzV = i7;
                this.zzN = 2;
                this.zzQ = 0;
            }
        }
        if (i8 == 163) {
            while (true) {
                int i28 = this.zzQ;
                if (i28 >= this.zzR) {
                    this.zzN = 0;
                    return;
                }
                zzs(zzahxVar6, ((long) ((this.zzQ * zzahxVar6.zze) / 1000)) + this.zzO, this.zzV, zzn(zzacvVar, zzahxVar6, this.zzS[i28], false), 0);
                this.zzQ++;
            }
        } else {
            while (true) {
                int i29 = this.zzQ;
                if (i29 >= this.zzR) {
                    return;
                }
                int[] iArr3 = this.zzS;
                iArr3[i29] = zzn(zzacvVar, zzahxVar6, iArr3[i29], true);
                this.zzQ++;
            }
        }
    }

    protected final void zzi(int i, double d) throws zzcc {
        if (i == 181) {
            zzr(i);
            this.zzB.zzQ = (int) d;
            return;
        }
        if (i == 17545) {
            this.zzz = (long) d;
            return;
        }
        switch (i) {
            case 21969:
                zzr(i);
                this.zzB.zzD = (float) d;
                break;
            case 21970:
                zzr(i);
                this.zzB.zzE = (float) d;
                break;
            case 21971:
                zzr(i);
                this.zzB.zzF = (float) d;
                break;
            case 21972:
                zzr(i);
                this.zzB.zzG = (float) d;
                break;
            case 21973:
                zzr(i);
                this.zzB.zzH = (float) d;
                break;
            case 21974:
                zzr(i);
                this.zzB.zzI = (float) d;
                break;
            case 21975:
                zzr(i);
                this.zzB.zzJ = (float) d;
                break;
            case 21976:
                zzr(i);
                this.zzB.zzK = (float) d;
                break;
            case 21977:
                zzr(i);
                this.zzB.zzL = (float) d;
                break;
            case 21978:
                zzr(i);
                this.zzB.zzM = (float) d;
                break;
            default:
                switch (i) {
                    case 30323:
                        zzr(i);
                        this.zzB.zzs = (float) d;
                        break;
                    case 30324:
                        zzr(i);
                        this.zzB.zzt = (float) d;
                        break;
                    case 30325:
                        zzr(i);
                        this.zzB.zzu = (float) d;
                        break;
                }
                break;
        }
    }

    protected final void zzj(int i, long j) throws zzcc {
        boolean z;
        if (i == 20529) {
            if (j == 0) {
                return;
            }
            throw zzcc.zza("ContentEncodingOrder " + j + " not supported", null);
        }
        if (i == 20530) {
            if (j == 1) {
                return;
            }
            throw zzcc.zza("ContentEncodingScope " + j + " not supported", null);
        }
        switch (i) {
            case 131:
                zzr(i);
                this.zzB.zzd = (int) j;
                return;
            case 136:
                z = j == 1;
                zzr(i);
                this.zzB.zzV = z;
                return;
            case 155:
                this.zzP = zzp(j);
                return;
            case Opcodes.IF_ICMPEQ /* 159 */:
                zzr(i);
                this.zzB.zzO = (int) j;
                return;
            case Opcodes.ARETURN /* 176 */:
                zzr(i);
                this.zzB.zzl = (int) j;
                return;
            case Opcodes.PUTSTATIC /* 179 */:
                zzq(i);
                this.zzJ.zzc(zzp(j));
                return;
            case 186:
                zzr(i);
                this.zzB.zzm = (int) j;
                return;
            case 215:
                zzr(i);
                this.zzB.zzc = (int) j;
                return;
            case 231:
                this.zzI = zzp(j);
                return;
            case 238:
                this.zzW = (int) j;
                return;
            case 241:
                if (this.zzL) {
                    return;
                }
                zzq(i);
                this.zzK.zzc(j);
                this.zzL = true;
                return;
            case ParseException.INVALID_LINKED_SESSION /* 251 */:
                this.zzX = true;
                return;
            case 16871:
                zzr(i);
                this.zzB.zzY = (int) j;
                return;
            case 16980:
                if (j == 3) {
                    return;
                }
                throw zzcc.zza("ContentCompAlgo " + j + " not supported", null);
            case 17029:
                if (j < 1 || j > 2) {
                    throw zzcc.zza("DocTypeReadVersion " + j + " not supported", null);
                }
                return;
            case 17143:
                if (j == 1) {
                    return;
                }
                throw zzcc.zza("EBMLReadVersion " + j + " not supported", null);
            case 18401:
                if (j == 5) {
                    return;
                }
                throw zzcc.zza("ContentEncAlgo " + j + " not supported", null);
            case 18408:
                if (j == 1) {
                    return;
                }
                throw zzcc.zza("AESSettingsCipherMode " + j + " not supported", null);
            case 21420:
                this.zzE = j + this.zzx;
                return;
            case 21432:
                int i2 = (int) j;
                zzr(i);
                if (i2 == 0) {
                    this.zzB.zzw = 0;
                    return;
                }
                if (i2 == 1) {
                    this.zzB.zzw = 2;
                    return;
                } else if (i2 == 3) {
                    this.zzB.zzw = 1;
                    return;
                } else {
                    if (i2 != 15) {
                        return;
                    }
                    this.zzB.zzw = 3;
                    return;
                }
            case 21680:
                zzr(i);
                this.zzB.zzo = (int) j;
                return;
            case 21682:
                zzr(i);
                this.zzB.zzq = (int) j;
                return;
            case 21690:
                zzr(i);
                this.zzB.zzp = (int) j;
                return;
            case 21930:
                z = j == 1;
                zzr(i);
                this.zzB.zzU = z;
                return;
            case 21938:
                zzr(i);
                zzahx zzahxVar = this.zzB;
                zzahxVar.zzx = true;
                zzahxVar.zzn = (int) j;
                return;
            case 21998:
                zzr(i);
                this.zzB.zzf = (int) j;
                return;
            case 22186:
                zzr(i);
                this.zzB.zzR = j;
                return;
            case 22203:
                zzr(i);
                this.zzB.zzS = j;
                return;
            case 25188:
                zzr(i);
                this.zzB.zzP = (int) j;
                return;
            case 30114:
                this.zzY = j;
                return;
            case 30321:
                int i3 = (int) j;
                zzr(i);
                if (i3 == 0) {
                    this.zzB.zzr = 0;
                    return;
                }
                if (i3 == 1) {
                    this.zzB.zzr = 1;
                    return;
                } else if (i3 == 2) {
                    this.zzB.zzr = 2;
                    return;
                } else {
                    if (i3 != 3) {
                        return;
                    }
                    this.zzB.zzr = 3;
                    return;
                }
            case 2352003:
                zzr(i);
                this.zzB.zze = (int) j;
                return;
            case 2807729:
                this.zzy = j;
                return;
            default:
                switch (i) {
                    case 21945:
                        int i4 = (int) j;
                        zzr(i);
                        if (i4 == 1) {
                            this.zzB.zzA = 2;
                            return;
                        } else {
                            if (i4 != 2) {
                                return;
                            }
                            this.zzB.zzA = 1;
                            return;
                        }
                    case 21946:
                        zzr(i);
                        int iZzb = zzt.zzb((int) j);
                        if (iZzb != -1) {
                            this.zzB.zzz = iZzb;
                            return;
                        }
                        return;
                    case 21947:
                        zzr(i);
                        this.zzB.zzx = true;
                        int iZza = zzt.zza((int) j);
                        if (iZza != -1) {
                            this.zzB.zzy = iZza;
                            return;
                        }
                        return;
                    case 21948:
                        zzr(i);
                        this.zzB.zzB = (int) j;
                        return;
                    case 21949:
                        zzr(i);
                        this.zzB.zzC = (int) j;
                        return;
                    default:
                        return;
                }
        }
    }
}
