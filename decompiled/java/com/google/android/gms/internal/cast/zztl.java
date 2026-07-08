package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public enum zztl {
    DOUBLE(zztm.DOUBLE, 1),
    FLOAT(zztm.FLOAT, 5),
    INT64(zztm.LONG, 0),
    UINT64(zztm.LONG, 0),
    INT32(zztm.INT, 0),
    FIXED64(zztm.LONG, 1),
    FIXED32(zztm.INT, 5),
    BOOL(zztm.BOOLEAN, 0),
    STRING(zztm.STRING, 2),
    GROUP(zztm.MESSAGE, 3),
    MESSAGE(zztm.MESSAGE, 2),
    BYTES(zztm.BYTE_STRING, 2),
    UINT32(zztm.INT, 0),
    ENUM(zztm.ENUM, 0),
    SFIXED32(zztm.INT, 5),
    SFIXED64(zztm.LONG, 1),
    SINT32(zztm.INT, 0),
    SINT64(zztm.LONG, 0);

    private final zztm zzt;

    zztl(zztm zztmVar, int i) {
        this.zzt = zztmVar;
    }

    public final zztm zza() {
        return this.zzt;
    }
}
