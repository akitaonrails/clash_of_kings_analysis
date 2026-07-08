package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzqh {
    DOUBLE(0, 1, zzqy.DOUBLE),
    FLOAT(1, 1, zzqy.FLOAT),
    INT64(2, 1, zzqy.LONG),
    UINT64(3, 1, zzqy.LONG),
    INT32(4, 1, zzqy.INT),
    FIXED64(5, 1, zzqy.LONG),
    FIXED32(6, 1, zzqy.INT),
    BOOL(7, 1, zzqy.BOOLEAN),
    STRING(8, 1, zzqy.STRING),
    MESSAGE(9, 1, zzqy.MESSAGE),
    BYTES(10, 1, zzqy.BYTE_STRING),
    UINT32(11, 1, zzqy.INT),
    ENUM(12, 1, zzqy.ENUM),
    SFIXED32(13, 1, zzqy.INT),
    SFIXED64(14, 1, zzqy.LONG),
    SINT32(15, 1, zzqy.INT),
    SINT64(16, 1, zzqy.LONG),
    GROUP(17, 1, zzqy.MESSAGE),
    DOUBLE_LIST(18, 2, zzqy.DOUBLE),
    FLOAT_LIST(19, 2, zzqy.FLOAT),
    INT64_LIST(20, 2, zzqy.LONG),
    UINT64_LIST(21, 2, zzqy.LONG),
    INT32_LIST(22, 2, zzqy.INT),
    FIXED64_LIST(23, 2, zzqy.LONG),
    FIXED32_LIST(24, 2, zzqy.INT),
    BOOL_LIST(25, 2, zzqy.BOOLEAN),
    STRING_LIST(26, 2, zzqy.STRING),
    MESSAGE_LIST(27, 2, zzqy.MESSAGE),
    BYTES_LIST(28, 2, zzqy.BYTE_STRING),
    UINT32_LIST(29, 2, zzqy.INT),
    ENUM_LIST(30, 2, zzqy.ENUM),
    SFIXED32_LIST(31, 2, zzqy.INT),
    SFIXED64_LIST(32, 2, zzqy.LONG),
    SINT32_LIST(33, 2, zzqy.INT),
    SINT64_LIST(34, 2, zzqy.LONG),
    DOUBLE_LIST_PACKED(35, 3, zzqy.DOUBLE),
    FLOAT_LIST_PACKED(36, 3, zzqy.FLOAT),
    INT64_LIST_PACKED(37, 3, zzqy.LONG),
    UINT64_LIST_PACKED(38, 3, zzqy.LONG),
    INT32_LIST_PACKED(39, 3, zzqy.INT),
    FIXED64_LIST_PACKED(40, 3, zzqy.LONG),
    FIXED32_LIST_PACKED(41, 3, zzqy.INT),
    BOOL_LIST_PACKED(42, 3, zzqy.BOOLEAN),
    UINT32_LIST_PACKED(43, 3, zzqy.INT),
    ENUM_LIST_PACKED(44, 3, zzqy.ENUM),
    SFIXED32_LIST_PACKED(45, 3, zzqy.INT),
    SFIXED64_LIST_PACKED(46, 3, zzqy.LONG),
    SINT32_LIST_PACKED(47, 3, zzqy.INT),
    SINT64_LIST_PACKED(48, 3, zzqy.LONG),
    GROUP_LIST(49, 2, zzqy.MESSAGE),
    MAP(50, 4, zzqy.VOID);

    private static final zzqh[] zzZ;
    private final zzqy zzab;
    private final int zzac;
    private final Class zzad;

    static {
        zzqh[] zzqhVarArrValues = values();
        zzZ = new zzqh[zzqhVarArrValues.length];
        for (zzqh zzqhVar : zzqhVarArrValues) {
            zzZ[zzqhVar.zzac] = zzqhVar;
        }
    }

    zzqh(int i, int i2, zzqy zzqyVar) {
        this.zzac = i;
        this.zzab = zzqyVar;
        zzqy zzqyVar2 = zzqy.VOID;
        int i3 = i2 - 1;
        if (i3 == 1 || i3 == 3) {
            this.zzad = zzqyVar.zza();
        } else {
            this.zzad = null;
        }
        if (i2 == 1) {
            zzqyVar.ordinal();
        }
    }

    public final int zza() {
        return this.zzac;
    }
}
