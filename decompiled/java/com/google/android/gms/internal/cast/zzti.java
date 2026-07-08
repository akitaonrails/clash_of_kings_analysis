package com.google.android.gms.internal.cast;

import com.google.common.base.Ascii;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzti extends zzth {
    zzti() {
    }

    @Override // com.google.android.gms.internal.cast.zzth
    final int zza(int i, byte[] bArr, int i2, int i3) {
        int i4 = 0;
        while (i4 < i3 && bArr[i4] >= 0) {
            i4++;
        }
        if (i4 >= i3) {
            return 0;
        }
        while (i4 < i3) {
            int i5 = i4 + 1;
            byte b = bArr[i4];
            if (b < 0) {
                if (b < -32) {
                    if (i5 >= i3) {
                        return b;
                    }
                    if (b >= -62) {
                        i4 += 2;
                        if (bArr[i5] > -65) {
                        }
                    }
                    return -1;
                }
                if (b >= -16) {
                    if (i5 >= i3 - 2) {
                        return zztk.zza(bArr, i5, i3);
                    }
                    int i6 = i4 + 2;
                    byte b2 = bArr[i5];
                    if (b2 <= -65 && (((b << Ascii.FS) + (b2 + 112)) >> 30) == 0) {
                        int i7 = i4 + 3;
                        if (bArr[i6] <= -65) {
                            i4 += 4;
                            if (bArr[i7] > -65) {
                            }
                        }
                    }
                    return -1;
                }
                if (i5 >= i3 - 1) {
                    return zztk.zza(bArr, i5, i3);
                }
                int i8 = i4 + 2;
                byte b3 = bArr[i5];
                if (b3 <= -65 && ((b != -32 || b3 >= -96) && (b != -19 || b3 < -96))) {
                    i4 += 3;
                    if (bArr[i8] > -65) {
                    }
                }
                return -1;
            }
            i4 = i5;
        }
        return 0;
    }
}
