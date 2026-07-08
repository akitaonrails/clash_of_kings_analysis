package org.jboss.netty.util.internal.jzlib;

import androidx.fragment.app.FragmentTransaction;
import androidx.mediarouter.media.MediaRouter;
import com.alibaba.fastjson.asm.Opcodes;
import com.facebook.internal.FacebookRequestErrorClassification;
import com.google.android.gms.cast.MediaError;
import com.parse.ParseException;
import com.sobot.web.utils.ZhiChiConstant;
import com.twitter.sdk.android.core.internal.TwitterApiConstants;
import com.vk.api.sdk.exceptions.VKApiCodes;

/* JADX INFO: loaded from: classes7.dex */
final class InfTree {
    static final int BMAX = 15;
    static final int fixed_bd = 5;
    static final int fixed_bl = 9;
    private int[] c;
    private int[] hn;
    private int[] r;
    private int[] u;
    private int[] v;
    private int[] x;
    static final int[] fixed_tl = {96, 7, 256, 0, 8, 80, 0, 8, 16, 84, 8, ParseException.PUSH_MISCONFIGURED, 82, 7, 31, 0, 8, ParseException.INVALID_CHANNEL_NAME, 0, 8, 48, 0, 9, Opcodes.CHECKCAST, 80, 7, 10, 0, 8, 96, 0, 8, 32, 0, 9, 160, 0, 8, 0, 0, 8, 128, 0, 8, 64, 0, 9, 224, 80, 7, 6, 0, 8, 88, 0, 8, 24, 0, 9, 144, 83, 7, 59, 0, 8, ParseException.CACHE_MISS, 0, 8, 56, 0, 9, ParseException.ACCOUNT_ALREADY_LINKED, 81, 7, 17, 0, 8, 104, 0, 8, 40, 0, 9, Opcodes.ARETURN, 0, 8, 8, 0, 8, 136, 0, 8, 72, 0, 9, 240, 80, 7, 4, 0, 8, 84, 0, 8, 20, 85, 8, 227, 83, 7, 43, 0, 8, ParseException.OBJECT_TOO_LARGE, 0, 8, 52, 0, 9, 200, 81, 7, 13, 0, 8, 100, 0, 8, 36, 0, 9, Opcodes.JSR, 0, 8, 4, 0, 8, Opcodes.IINC, 0, 8, 68, 0, 9, 232, 80, 7, 8, 0, 8, 92, 0, 8, 28, 0, 9, Opcodes.DCMPG, 84, 7, 83, 0, 8, 124, 0, 8, 60, 0, 9, 216, 82, 7, 23, 0, 8, 108, 0, 8, 44, 0, 9, Opcodes.INVOKESTATIC, 0, 8, 12, 0, 8, 140, 0, 8, 76, 0, 9, 248, 80, 7, 3, 0, 8, 82, 0, 8, 18, 85, 8, Opcodes.IF_ICMPGT, 83, 7, 35, 0, 8, 114, 0, 8, 50, 0, 9, 196, 81, 7, 11, 0, 8, 98, 0, 8, 34, 0, 9, Opcodes.IF_ICMPLE, 0, 8, 2, 0, 8, 130, 0, 8, 66, 0, 9, 228, 80, 7, 7, 0, 8, 90, 0, 8, 26, 0, 9, Opcodes.LCMP, 84, 7, 67, 0, 8, ParseException.INVALID_FILE_NAME, 0, 8, 58, 0, 9, VKApiCodes.CODE_ERROR_WALL_ACCESS_REPLIES, 82, 7, 19, 0, 8, 106, 0, 8, 42, 0, 9, Opcodes.GETFIELD, 0, 8, 10, 0, 8, 138, 0, 8, 74, 0, 9, 244, 80, 7, 5, 0, 8, 86, 0, 8, 22, Opcodes.CHECKCAST, 8, 0, 83, 7, 51, 0, 8, 118, 0, 8, 54, 0, 9, 204, 81, 7, 15, 0, 8, 102, 0, 8, 38, 0, 9, Opcodes.IRETURN, 0, 8, 6, 0, 8, 134, 0, 8, 70, 0, 9, 236, 80, 7, 9, 0, 8, 94, 0, 8, 30, 0, 9, Opcodes.IFGE, 84, 7, 99, 0, 8, 126, 0, 8, 62, 0, 9, 220, 82, 7, 27, 0, 8, MediaError.DetailedErrorCode.SOURCE_BUFFER_FAILURE, 0, 8, 46, 0, 9, 188, 0, 8, 14, 0, 8, ParseException.VALIDATION_ERROR, 0, 8, 78, 0, 9, ParseException.UNSUPPORTED_SERVICE, 96, 7, 256, 0, 8, 81, 0, 8, 17, 85, 8, 131, 82, 7, 31, 0, 8, VKApiCodes.CODE_INVALID_USER_IDENTIFIER, 0, 8, 49, 0, 9, ZhiChiConstant.SOBOT_PERMISSIONS_REQUEST_ACTIVITY_CODE, 80, 7, 10, 0, 8, 97, 0, 8, 33, 0, 9, Opcodes.IF_ICMPGE, 0, 8, 1, 0, 8, VKApiCodes.CODE_INVALID_PHOTO_FORMAT, 0, 8, 65, 0, 9, 226, 80, 7, 6, 0, 8, 89, 0, 8, 25, 0, 9, Opcodes.I2C, 83, 7, 59, 0, 8, ParseException.INVALID_NESTED_KEY, 0, 8, 57, 0, 9, 210, 81, 7, 17, 0, 8, 105, 0, 8, 41, 0, 9, Opcodes.GETSTATIC, 0, 8, 9, 0, 8, ParseException.DUPLICATE_VALUE, 0, 8, 73, 0, 9, 242, 80, 7, 4, 0, 8, 85, 0, 8, 21, 80, 8, MediaRouter.GlobalMediaRouter.CallbackHandler.MSG_ROUTE_REMOVED, 83, 7, 43, 0, 8, 117, 0, 8, 53, 0, 9, 202, 81, 7, 13, 0, 8, 101, 0, 8, 37, 0, 9, 170, 0, 8, 5, 0, 8, 133, 0, 8, 69, 0, 9, 234, 80, 7, 8, 0, 8, 93, 0, 8, 29, 0, 9, Opcodes.IFNE, 84, 7, 83, 0, 8, ParseException.INVALID_EMAIL_ADDRESS, 0, 8, 61, 0, 9, 218, 82, 7, 23, 0, 8, 109, 0, 8, 45, 0, 9, 186, 0, 8, 13, 0, 8, ParseException.SCRIPT_ERROR, 0, 8, 77, 0, 9, 250, 80, 7, 3, 0, 8, 83, 0, 8, 19, 85, 8, 195, 83, 7, 35, 0, 8, ParseException.PUSH_MISCONFIGURED, 0, 8, 51, 0, 9, Opcodes.IFNULL, 81, 7, 11, 0, 8, 99, 0, 8, 35, 0, 9, Opcodes.IF_ACMPNE, 0, 8, 3, 0, 8, 131, 0, 8, 67, 0, 9, 230, 80, 7, 7, 0, 8, 91, 0, 8, 27, 0, 9, 150, 84, 7, 67, 0, 8, ParseException.INVALID_ACL, 0, 8, 59, 0, 9, 214, 82, 7, 19, 0, 8, 107, 0, 8, 43, 0, 9, Opcodes.INVOKEVIRTUAL, 0, 8, 11, 0, 8, 139, 0, 8, 75, 0, 9, 246, 80, 7, 5, 0, 8, 87, 0, 8, 23, Opcodes.CHECKCAST, 8, 0, 83, 7, 51, 0, 8, ParseException.OPERATION_FORBIDDEN, 0, 8, 55, 0, 9, 206, 81, 7, 15, 0, 8, 103, 0, 8, 39, 0, 9, 174, 0, 8, 7, 0, 8, 135, 0, 8, 71, 0, 9, 238, 80, 7, 9, 0, 8, 95, 0, 8, 31, 0, 9, Opcodes.IFLE, 84, 7, 99, 0, 8, 127, 0, 8, 63, 0, 9, 222, 82, 7, 27, 0, 8, ParseException.INCORRECT_TYPE, 0, 8, 47, 0, 9, FacebookRequestErrorClassification.EC_INVALID_TOKEN, 0, 8, 15, 0, 8, 143, 0, 8, 79, 0, 9, 254, 96, 7, 256, 0, 8, 80, 0, 8, 16, 84, 8, ParseException.PUSH_MISCONFIGURED, 82, 7, 31, 0, 8, ParseException.INVALID_CHANNEL_NAME, 0, 8, 48, 0, 9, 193, 80, 7, 10, 0, 8, 96, 0, 8, 32, 0, 9, Opcodes.IF_ICMPLT, 0, 8, 0, 0, 8, 128, 0, 8, 64, 0, 9, 225, 80, 7, 6, 0, 8, 88, 0, 8, 24, 0, 9, Opcodes.I2B, 83, 7, 59, 0, 8, ParseException.CACHE_MISS, 0, 8, 56, 0, 9, ParseException.INVALID_SESSION_TOKEN, 81, 7, 17, 0, 8, 104, 0, 8, 40, 0, 9, Opcodes.RETURN, 0, 8, 8, 0, 8, 136, 0, 8, 72, 0, 9, 241, 80, 7, 4, 0, 8, 84, 0, 8, 20, 85, 8, 227, 83, 7, 43, 0, 8, ParseException.OBJECT_TOO_LARGE, 0, 8, 52, 0, 9, 201, 81, 7, 13, 0, 8, 100, 0, 8, 36, 0, 9, Opcodes.RET, 0, 8, 4, 0, 8, Opcodes.IINC, 0, 8, 68, 0, 9, 233, 80, 7, 8, 0, 8, 92, 0, 8, 28, 0, 9, 153, 84, 7, 83, 0, 8, 124, 0, 8, 60, 0, 9, 217, 82, 7, 23, 0, 8, 108, 0, 8, 44, 0, 9, Opcodes.INVOKEINTERFACE, 0, 8, 12, 0, 8, 140, 0, 8, 76, 0, 9, 249, 80, 7, 3, 0, 8, 82, 0, 8, 18, 85, 8, Opcodes.IF_ICMPGT, 83, 7, 35, 0, 8, 114, 0, 8, 50, 0, 9, 197, 81, 7, 11, 0, 8, 98, 0, 8, 34, 0, 9, Opcodes.IF_ACMPEQ, 0, 8, 2, 0, 
    8, 130, 0, 8, 66, 0, 9, 229, 80, 7, 7, 0, 8, 90, 0, 8, 26, 0, 9, Opcodes.FCMPL, 84, 7, 67, 0, 8, ParseException.INVALID_FILE_NAME, 0, 8, 58, 0, 9, 213, 82, 7, 19, 0, 8, 106, 0, 8, 42, 0, 9, Opcodes.PUTFIELD, 0, 8, 10, 0, 8, 138, 0, 8, 74, 0, 9, 245, 80, 7, 5, 0, 8, 86, 0, 8, 22, Opcodes.CHECKCAST, 8, 0, 83, 7, 51, 0, 8, 118, 0, 8, 54, 0, 9, 205, 81, 7, 15, 0, 8, 102, 0, 8, 38, 0, 9, 173, 0, 8, 6, 0, 8, 134, 0, 8, 70, 0, 9, 237, 80, 7, 9, 0, 8, 94, 0, 8, 30, 0, 9, Opcodes.IFGT, 84, 7, 99, 0, 8, 126, 0, 8, 62, 0, 9, 221, 82, 7, 27, 0, 8, MediaError.DetailedErrorCode.SOURCE_BUFFER_FAILURE, 0, 8, 46, 0, 9, 189, 0, 8, 14, 0, 8, ParseException.VALIDATION_ERROR, 0, 8, 78, 0, 9, VKApiCodes.CODE_ACCESS_POLLS_WITHOUT_VOTE, 96, 7, 256, 0, 8, 81, 0, 8, 17, 85, 8, 131, 82, 7, 31, 0, 8, VKApiCodes.CODE_INVALID_USER_IDENTIFIER, 0, 8, 49, 0, 9, 195, 80, 7, 10, 0, 8, 97, 0, 8, 33, 0, 9, Opcodes.IF_ICMPGT, 0, 8, 1, 0, 8, VKApiCodes.CODE_INVALID_PHOTO_FORMAT, 0, 8, 65, 0, 9, 227, 80, 7, 6, 0, 8, 89, 0, 8, 25, 0, 9, Opcodes.I2S, 83, 7, 59, 0, 8, ParseException.INVALID_NESTED_KEY, 0, 8, 57, 0, 9, 211, 81, 7, 17, 0, 8, 105, 0, 8, 41, 0, 9, Opcodes.PUTSTATIC, 0, 8, 9, 0, 8, ParseException.DUPLICATE_VALUE, 0, 8, 73, 0, 9, 243, 80, 7, 4, 0, 8, 85, 0, 8, 21, 80, 8, MediaRouter.GlobalMediaRouter.CallbackHandler.MSG_ROUTE_REMOVED, 83, 7, 43, 0, 8, 117, 0, 8, 53, 0, 9, 203, 81, 7, 13, 0, 8, 101, 0, 8, 37, 0, 9, 171, 0, 8, 5, 0, 8, 133, 0, 8, 69, 0, 9, 235, 80, 7, 8, 0, 8, 93, 0, 8, 29, 0, 9, 155, 84, 7, 83, 0, 8, ParseException.INVALID_EMAIL_ADDRESS, 0, 8, 61, 0, 9, 219, 82, 7, 23, 0, 8, 109, 0, 8, 45, 0, 9, Opcodes.NEW, 0, 8, 13, 0, 8, ParseException.SCRIPT_ERROR, 0, 8, 77, 0, 9, ParseException.INVALID_LINKED_SESSION, 80, 7, 3, 0, 8, 83, 0, 8, 19, 85, 8, 195, 83, 7, 35, 0, 8, ParseException.PUSH_MISCONFIGURED, 0, 8, 51, 0, 9, Opcodes.IFNONNULL, 81, 7, 11, 0, 8, 99, 0, 8, 35, 0, 9, Opcodes.GOTO, 0, 8, 3, 0, 8, 131, 0, 8, 67, 0, 9, 231, 80, 7, 7, 0, 8, 91, 0, 8, 27, 0, 9, Opcodes.DCMPL, 84, 7, 67, 0, 8, ParseException.INVALID_ACL, 0, 8, 59, 0, 9, 215, 82, 7, 19, 0, 8, 107, 0, 8, 43, 0, 9, Opcodes.INVOKESPECIAL, 0, 8, 11, 0, 8, 139, 0, 8, 75, 0, 9, 247, 80, 7, 5, 0, 8, 87, 0, 8, 23, Opcodes.CHECKCAST, 8, 0, 83, 7, 51, 0, 8, ParseException.OPERATION_FORBIDDEN, 0, 8, 55, 0, 9, 207, 81, 7, 15, 0, 8, 103, 0, 8, 39, 0, 9, 175, 0, 8, 7, 0, 8, 135, 0, 8, 71, 0, 9, TwitterApiConstants.Errors.GUEST_AUTH_ERROR_CODE, 80, 7, 9, 0, 8, 95, 0, 8, 31, 0, 9, Opcodes.IF_ICMPEQ, 84, 7, 99, 0, 8, 127, 0, 8, 63, 0, 9, 223, 82, 7, 27, 0, 8, ParseException.INCORRECT_TYPE, 0, 8, 47, 0, 9, 191, 0, 8, 15, 0, 8, 143, 0, 8, 79, 0, 9, 255};
    static final int[] fixed_td = {80, 5, 1, 87, 5, 257, 83, 5, 17, 91, 5, FragmentTransaction.TRANSIT_FRAGMENT_OPEN, 81, 5, 5, 89, 5, 1025, 85, 5, 65, 93, 5, 16385, 80, 5, 3, 88, 5, 513, 84, 5, 33, 92, 5, 8193, 82, 5, 9, 90, 5, 2049, 86, 5, VKApiCodes.CODE_INVALID_PHOTO_FORMAT, Opcodes.CHECKCAST, 5, 24577, 80, 5, 2, 87, 5, 385, 83, 5, 25, 91, 5, 6145, 81, 5, 7, 89, 5, 1537, 85, 5, 97, 93, 5, 24577, 80, 5, 4, 88, 5, 769, 84, 5, 49, 92, 5, 12289, 82, 5, 13, 90, 5, 3073, 86, 5, 193, Opcodes.CHECKCAST, 5, 24577};
    static final int[] cplens = {3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, ParseException.PUSH_MISCONFIGURED, 131, Opcodes.IF_ICMPGT, 195, 227, MediaRouter.GlobalMediaRouter.CallbackHandler.MSG_ROUTE_REMOVED, 0, 0};
    static final int[] cplext = {0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0, ParseException.INVALID_CHANNEL_NAME, ParseException.INVALID_CHANNEL_NAME};
    static final int[] cpdist = {1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, VKApiCodes.CODE_INVALID_PHOTO_FORMAT, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, FragmentTransaction.TRANSIT_FRAGMENT_OPEN, 6145, 8193, 12289, 16385, 24577};
    static final int[] cpdext = {0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13};

    InfTree() {
    }

    /* JADX WARN: Code restructure failed: missing block: B:101:0x01c1, code lost:
    
        if ((((1 << r1) - 1) & r2) == r22.x[r8]) goto L133;
     */
    /* JADX WARN: Code restructure failed: missing block: B:102:0x01c3, code lost:
    
        r8 = r8 - 1;
        r1 = r1 - r11;
     */
    /* JADX WARN: Code restructure failed: missing block: B:104:0x01d6, code lost:
    
        r7 = r7 + 1;
        r6 = r6;
        r2 = r26;
     */
    /* JADX WARN: Code restructure failed: missing block: B:80:0x0140, code lost:
    
        r21 = r9;
        r4 = r22.r;
        r9 = r7 - r1;
        r4[1] = (byte) r9;
     */
    /* JADX WARN: Code restructure failed: missing block: B:81:0x014c, code lost:
    
        if (r13 < r5) goto L84;
     */
    /* JADX WARN: Code restructure failed: missing block: B:82:0x014e, code lost:
    
        r4[0] = 192;
     */
    /* JADX WARN: Code restructure failed: missing block: B:83:0x0152, code lost:
    
        r4 = 1;
     */
    /* JADX WARN: Code restructure failed: missing block: B:84:0x0156, code lost:
    
        r10 = r33[r13];
     */
    /* JADX WARN: Code restructure failed: missing block: B:85:0x0158, code lost:
    
        if (r10 >= r2) goto L91;
     */
    /* JADX WARN: Code restructure failed: missing block: B:87:0x015c, code lost:
    
        if (r10 >= 256) goto L89;
     */
    /* JADX WARN: Code restructure failed: missing block: B:88:0x015e, code lost:
    
        r10 = 0;
     */
    /* JADX WARN: Code restructure failed: missing block: B:89:0x0160, code lost:
    
        r10 = 96;
     */
    /* JADX WARN: Code restructure failed: missing block: B:90:0x0162, code lost:
    
        r4[0] = (byte) r10;
        r4[2] = r33[r13];
        r13 = r13 + 1;
     */
    /* JADX WARN: Code restructure failed: missing block: B:91:0x0170, code lost:
    
        r4[0] = (byte) (r28[r10 - r2] + 80);
        r4[2] = r27[r33[r13] - r2];
        r13 = r13 + 1;
        r4 = 1;
     */
    /* JADX WARN: Code restructure failed: missing block: B:92:0x0185, code lost:
    
        r9 = r4 << r9;
        r4 = r6 >>> r1;
        r10 = r20;
     */
    /* JADX WARN: Code restructure failed: missing block: B:93:0x018b, code lost:
    
        if (r4 >= r10) goto L131;
     */
    /* JADX WARN: Code restructure failed: missing block: B:94:0x018d, code lost:
    
        java.lang.System.arraycopy(r22.r, 0, r31, (r15 + r4) * 3, 3);
        r4 = r4 + r9;
        r5 = r5;
        r6 = r6;
     */
    /* JADX WARN: Code restructure failed: missing block: B:95:0x01a4, code lost:
    
        r23 = r5;
        r2 = 1 << (r7 - 1);
        r5 = r6;
     */
    /* JADX WARN: Code restructure failed: missing block: B:97:0x01b2, code lost:
    
        if ((r5 & r2) == 0) goto L132;
     */
    /* JADX WARN: Code restructure failed: missing block: B:98:0x01b4, code lost:
    
        r5 = r5 ^ r2;
        r2 = r2 >>> 1;
     */
    /* JADX WARN: Code restructure failed: missing block: B:99:0x01b8, code lost:
    
        r2 = r2 ^ r5;
     */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private int huft_build(int[] r23, int r24, int r25, int r26, int[] r27, int[] r28, int[] r29, int[] r30, int[] r31, int[] r32, int[] r33) {
        /*
            Method dump skipped, instruction units count: 520
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: org.jboss.netty.util.internal.jzlib.InfTree.huft_build(int[], int, int, int, int[], int[], int[], int[], int[], int[], int[]):int");
    }

    int inflate_trees_bits(int[] iArr, int[] iArr2, int[] iArr3, int[] iArr4, ZStream zStream) {
        initWorkArea(19);
        int[] iArr5 = this.hn;
        iArr5[0] = 0;
        int iHuft_build = huft_build(iArr, 0, 19, 19, null, null, iArr3, iArr2, iArr4, iArr5, this.v);
        if (iHuft_build == -3) {
            zStream.msg = "oversubscribed dynamic bit lengths tree";
            return iHuft_build;
        }
        if (iHuft_build != -5 && iArr2[0] != 0) {
            return iHuft_build;
        }
        zStream.msg = "incomplete dynamic bit lengths tree";
        return -3;
    }

    int inflate_trees_dynamic(int i, int i2, int[] iArr, int[] iArr2, int[] iArr3, int[] iArr4, int[] iArr5, int[] iArr6, ZStream zStream) {
        initWorkArea(288);
        int[] iArr7 = this.hn;
        iArr7[0] = 0;
        int iHuft_build = huft_build(iArr, 0, i, 257, cplens, cplext, iArr4, iArr2, iArr6, iArr7, this.v);
        if (iHuft_build != 0 || iArr2[0] == 0) {
            if (iHuft_build == -3) {
                zStream.msg = "oversubscribed literal/length tree";
                return iHuft_build;
            }
            if (iHuft_build == -4) {
                return iHuft_build;
            }
            zStream.msg = "incomplete literal/length tree";
            return -3;
        }
        initWorkArea(288);
        int iHuft_build2 = huft_build(iArr, i, i2, 0, cpdist, cpdext, iArr5, iArr3, iArr6, this.hn, this.v);
        if (iHuft_build2 == 0 && (iArr3[0] != 0 || i <= 257)) {
            return 0;
        }
        if (iHuft_build2 == -3) {
            zStream.msg = "oversubscribed distance tree";
            return iHuft_build2;
        }
        if (iHuft_build2 == -5) {
            zStream.msg = "incomplete distance tree";
        } else {
            if (iHuft_build2 == -4) {
                return iHuft_build2;
            }
            zStream.msg = "empty distance tree with lengths";
        }
        return -3;
    }

    static int inflate_trees_fixed(int[] iArr, int[] iArr2, int[][] iArr3, int[][] iArr4) {
        iArr[0] = 9;
        iArr2[0] = 5;
        iArr3[0] = fixed_tl;
        iArr4[0] = fixed_td;
        return 0;
    }

    private void initWorkArea(int i) {
        if (this.hn == null) {
            this.hn = new int[1];
            this.v = new int[i];
            this.c = new int[16];
            this.r = new int[3];
            this.u = new int[15];
            this.x = new int[16];
            return;
        }
        if (this.v.length < i) {
            this.v = new int[i];
        } else {
            for (int i2 = 0; i2 < i; i2++) {
                this.v[i2] = 0;
            }
        }
        for (int i3 = 0; i3 < 16; i3++) {
            this.c[i3] = 0;
        }
        for (int i4 = 0; i4 < 3; i4++) {
            this.r[i4] = 0;
        }
        System.arraycopy(this.c, 0, this.u, 0, 15);
        System.arraycopy(this.c, 0, this.x, 0, 16);
    }
}
