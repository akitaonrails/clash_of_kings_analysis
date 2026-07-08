package com.google.zxing.datamatrix.encoder;

import com.alibaba.fastjson.asm.Opcodes;
import com.facebook.internal.FacebookRequestErrorClassification;
import com.google.android.gms.cast.MediaError;
import com.parse.ParseException;
import com.sobot.web.utils.ZhiChiConstant;
import com.twitter.sdk.android.core.internal.TwitterApiConstants;
import com.vk.api.sdk.exceptions.VKApiCodes;

/* JADX INFO: loaded from: classes5.dex */
public final class ErrorCorrection {
    private static final int MODULO_VALUE = 301;
    private static final int[] FACTOR_SETS = {5, 7, 10, 11, 12, 14, 18, 20, 24, 28, 36, 42, 48, 56, 62, 68};
    private static final int[][] FACTORS = {new int[]{228, 48, 15, ParseException.INCORRECT_TYPE, 62}, new int[]{23, 68, 144, 134, 240, 92, 254}, new int[]{28, 24, Opcodes.INVOKEINTERFACE, Opcodes.IF_ACMPNE, 223, 248, ParseException.OBJECT_TOO_LARGE, 255, MediaError.DetailedErrorCode.SOURCE_BUFFER_FAILURE, 61}, new int[]{175, 138, 205, 12, ZhiChiConstant.SOBOT_PERMISSIONS_REQUEST_ACTIVITY_CODE, Opcodes.JSR, 39, 245, 60, 97, ParseException.CACHE_MISS}, new int[]{41, 153, Opcodes.IFLE, 91, 61, 42, ParseException.VALIDATION_ERROR, 213, 97, Opcodes.GETSTATIC, 100, 242}, new int[]{Opcodes.IFGE, 97, Opcodes.CHECKCAST, ParseException.UNSUPPORTED_SERVICE, 95, 9, Opcodes.IFGT, ParseException.OPERATION_FORBIDDEN, 138, 45, 18, 186, 83, Opcodes.INVOKEINTERFACE}, new int[]{83, 195, 100, 39, 188, 75, 66, 61, 241, 213, 109, VKApiCodes.CODE_INVALID_PHOTO_FORMAT, 94, 254, 225, 48, 90, 188}, new int[]{15, 195, 244, 9, 233, 71, Opcodes.JSR, 2, 188, 160, 153, Opcodes.I2B, VKApiCodes.CODE_ACCESS_POLLS_WITHOUT_VOTE, 79, 108, 82, 27, 174, 186, Opcodes.IRETURN}, new int[]{52, FacebookRequestErrorClassification.EC_INVALID_TOKEN, 88, 205, 109, 39, Opcodes.ARETURN, 21, 155, 197, ParseException.INVALID_LINKED_SESSION, 223, 155, 21, 5, Opcodes.IRETURN, 254, 124, 12, Opcodes.PUTFIELD, Opcodes.INVOKESTATIC, 96, 50, 193}, new int[]{211, 231, 43, 97, 71, 96, 103, 174, 37, Opcodes.DCMPL, 170, 53, 75, 34, 249, ParseException.INVALID_NESTED_KEY, 17, 138, MediaError.DetailedErrorCode.SOURCE_BUFFER_FAILURE, 213, ParseException.SCRIPT_ERROR, 136, ParseException.CACHE_MISS, Opcodes.DCMPL, 233, Opcodes.JSR, 93, 255}, new int[]{245, 127, 242, 218, 130, 250, Opcodes.IF_ICMPGE, Opcodes.PUTFIELD, 102, ParseException.CACHE_MISS, 84, Opcodes.PUTSTATIC, 220, ParseException.INVALID_LINKED_SESSION, 80, Opcodes.INVOKEVIRTUAL, 229, 18, 2, 4, 68, 33, 101, ParseException.DUPLICATE_VALUE, 95, ParseException.OPERATION_FORBIDDEN, ParseException.PUSH_MISCONFIGURED, 44, 175, Opcodes.INVOKESTATIC, 59, 25, 225, 98, 81, ParseException.INVALID_CHANNEL_NAME}, new int[]{77, 193, ParseException.DUPLICATE_VALUE, 31, 19, 38, 22, 153, 247, 105, ParseException.INVALID_FILE_NAME, 2, 245, 133, 242, 8, 175, 95, 100, 9, Opcodes.GOTO, 105, 214, ParseException.INCORRECT_TYPE, 57, ParseException.INVALID_NESTED_KEY, 21, 1, VKApiCodes.CODE_ACCESS_POLLS_WITHOUT_VOTE, 57, 54, 101, 248, 202, 69, 50, 150, Opcodes.RETURN, 226, 5, 9, 5}, new int[]{245, Opcodes.IINC, Opcodes.IRETURN, 223, 96, 32, 117, 22, 238, 133, 238, 231, 205, 188, 237, 87, 191, 106, 16, Opcodes.I2S, 118, 23, 37, 90, 170, 205, 131, 88, ParseException.CACHE_MISS, 100, 66, 138, 186, 240, 82, 44, Opcodes.ARETURN, 87, Opcodes.NEW, Opcodes.I2S, 160, 175, 69, 213, 92, VKApiCodes.CODE_ACCESS_POLLS_WITHOUT_VOTE, 225, 19}, new int[]{175, 9, 223, 238, 12, 17, 220, ParseException.ACCOUNT_ALREADY_LINKED, 100, 29, 175, 170, 230, Opcodes.CHECKCAST, 215, 235, 150, Opcodes.IF_ICMPEQ, 36, 223, 38, 200, Opcodes.IINC, 54, 228, Opcodes.I2C, 218, 234, 117, 203, 29, 232, 144, 238, 22, 150, 201, 117, 62, 207, Opcodes.IF_ICMPLE, 13, ParseException.DUPLICATE_VALUE, 245, 127, 67, 247, 28, 155, 43, 203, 107, 233, 53, 143, 46}, new int[]{242, 93, Opcodes.RET, 50, 144, 210, 39, 118, 202, 188, 201, 189, 143, 108, 196, 37, Opcodes.INVOKEINTERFACE, ParseException.INVALID_CHANNEL_NAME, 134, 230, 245, 63, 197, FacebookRequestErrorClassification.EC_INVALID_TOKEN, 250, 106, Opcodes.INVOKEINTERFACE, 221, 175, 64, 114, 71, Opcodes.IF_ICMPLT, 44, Opcodes.I2S, 6, 27, 218, 51, 63, 87, 10, 40, 130, 188, 17, Opcodes.IF_ICMPGT, 31, Opcodes.ARETURN, 170, 4, 107, 232, 7, 94, Opcodes.IF_ACMPNE, 224, 124, 86, 47, 11, 204}, new int[]{220, 228, 173, 89, ParseException.INVALID_LINKED_SESSION, Opcodes.FCMPL, Opcodes.IF_ICMPEQ, 56, 89, 33, Opcodes.I2S, 244, Opcodes.IFNE, 36, 73, 127, 213, 136, 248, Opcodes.GETFIELD, 234, 197, Opcodes.IFLE, Opcodes.RETURN, 68, ParseException.INVALID_FILE_NAME, 93, 213, 15, 160, 227, 236, 66, 139, 153, Opcodes.INVOKEINTERFACE, 202, Opcodes.GOTO, Opcodes.PUTSTATIC, 25, 220, 232, 96, 210, 231, 136, 223, TwitterApiConstants.Errors.GUEST_AUTH_ERROR_CODE, Opcodes.PUTFIELD, 241, 59, 52, Opcodes.IRETURN, 25, 49, 232, 211, 189, 64, 54, 108, 153, Opcodes.IINC, 63, 96, 103, 82, 186}};
    private static final int[] LOG = new int[256];
    private static final int[] ALOG = new int[255];

    static {
        int i = 1;
        for (int i2 = 0; i2 < 255; i2++) {
            ALOG[i2] = i;
            LOG[i] = i2;
            i <<= 1;
            if (i >= 256) {
                i ^= 301;
            }
        }
    }

    private ErrorCorrection() {
    }

    public static String encodeECC200(String str, SymbolInfo symbolInfo) {
        if (str.length() != symbolInfo.getDataCapacity()) {
            throw new IllegalArgumentException("The number of codewords does not match the selected symbol");
        }
        StringBuilder sb = new StringBuilder(symbolInfo.getDataCapacity() + symbolInfo.getErrorCodewords());
        sb.append(str);
        int interleavedBlockCount = symbolInfo.getInterleavedBlockCount();
        if (interleavedBlockCount == 1) {
            sb.append(createECCBlock(str, symbolInfo.getErrorCodewords()));
        } else {
            sb.setLength(sb.capacity());
            int[] iArr = new int[interleavedBlockCount];
            int[] iArr2 = new int[interleavedBlockCount];
            int[] iArr3 = new int[interleavedBlockCount];
            int i = 0;
            while (i < interleavedBlockCount) {
                int i2 = i + 1;
                iArr[i] = symbolInfo.getDataLengthForInterleavedBlock(i2);
                iArr2[i] = symbolInfo.getErrorLengthForInterleavedBlock(i2);
                iArr3[i] = 0;
                if (i > 0) {
                    iArr3[i] = iArr3[i - 1] + iArr[i];
                }
                i = i2;
            }
            for (int i3 = 0; i3 < interleavedBlockCount; i3++) {
                StringBuilder sb2 = new StringBuilder(iArr[i3]);
                for (int i4 = i3; i4 < symbolInfo.getDataCapacity(); i4 += interleavedBlockCount) {
                    sb2.append(str.charAt(i4));
                }
                String strCreateECCBlock = createECCBlock(sb2.toString(), iArr2[i3]);
                int i5 = i3;
                int i6 = 0;
                while (i5 < iArr2[i3] * interleavedBlockCount) {
                    sb.setCharAt(symbolInfo.getDataCapacity() + i5, strCreateECCBlock.charAt(i6));
                    i5 += interleavedBlockCount;
                    i6++;
                }
            }
        }
        return sb.toString();
    }

    private static String createECCBlock(CharSequence charSequence, int i) {
        return createECCBlock(charSequence, 0, charSequence.length(), i);
    }

    private static String createECCBlock(CharSequence charSequence, int i, int i2, int i3) {
        int i4;
        int i5;
        int i6 = 0;
        while (true) {
            int[] iArr = FACTOR_SETS;
            if (i6 >= iArr.length) {
                i6 = -1;
                break;
            }
            if (iArr[i6] == i3) {
                break;
            }
            i6++;
        }
        if (i6 < 0) {
            throw new IllegalArgumentException("Illegal number of error correction codewords specified: ".concat(String.valueOf(i3)));
        }
        int[] iArr2 = FACTORS[i6];
        char[] cArr = new char[i3];
        for (int i7 = 0; i7 < i3; i7++) {
            cArr[i7] = 0;
        }
        for (int i8 = i; i8 < i + i2; i8++) {
            int i9 = i3 - 1;
            int iCharAt = cArr[i9] ^ charSequence.charAt(i8);
            while (i9 > 0) {
                if (iCharAt != 0 && (i5 = iArr2[i9]) != 0) {
                    char c = cArr[i9 - 1];
                    int[] iArr3 = ALOG;
                    int[] iArr4 = LOG;
                    cArr[i9] = (char) (iArr3[(iArr4[iCharAt] + iArr4[i5]) % 255] ^ c);
                } else {
                    cArr[i9] = cArr[i9 - 1];
                }
                i9--;
            }
            if (iCharAt != 0 && (i4 = iArr2[0]) != 0) {
                int[] iArr5 = ALOG;
                int[] iArr6 = LOG;
                cArr[0] = (char) iArr5[(iArr6[iCharAt] + iArr6[i4]) % 255];
            } else {
                cArr[0] = 0;
            }
        }
        char[] cArr2 = new char[i3];
        for (int i10 = 0; i10 < i3; i10++) {
            cArr2[i10] = cArr[(i3 - i10) - 1];
        }
        return String.valueOf(cArr2);
    }
}
