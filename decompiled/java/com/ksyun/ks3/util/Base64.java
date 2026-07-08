package com.ksyun.ks3.util;

import com.google.common.base.Ascii;
import okio.Utf8;

/* JADX INFO: loaded from: classes5.dex */
public final class Base64 {
    private static final char[] ENCODE_MAP = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_".toCharArray();
    private static final byte[] DECODE_MAP = new byte[128];

    static {
        for (byte b = 0; b < 64; b = (byte) (b + 1)) {
            DECODE_MAP[ENCODE_MAP[b]] = b;
        }
        byte[] bArr = DECODE_MAP;
        bArr[43] = 62;
        bArr[47] = Utf8.REPLACEMENT_BYTE;
    }

    public static byte[] decode(String str) {
        byte[] bArr = new byte[decodeLength(str)];
        decode(str, bArr, 0);
        return bArr;
    }

    /*  JADX ERROR: JadxRuntimeException in pass: SimplifyVisitor
        jadx.core.utils.exceptions.JadxRuntimeException: Can't remove SSA var: r6v4 int, still in use, count: 2, list:
          (r6v4 int) from 0x003c: IF  (r6v4 int) < (wrap:int:0x003b: ARRAY_LENGTH (r10v0 byte[]) A[WRAPPED] (LINE:32))  -> B:16:0x003e A[HIDDEN] (LINE:32)
          (r6v4 int) from 0x0045: APUT 
          (r10v0 byte[] A[IMMUTABLE_TYPE])
          (r6v4 int)
          (wrap:byte:0x0044: CAST (byte) (wrap:int:0x0042: ARITH (wrap:byte:0x0040: AGET 
          (r4v7 byte[] A[IMMUTABLE_TYPE])
          (wrap:byte:0x003e: AGET (r0v0 byte[] A[IMMUTABLE_TYPE]), (r1v1 int) A[WRAPPED] (LINE:33))
         A[WRAPPED] (LINE:33)) << (4 byte) A[WRAPPED] (LINE:33)))
         (LINE:33)
        	at jadx.core.utils.InsnRemover.removeSsaVar(InsnRemover.java:162)
        	at jadx.core.utils.InsnRemover.unbindResult(InsnRemover.java:127)
        	at jadx.core.utils.InsnRemover.unbindInsn(InsnRemover.java:91)
        	at jadx.core.utils.InsnRemover.unbindArgUsage(InsnRemover.java:174)
        	at jadx.core.utils.InsnRemover.unbindAllArgs(InsnRemover.java:106)
        	at jadx.core.utils.InsnRemover.unbindInsn(InsnRemover.java:90)
        	at jadx.core.utils.InsnRemover.unbindArgUsage(InsnRemover.java:174)
        	at jadx.core.dex.instructions.args.InsnArg.wrapInstruction(InsnArg.java:141)
        	at jadx.core.dex.visitors.SimplifyVisitor.simplifyArgs(SimplifyVisitor.java:116)
        	at jadx.core.dex.visitors.SimplifyVisitor.simplifyInsn(SimplifyVisitor.java:132)
        	at jadx.core.dex.visitors.SimplifyVisitor.simplifyBlock(SimplifyVisitor.java:86)
        	at jadx.core.dex.visitors.SimplifyVisitor.visit(SimplifyVisitor.java:71)
        */
    public static int decode(java.lang.String r9, byte[] r10, int r11) {
        /*
            byte[] r0 = r9.getBytes()
            r1 = 0
            r2 = 0
        L6:
            int r3 = r0.length
            if (r1 < r3) goto Le
            int r9 = decodeLength(r9)
            return r9
        Le:
            int r3 = r1 % 4
            r4 = 2
            if (r3 != 0) goto L22
            int r3 = r11 + r1
            int r3 = r3 - r2
            byte[] r5 = com.ksyun.ks3.util.Base64.DECODE_MAP
            r6 = r0[r1]
            r5 = r5[r6]
            int r4 = r5 << 2
            byte r4 = (byte) r4
            r10[r3] = r4
            goto L85
        L22:
            r5 = 1
            if (r3 != r5) goto L48
            int r6 = r11 + r1
            int r6 = r6 - r2
            int r7 = r6 + (-1)
            int r8 = r10.length
            if (r7 >= r8) goto L48
            r3 = r10[r7]
            byte[] r4 = com.ksyun.ks3.util.Base64.DECODE_MAP
            r5 = r0[r1]
            r5 = r4[r5]
            int r5 = r5 >> 4
            r3 = r3 | r5
            byte r3 = (byte) r3
            r10[r7] = r3
            int r3 = r10.length
            if (r6 >= r3) goto L85
            r3 = r0[r1]
            r3 = r4[r3]
            int r3 = r3 << 4
            byte r3 = (byte) r3
            r10[r6] = r3
            goto L85
        L48:
            if (r3 != r4) goto L6d
            int r6 = r11 + r1
            int r6 = r6 - r2
            int r7 = r6 + (-1)
            int r8 = r10.length
            if (r7 >= r8) goto L6d
            r3 = r10[r7]
            byte[] r5 = com.ksyun.ks3.util.Base64.DECODE_MAP
            r8 = r0[r1]
            r8 = r5[r8]
            int r4 = r8 >>> 2
            r3 = r3 | r4
            byte r3 = (byte) r3
            r10[r7] = r3
            int r3 = r10.length
            if (r6 >= r3) goto L85
            r3 = r0[r1]
            r3 = r5[r3]
            int r3 = r3 << 6
            byte r3 = (byte) r3
            r10[r6] = r3
            goto L85
        L6d:
            r4 = 3
            if (r3 != r4) goto L85
            int r3 = r11 + r1
            int r3 = r3 - r2
            int r3 = r3 - r5
            int r4 = r10.length
            if (r3 >= r4) goto L85
            r4 = r10[r3]
            byte[] r5 = com.ksyun.ks3.util.Base64.DECODE_MAP
            r6 = r0[r1]
            r5 = r5[r6]
            r4 = r4 | r5
            byte r4 = (byte) r4
            r10[r3] = r4
            int r2 = r2 + 1
        L85:
            int r1 = r1 + 1
            goto L6
        */
        throw new UnsupportedOperationException("Method not decompiled: com.ksyun.ks3.util.Base64.decode(java.lang.String, byte[], int):int");
    }

    public static int decodeLength(String str) {
        int length = str.length();
        if (length == 0) {
            return 0;
        }
        int i = length - 2;
        if (str.charAt(i) == '=') {
            return (i * 3) / 4;
        }
        int i2 = length - 1;
        if (str.charAt(i2) == '=') {
            return (i2 * 3) / 4;
        }
        return (length * 3) / 4;
    }

    public static String encode(byte[] bArr) {
        return encode(bArr, 0, bArr.length);
    }

    public static String encode(byte[] bArr, int i, int i2) {
        int i3;
        int i4;
        int i5;
        StringBuilder sb = new StringBuilder(i2 * 3);
        int i6 = i;
        while (true) {
            int i7 = i + i2;
            if (i6 < i7) {
                byte b = bArr[i6];
                int i8 = (b & 252) >> 2;
                int i9 = (b & 3) << 4;
                int i10 = i6 + 1;
                int i11 = 0;
                if (i10 < i7) {
                    byte b2 = bArr[i10];
                    i4 = (b2 & 240) >> 4;
                    i3 = (b2 & Ascii.SI) << 2;
                } else {
                    i3 = 0;
                    i4 = 0;
                }
                int i12 = i6 + 2;
                if (i12 < i7) {
                    byte b3 = bArr[i12];
                    i5 = b3 & Utf8.REPLACEMENT_BYTE;
                    i11 = (b3 & 192) >> 6;
                } else {
                    i5 = 0;
                }
                if (i12 < i7) {
                    char[] cArr = ENCODE_MAP;
                    sb.append(cArr[i8]);
                    sb.append(cArr[i9 | i4]);
                    sb.append(cArr[i3 | i11]);
                    sb.append(cArr[i5]);
                } else if (i10 < i7) {
                    char[] cArr2 = ENCODE_MAP;
                    sb.append(cArr2[i8]);
                    sb.append(cArr2[i9 | i4]);
                    sb.append(cArr2[i3]);
                    sb.append('=');
                } else {
                    char[] cArr3 = ENCODE_MAP;
                    sb.append(cArr3[i8]);
                    sb.append(cArr3[i9 | i4]);
                    sb.append("==");
                }
                i6 += 3;
            } else {
                return sb.toString();
            }
        }
    }

    private Base64() {
    }
}
