package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzlv {
    DOUBLE(0, 1, zzmq.DOUBLE),
    FLOAT(1, 1, zzmq.FLOAT),
    INT64(2, 1, zzmq.LONG),
    UINT64(3, 1, zzmq.LONG),
    INT32(4, 1, zzmq.INT),
    FIXED64(5, 1, zzmq.LONG),
    FIXED32(6, 1, zzmq.INT),
    BOOL(7, 1, zzmq.BOOLEAN),
    STRING(8, 1, zzmq.STRING),
    MESSAGE(9, 1, zzmq.MESSAGE),
    BYTES(10, 1, zzmq.BYTE_STRING),
    UINT32(11, 1, zzmq.INT),
    ENUM(12, 1, zzmq.ENUM),
    SFIXED32(13, 1, zzmq.INT),
    SFIXED64(14, 1, zzmq.LONG),
    SINT32(15, 1, zzmq.INT),
    SINT64(16, 1, zzmq.LONG),
    GROUP(17, 1, zzmq.MESSAGE),
    DOUBLE_LIST(18, 2, zzmq.DOUBLE),
    FLOAT_LIST(19, 2, zzmq.FLOAT),
    INT64_LIST(20, 2, zzmq.LONG),
    UINT64_LIST(21, 2, zzmq.LONG),
    INT32_LIST(22, 2, zzmq.INT),
    FIXED64_LIST(23, 2, zzmq.LONG),
    FIXED32_LIST(24, 2, zzmq.INT),
    BOOL_LIST(25, 2, zzmq.BOOLEAN),
    STRING_LIST(26, 2, zzmq.STRING),
    MESSAGE_LIST(27, 2, zzmq.MESSAGE),
    BYTES_LIST(28, 2, zzmq.BYTE_STRING),
    UINT32_LIST(29, 2, zzmq.INT),
    ENUM_LIST(30, 2, zzmq.ENUM),
    SFIXED32_LIST(31, 2, zzmq.INT),
    SFIXED64_LIST(32, 2, zzmq.LONG),
    SINT32_LIST(33, 2, zzmq.INT),
    SINT64_LIST(34, 2, zzmq.LONG),
    DOUBLE_LIST_PACKED(35, 3, zzmq.DOUBLE),
    FLOAT_LIST_PACKED(36, 3, zzmq.FLOAT),
    INT64_LIST_PACKED(37, 3, zzmq.LONG),
    UINT64_LIST_PACKED(38, 3, zzmq.LONG),
    INT32_LIST_PACKED(39, 3, zzmq.INT),
    FIXED64_LIST_PACKED(40, 3, zzmq.LONG),
    FIXED32_LIST_PACKED(41, 3, zzmq.INT),
    BOOL_LIST_PACKED(42, 3, zzmq.BOOLEAN),
    UINT32_LIST_PACKED(43, 3, zzmq.INT),
    ENUM_LIST_PACKED(44, 3, zzmq.ENUM),
    SFIXED32_LIST_PACKED(45, 3, zzmq.INT),
    SFIXED64_LIST_PACKED(46, 3, zzmq.LONG),
    SINT32_LIST_PACKED(47, 3, zzmq.INT),
    SINT64_LIST_PACKED(48, 3, zzmq.LONG),
    GROUP_LIST(49, 2, zzmq.MESSAGE),
    MAP(50, 4, zzmq.VOID);

    private static final zzlv[] zzZ;
    private final zzmq zzab;
    private final int zzac;
    private final Class<?> zzad;

    static {
        zzlv[] zzlvVarArrValues = values();
        zzZ = new zzlv[zzlvVarArrValues.length];
        for (zzlv zzlvVar : zzlvVarArrValues) {
            zzZ[zzlvVar.zzac] = zzlvVar;
        }
    }

    zzlv(int i, int i2, zzmq zzmqVar) {
        this.zzac = i;
        this.zzab = zzmqVar;
        zzmq zzmqVar2 = zzmq.VOID;
        int i3 = i2 - 1;
        if (i3 == 1 || i3 == 3) {
            this.zzad = zzmqVar.zza();
        } else {
            this.zzad = null;
        }
        if (i2 == 1) {
            zzmqVar.ordinal();
        }
    }

    public final int zza() {
        return this.zzac;
    }
}
