package com.google.android.gms.internal.wearable;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzbp {
    DOUBLE(0, 1, zzcg.DOUBLE),
    FLOAT(1, 1, zzcg.FLOAT),
    INT64(2, 1, zzcg.LONG),
    UINT64(3, 1, zzcg.LONG),
    INT32(4, 1, zzcg.INT),
    FIXED64(5, 1, zzcg.LONG),
    FIXED32(6, 1, zzcg.INT),
    BOOL(7, 1, zzcg.BOOLEAN),
    STRING(8, 1, zzcg.STRING),
    MESSAGE(9, 1, zzcg.MESSAGE),
    BYTES(10, 1, zzcg.BYTE_STRING),
    UINT32(11, 1, zzcg.INT),
    ENUM(12, 1, zzcg.ENUM),
    SFIXED32(13, 1, zzcg.INT),
    SFIXED64(14, 1, zzcg.LONG),
    SINT32(15, 1, zzcg.INT),
    SINT64(16, 1, zzcg.LONG),
    GROUP(17, 1, zzcg.MESSAGE),
    DOUBLE_LIST(18, 2, zzcg.DOUBLE),
    FLOAT_LIST(19, 2, zzcg.FLOAT),
    INT64_LIST(20, 2, zzcg.LONG),
    UINT64_LIST(21, 2, zzcg.LONG),
    INT32_LIST(22, 2, zzcg.INT),
    FIXED64_LIST(23, 2, zzcg.LONG),
    FIXED32_LIST(24, 2, zzcg.INT),
    BOOL_LIST(25, 2, zzcg.BOOLEAN),
    STRING_LIST(26, 2, zzcg.STRING),
    MESSAGE_LIST(27, 2, zzcg.MESSAGE),
    BYTES_LIST(28, 2, zzcg.BYTE_STRING),
    UINT32_LIST(29, 2, zzcg.INT),
    ENUM_LIST(30, 2, zzcg.ENUM),
    SFIXED32_LIST(31, 2, zzcg.INT),
    SFIXED64_LIST(32, 2, zzcg.LONG),
    SINT32_LIST(33, 2, zzcg.INT),
    SINT64_LIST(34, 2, zzcg.LONG),
    DOUBLE_LIST_PACKED(35, 3, zzcg.DOUBLE),
    FLOAT_LIST_PACKED(36, 3, zzcg.FLOAT),
    INT64_LIST_PACKED(37, 3, zzcg.LONG),
    UINT64_LIST_PACKED(38, 3, zzcg.LONG),
    INT32_LIST_PACKED(39, 3, zzcg.INT),
    FIXED64_LIST_PACKED(40, 3, zzcg.LONG),
    FIXED32_LIST_PACKED(41, 3, zzcg.INT),
    BOOL_LIST_PACKED(42, 3, zzcg.BOOLEAN),
    UINT32_LIST_PACKED(43, 3, zzcg.INT),
    ENUM_LIST_PACKED(44, 3, zzcg.ENUM),
    SFIXED32_LIST_PACKED(45, 3, zzcg.INT),
    SFIXED64_LIST_PACKED(46, 3, zzcg.LONG),
    SINT32_LIST_PACKED(47, 3, zzcg.INT),
    SINT64_LIST_PACKED(48, 3, zzcg.LONG),
    GROUP_LIST(49, 2, zzcg.MESSAGE),
    MAP(50, 4, zzcg.VOID);

    private static final zzbp[] zzZ;
    private final zzcg zzab;
    private final int zzac;
    private final Class zzad;

    static {
        zzbp[] zzbpVarArrValues = values();
        zzZ = new zzbp[zzbpVarArrValues.length];
        for (zzbp zzbpVar : zzbpVarArrValues) {
            zzZ[zzbpVar.zzac] = zzbpVar;
        }
    }

    zzbp(int i, int i2, zzcg zzcgVar) {
        this.zzac = i;
        this.zzab = zzcgVar;
        zzcg zzcgVar2 = zzcg.VOID;
        int i3 = i2 - 1;
        if (i3 == 1 || i3 == 3) {
            this.zzad = zzcgVar.zza();
        } else {
            this.zzad = null;
        }
        if (i2 == 1) {
            zzcgVar.ordinal();
        }
    }

    public final int zza() {
        return this.zzac;
    }
}
