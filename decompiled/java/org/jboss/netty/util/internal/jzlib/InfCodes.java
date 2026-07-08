package org.jboss.netty.util.internal.jzlib;

import androidx.core.app.FrameMetricsAggregator;
import com.google.android.gms.location.places.Place;

/* JADX INFO: loaded from: classes7.dex */
final class InfCodes {
    private static final int BADCODE = 9;
    private static final int COPY = 5;
    private static final int DIST = 3;
    private static final int DISTEXT = 4;
    private static final int END = 8;
    private static final int LEN = 1;
    private static final int LENEXT = 2;
    private static final int LIT = 6;
    private static final int START = 0;
    private static final int WASH = 7;
    private static final int[] inflate_mask = {0, 1, 3, 7, 15, 31, 63, 127, 255, FrameMetricsAggregator.EVERY_DURATION, Place.TYPE_SUBLOCALITY_LEVEL_1, 2047, 4095, 8191, 16383, 32767, 65535};
    private byte dbits;
    private int dist;
    private int[] dtree;
    private int dtree_index;
    private int get;
    private byte lbits;
    private int len;
    private int lit;
    private int[] ltree;
    private int ltree_index;
    private int mode;
    private int need;
    private int[] tree;
    private int tree_index = 0;

    InfCodes() {
    }

    void init(int i, int i2, int[] iArr, int i3, int[] iArr2, int i4) {
        this.mode = 0;
        this.lbits = (byte) i;
        this.dbits = (byte) i2;
        this.ltree = iArr;
        this.ltree_index = i3;
        this.dtree = iArr2;
        this.dtree_index = i4;
        this.tree = null;
    }

    /* JADX WARN: Code restructure failed: missing block: B:20:0x0094, code lost:
    
        r18.bitb = r3;
        r18.bitk = r4;
        r19.avail_in = r2;
        r19.total_in += (long) (r1 - r19.next_in_index);
        r19.next_in_index = r1;
        r18.write = r5;
     */
    /* JADX WARN: Code restructure failed: missing block: B:21:0x00ac, code lost:
    
        return r18.inflate_flush(r19, 1);
     */
    /* JADX WARN: Removed duplicated region for block: B:104:0x0232  */
    /* JADX WARN: Removed duplicated region for block: B:134:0x0324  */
    /* JADX WARN: Removed duplicated region for block: B:168:0x0285 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:169:0x0276 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:172:0x0371 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:174:0x0366 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:59:0x015e A[LOOP:2: B:58:0x015c->B:59:0x015e, LOOP_END] */
    /* JADX WARN: Removed duplicated region for block: B:62:0x0166  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    int proc(org.jboss.netty.util.internal.jzlib.InfBlocks r18, org.jboss.netty.util.internal.jzlib.ZStream r19, int r20) {
        /*
            Method dump skipped, instruction units count: 982
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: org.jboss.netty.util.internal.jzlib.InfCodes.proc(org.jboss.netty.util.internal.jzlib.InfBlocks, org.jboss.netty.util.internal.jzlib.ZStream, int):int");
    }

    int inflate_fast(int i, int i2, int[] iArr, int i3, int[] iArr2, int i4, InfBlocks infBlocks, ZStream zStream) {
        int i5;
        int i6;
        int i7 = zStream.next_in_index;
        int i8 = zStream.avail_in;
        int i9 = infBlocks.bitb;
        int i10 = infBlocks.bitk;
        int i11 = infBlocks.write;
        int i12 = i11 < infBlocks.read ? (infBlocks.read - i11) - 1 : infBlocks.end - i11;
        int[] iArr3 = inflate_mask;
        int i13 = iArr3[i];
        int i14 = iArr3[i2];
        while (true) {
            if (i10 < 20) {
                i8--;
                i9 |= (zStream.next_in[i7] & 255) << i10;
                i10 += 8;
                i7++;
            } else {
                int i15 = i9 & i13;
                int i16 = (i3 + i15) * 3;
                int i17 = iArr[i16];
                if (i17 == 0) {
                    int i18 = iArr[i16 + 1];
                    i9 >>= i18;
                    i10 -= i18;
                    i6 = i11 + 1;
                    infBlocks.window[i11] = (byte) iArr[i16 + 2];
                } else {
                    do {
                        int i19 = iArr[i16 + 1];
                        i9 >>= i19;
                        i10 -= i19;
                        if ((i17 & 16) != 0) {
                            int i20 = i17 & 15;
                            int i21 = iArr[i16 + 2] + (inflate_mask[i20] & i9);
                            int i22 = i9 >> i20;
                            int i23 = i10 - i20;
                            while (i23 < 15) {
                                i8--;
                                i22 |= (zStream.next_in[i7] & 255) << i23;
                                i23 += 8;
                                i7++;
                            }
                            int i24 = i22 & i14;
                            int i25 = (i4 + i24) * 3;
                            int i26 = iArr2[i25];
                            while (true) {
                                int i27 = iArr2[i25 + 1];
                                i22 >>= i27;
                                i23 -= i27;
                                if ((i26 & 16) != 0) {
                                    int i28 = i26 & 15;
                                    int i29 = i7;
                                    int i30 = i8;
                                    while (i23 < i28) {
                                        i30--;
                                        i22 |= (zStream.next_in[i29] & 255) << i23;
                                        i23 += 8;
                                        i29++;
                                    }
                                    int i31 = iArr2[i25 + 2] + (inflate_mask[i28] & i22);
                                    int i32 = i22 >> i28;
                                    int i33 = i23 - i28;
                                    int i34 = i12 - i21;
                                    if (i11 >= i31) {
                                        int i35 = i11 - i31;
                                        int i36 = i11 - i35;
                                        if (i36 > 0 && 2 > i36) {
                                            int i37 = i11 + 1;
                                            int i38 = i35 + 1;
                                            infBlocks.window[i11] = infBlocks.window[i35];
                                            i11 += 2;
                                            i5 = i35 + 2;
                                            infBlocks.window[i37] = infBlocks.window[i38];
                                        } else {
                                            System.arraycopy(infBlocks.window, i35, infBlocks.window, i11, 2);
                                            i11 += 2;
                                            i5 = i35 + 2;
                                        }
                                        i21 -= 2;
                                    } else {
                                        i5 = i11 - i31;
                                        do {
                                            i5 += infBlocks.end;
                                        } while (i5 < 0);
                                        int i39 = infBlocks.end - i5;
                                        if (i21 > i39) {
                                            i21 -= i39;
                                            int i40 = i11 - i5;
                                            if (i40 <= 0 || i39 <= i40) {
                                                System.arraycopy(infBlocks.window, i5, infBlocks.window, i11, i39);
                                                i11 += i39;
                                            } else {
                                                while (true) {
                                                    int i41 = i5 + 1;
                                                    infBlocks.window[i11] = infBlocks.window[i5];
                                                    i39--;
                                                    i11++;
                                                    if (i39 == 0) {
                                                        break;
                                                    }
                                                    i5 = i41;
                                                }
                                            }
                                            i5 = 0;
                                        }
                                    }
                                    int i42 = i11 - i5;
                                    if (i42 <= 0 || i21 <= i42) {
                                        System.arraycopy(infBlocks.window, i5, infBlocks.window, i11, i21);
                                        i11 += i21;
                                    } else {
                                        while (true) {
                                            int i43 = i5 + 1;
                                            infBlocks.window[i11] = infBlocks.window[i5];
                                            i21--;
                                            i11++;
                                            if (i21 == 0) {
                                                break;
                                            }
                                            i5 = i43;
                                        }
                                    }
                                    i8 = i30;
                                    i7 = i29;
                                    i9 = i32;
                                    i10 = i33;
                                    i12 = i34;
                                } else if ((i26 & 64) == 0) {
                                    i24 = i24 + iArr2[i25 + 2] + (inflate_mask[i26] & i22);
                                    i25 = (i4 + i24) * 3;
                                    i26 = iArr2[i25];
                                } else {
                                    zStream.msg = "invalid distance code";
                                    int i44 = zStream.avail_in - i8;
                                    int i45 = i23 >> 3;
                                    if (i45 < i44) {
                                        i44 = i45;
                                    }
                                    int i46 = i7 - i44;
                                    infBlocks.bitb = i22;
                                    infBlocks.bitk = i23 - (i44 << 3);
                                    zStream.avail_in = i8 + i44;
                                    zStream.total_in += (long) (i46 - zStream.next_in_index);
                                    zStream.next_in_index = i46;
                                    infBlocks.write = i11;
                                    return -3;
                                }
                            }
                        } else {
                            if ((i17 & 64) != 0) {
                                if ((i17 & 32) != 0) {
                                    int i47 = zStream.avail_in - i8;
                                    int i48 = i10 >> 3;
                                    if (i48 < i47) {
                                        i47 = i48;
                                    }
                                    int i49 = i7 - i47;
                                    infBlocks.bitb = i9;
                                    infBlocks.bitk = i10 - (i47 << 3);
                                    zStream.avail_in = i8 + i47;
                                    zStream.total_in += (long) (i49 - zStream.next_in_index);
                                    zStream.next_in_index = i49;
                                    infBlocks.write = i11;
                                    return 1;
                                }
                                zStream.msg = "invalid literal/length code";
                                int i50 = zStream.avail_in - i8;
                                int i51 = i10 >> 3;
                                if (i51 < i50) {
                                    i50 = i51;
                                }
                                int i52 = i7 - i50;
                                infBlocks.bitb = i9;
                                infBlocks.bitk = i10 - (i50 << 3);
                                zStream.avail_in = i8 + i50;
                                zStream.total_in += (long) (i52 - zStream.next_in_index);
                                zStream.next_in_index = i52;
                                infBlocks.write = i11;
                                return -3;
                            }
                            i15 = i15 + iArr[i16 + 2] + (inflate_mask[i17] & i9);
                            i16 = (i3 + i15) * 3;
                            i17 = iArr[i16];
                        }
                    } while (i17 != 0);
                    int i53 = iArr[i16 + 1];
                    i9 >>= i53;
                    i10 -= i53;
                    i6 = i11 + 1;
                    infBlocks.window[i11] = (byte) iArr[i16 + 2];
                }
                i12--;
                i11 = i6;
                if (i12 < 258 || i8 < 10) {
                    break;
                }
            }
        }
        int i54 = zStream.avail_in - i8;
        int i55 = i10 >> 3;
        if (i55 < i54) {
            i54 = i55;
        }
        int i56 = i7 - i54;
        infBlocks.bitb = i9;
        infBlocks.bitk = i10 - (i54 << 3);
        zStream.avail_in = i8 + i54;
        zStream.total_in += (long) (i56 - zStream.next_in_index);
        zStream.next_in_index = i56;
        infBlocks.write = i11;
        return 0;
    }
}
