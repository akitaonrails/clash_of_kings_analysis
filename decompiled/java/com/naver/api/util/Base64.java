package com.naver.api.util;

import okio.Utf8;
import org.apache.commons.io.IOUtils;

/* JADX INFO: loaded from: classes5.dex */
public class Base64 {
    private static final char[] INT_TO_BASE64 = {'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z', 'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z', '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '+', IOUtils.DIR_SEPARATOR_UNIX};

    public static String encodeBase64(byte[] bArr) {
        int length = bArr.length;
        int i = length / 3;
        int i2 = length - (i * 3);
        StringBuffer stringBuffer = new StringBuffer(((length + 2) / 3) * 4);
        char[] cArr = INT_TO_BASE64;
        int i3 = 0;
        for (int i4 = 0; i4 < i; i4++) {
            int i5 = bArr[i3] & 255;
            int i6 = i3 + 2;
            int i7 = bArr[i3 + 1] & 255;
            i3 += 3;
            byte b = bArr[i6];
            stringBuffer.append(cArr[i5 >> 2]);
            stringBuffer.append(cArr[((i5 << 4) & 63) | (i7 >> 4)]);
            stringBuffer.append(cArr[((i7 << 2) & 63) | ((b & 255) >> 6)]);
            stringBuffer.append(cArr[b & Utf8.REPLACEMENT_BYTE]);
        }
        if (i2 != 0) {
            int i8 = i3 + 1;
            int i9 = bArr[i3] & 255;
            stringBuffer.append(cArr[i9 >> 2]);
            if (i2 == 1) {
                stringBuffer.append(cArr[(i9 << 4) & 63]);
                stringBuffer.append("==");
            } else {
                int i10 = bArr[i8] & 255;
                stringBuffer.append(cArr[((i9 << 4) & 63) | (i10 >> 4)]);
                stringBuffer.append(cArr[(i10 << 2) & 63]);
                stringBuffer.append('=');
            }
        }
        return stringBuffer.toString();
    }
}
