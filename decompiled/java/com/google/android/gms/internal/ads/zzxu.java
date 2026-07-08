package com.google.android.gms.internal.ads;

import android.content.Context;
import android.util.SparseArray;
import android.util.SparseBooleanArray;
import com.vk.api.sdk.exceptions.VKApiCodes;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzxu extends zzdg {
    public static final zzxu zzF;

    @Deprecated
    public static final zzxu zzG;

    @Deprecated
    public static final zzn zzH;
    private static final String zzW;
    private static final String zzX;
    private static final String zzY;
    private static final String zzZ;
    private static final String zzaa;
    private static final String zzab;
    private static final String zzac;
    private static final String zzad;
    private static final String zzae;
    private static final String zzaf;
    private static final String zzag;
    private static final String zzah;
    private static final String zzai;
    private static final String zzaj;
    private static final String zzak;
    private static final String zzal;
    private static final String zzam;
    private static final String zzan;
    private static final String zzao;
    public final boolean zzI;
    public final boolean zzJ;
    public final boolean zzK;
    public final boolean zzL;
    public final boolean zzM;
    public final boolean zzN;
    public final boolean zzO;
    public final boolean zzP;
    public final boolean zzQ;
    public final boolean zzR;
    public final boolean zzS;
    public final boolean zzT;
    public final boolean zzU;
    public final boolean zzV;
    private final SparseArray zzap;
    private final SparseBooleanArray zzaq;

    static {
        zzxu zzxuVar = new zzxu(new zzxs());
        zzF = zzxuVar;
        zzG = zzxuVar;
        zzW = Integer.toString(1000, 36);
        zzX = Integer.toString(1001, 36);
        zzY = Integer.toString(1002, 36);
        zzZ = Integer.toString(1003, 36);
        zzaa = Integer.toString(1004, 36);
        zzab = Integer.toString(1005, 36);
        zzac = Integer.toString(1006, 36);
        zzad = Integer.toString(1007, 36);
        zzae = Integer.toString(1008, 36);
        zzaf = Integer.toString(1009, 36);
        zzag = Integer.toString(1010, 36);
        zzah = Integer.toString(1011, 36);
        zzai = Integer.toString(1012, 36);
        zzaj = Integer.toString(1013, 36);
        zzak = Integer.toString(1014, 36);
        zzal = Integer.toString(1015, 36);
        zzam = Integer.toString(1016, 36);
        zzan = Integer.toString(1017, 36);
        zzao = Integer.toString(1018, 36);
        zzH = new zzn() { // from class: com.google.android.gms.internal.ads.zzxq
        };
    }

    private zzxu(zzxs zzxsVar) {
        super(zzxsVar);
        this.zzI = zzxsVar.zza;
        this.zzJ = false;
        this.zzK = zzxsVar.zzb;
        this.zzL = false;
        this.zzM = zzxsVar.zzc;
        this.zzN = false;
        this.zzO = false;
        this.zzP = false;
        this.zzQ = false;
        this.zzR = zzxsVar.zzd;
        this.zzS = zzxsVar.zze;
        this.zzT = zzxsVar.zzf;
        this.zzU = false;
        this.zzV = zzxsVar.zzg;
        this.zzap = zzxsVar.zzh;
        this.zzaq = zzxsVar.zzi;
    }

    public static zzxu zzd(Context context) {
        return new zzxu(new zzxs(context));
    }

    @Override // com.google.android.gms.internal.ads.zzdg
    public final boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (obj != null && getClass() == obj.getClass()) {
            zzxu zzxuVar = (zzxu) obj;
            if (super.equals(zzxuVar) && this.zzI == zzxuVar.zzI && this.zzK == zzxuVar.zzK && this.zzM == zzxuVar.zzM && this.zzR == zzxuVar.zzR && this.zzS == zzxuVar.zzS && this.zzT == zzxuVar.zzT && this.zzV == zzxuVar.zzV) {
                SparseBooleanArray sparseBooleanArray = this.zzaq;
                SparseBooleanArray sparseBooleanArray2 = zzxuVar.zzaq;
                int size = sparseBooleanArray.size();
                if (sparseBooleanArray2.size() == size) {
                    int i = 0;
                    while (true) {
                        if (i >= size) {
                            SparseArray sparseArray = this.zzap;
                            SparseArray sparseArray2 = zzxuVar.zzap;
                            int size2 = sparseArray.size();
                            if (sparseArray2.size() == size2) {
                                for (int i2 = 0; i2 < size2; i2++) {
                                    int iIndexOfKey = sparseArray2.indexOfKey(sparseArray.keyAt(i2));
                                    if (iIndexOfKey >= 0) {
                                        Map map = (Map) sparseArray.valueAt(i2);
                                        Map map2 = (Map) sparseArray2.valueAt(iIndexOfKey);
                                        if (map2.size() == map.size()) {
                                            for (Map.Entry entry : map.entrySet()) {
                                                zzws zzwsVar = (zzws) entry.getKey();
                                                if (!map2.containsKey(zzwsVar) || !zzfy.zzF(entry.getValue(), map2.get(zzwsVar))) {
                                                }
                                            }
                                        }
                                    }
                                }
                                return true;
                            }
                        } else {
                            if (sparseBooleanArray2.indexOfKey(sparseBooleanArray.keyAt(i)) < 0) {
                                break;
                            }
                            i++;
                        }
                    }
                }
            }
        }
        return false;
    }

    @Override // com.google.android.gms.internal.ads.zzdg
    public final int hashCode() {
        return (((((((((((((((super.hashCode() + 31) * 31) + (this.zzI ? 1 : 0)) * VKApiCodes.CODE_CALL_LINK_OUTDATED) + (this.zzK ? 1 : 0)) * VKApiCodes.CODE_CALL_LINK_OUTDATED) + (this.zzM ? 1 : 0)) * 28629151) + (this.zzR ? 1 : 0)) * 31) + (this.zzS ? 1 : 0)) * 31) + (this.zzT ? 1 : 0)) * VKApiCodes.CODE_CALL_LINK_OUTDATED) + (this.zzV ? 1 : 0)) * 31;
    }

    public final zzxs zzc() {
        return new zzxs(this, null);
    }

    @Deprecated
    public final zzxw zze(int i, zzws zzwsVar) {
        Map map = (Map) this.zzap.get(i);
        if (map != null) {
            return (zzxw) map.get(zzwsVar);
        }
        return null;
    }

    public final boolean zzf(int i) {
        return this.zzaq.get(i);
    }

    @Deprecated
    public final boolean zzg(int i, zzws zzwsVar) {
        Map map = (Map) this.zzap.get(i);
        return map != null && map.containsKey(zzwsVar);
    }
}
