package com.google.zxing.pdf417.encoder;

import androidx.core.app.FrameMetricsAggregator;
import androidx.mediarouter.media.MediaRouter;
import com.alibaba.fastjson.asm.Opcodes;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.facebook.internal.FacebookRequestErrorClassification;
import com.google.android.gms.cast.MediaError;
import com.google.android.gms.identity.intents.AddressConstants;
import com.google.firebase.database.core.ValidationPath;
import com.google.zxing.WriterException;
import com.google.zxing.pdf417.PDF417Common;
import com.naver.glink.android.sdk.ui.b.a;
import com.parse.ParseException;
import com.sobot.web.utils.ZhiChiConstant;
import com.vk.api.sdk.exceptions.VKApiCodes;
import okhttp3.internal.http.StatusLine;
import org.apache.http.HttpStatus;

/* JADX INFO: loaded from: classes5.dex */
final class PDF417ErrorCorrection {
    private static final int[][] EC_COEFFICIENTS = {new int[]{27, 917}, new int[]{522, 568, 723, 809}, new int[]{237, StatusLine.HTTP_PERM_REDIRECT, 436, 284, 646, 653, 428, 379}, new int[]{274, 562, 232, 755, 599, 524, VKApiCodes.CODE_ERROR_VIDEO_COMMENTS_CLOSED, Opcodes.IINC, 295, ParseException.OBJECT_TOO_LARGE, 442, 428, 295, 42, Opcodes.ARETURN, 65}, new int[]{361, 575, 922, 525, Opcodes.ARETURN, 586, 640, MediaError.DetailedErrorCode.DASH_NETWORK, 536, 742, 677, 742, 687, 284, 193, 517, BaseQuickAdapter.HEADER_VIEW, 494, 263, Opcodes.I2S, 593, VKApiCodes.CODE_VIDEO_ALREADY_ADDED, 571, 320, 803, 133, 231, 390, 685, 330, 63, 410}, new int[]{539, 422, 6, 93, 862, 771, 453, 106, 610, 287, 107, HttpStatus.SC_HTTP_VERSION_NOT_SUPPORTED, 733, 877, 381, 612, 723, 476, 462, Opcodes.IRETURN, 430, 609, 858, 822, 543, 376, FrameMetricsAggregator.EVERY_DURATION, 400, 672, 762, 283, Opcodes.INVOKESTATIC, 440, 35, 519, 31, 460, 594, 225, 535, 517, 352, 605, Opcodes.IFLE, 651, 201, 488, 502, 648, 733, 717, 83, 404, 97, 280, 771, 840, 629, 4, 381, 843, 623, MediaRouter.GlobalMediaRouter.CallbackHandler.MSG_ROUTE_ANOTHER_SELECTED, 543}, new int[]{521, 310, 864, 547, 858, 580, 296, 379, 53, 779, 897, 444, 400, VKApiCodes.CODE_CHAT_NOT_ADMIN, 749, 415, 822, 93, 217, ParseException.ACCOUNT_ALREADY_LINKED, PDF417Common.MAX_CODEWORDS_IN_BARCODE, 244, 583, 620, 246, Opcodes.LCMP, 447, 631, 292, VKApiCodes.CODE_CLEAR_CACHE_REQUESTED2, 490, 704, 516, MediaRouter.GlobalMediaRouter.CallbackHandler.MSG_ROUTE_REMOVED, 457, VKApiCodes.CODE_CLEAR_CACHE_REQUESTED, 594, 723, 674, 292, 272, 96, 684, 432, 686, 606, 860, 569, 193, 219, VKApiCodes.CODE_INVALID_PHOTO_FORMAT, 186, 236, 287, Opcodes.CHECKCAST, 775, 278, 173, 40, 379, 712, 463, 646, 776, 171, 491, 297, 763, Opcodes.IFGE, 732, 95, 270, 447, 90, HttpStatus.SC_INSUFFICIENT_STORAGE, 48, 228, 821, 808, 898, 784, 663, 627, 378, 382, MediaRouter.GlobalMediaRouter.CallbackHandler.MSG_ROUTE_SELECTED, 380, 602, 754, 336, 89, 614, 87, 432, 670, 616, Opcodes.IFGT, 374, 242, 726, 600, 269, 375, 898, 845, 454, 354, 130, 814, 587, 804, 34, 211, 330, 539, 297, 827, 865, 37, 517, 834, MediaError.DetailedErrorCode.HLS_NETWORK_INVALID_SEGMENT, 550, 86, VKApiCodes.CODE_ERROR_VIDEO_COMMENTS_CLOSED, 4, 108, 539}, new int[]{524, 894, 75, 766, 882, 857, 74, 204, 82, 586, 708, 250, MediaError.DetailedErrorCode.LOAD_FAILED, 786, 138, a.c, 858, ZhiChiConstant.SOBOT_PERMISSIONS_REQUEST_ACTIVITY_CODE, MediaError.DetailedErrorCode.HLS_NETWORK_MASTER_PLAYLIST, VKApiCodes.CODE_MSG_SEND_TO_MANY_FWDS, 275, FacebookRequestErrorClassification.EC_INVALID_TOKEN, 375, 850, 438, 733, ZhiChiConstant.SOBOT_PERMISSIONS_REQUEST_ACTIVITY_CODE, 280, 201, 280, 828, 757, 710, 814, VKApiCodes.CODE_CHAT_INVITE_MAKE_LINK_DENIED, 89, 68, 569, 11, 204, 796, 605, 540, VKApiCodes.CODE_MSG_SEND_TO_MANY_FWDS, VKApiCodes.CODE_ERROR_VIDEO_COMMENTS_CLOSED, 700, 799, ParseException.DUPLICATE_VALUE, 439, 418, 592, 668, 353, 859, 370, 694, 325, 240, 216, 257, 284, 549, ParseException.INVALID_SESSION_TOKEN, 884, MediaError.DetailedErrorCode.HLS_NETWORK_INVALID_SEGMENT, 70, 329, 793, 490, 274, 877, Opcodes.IF_ICMPGE, 749, 812, 684, 461, 334, 376, 849, 521, 307, 291, 803, 712, 19, 358, 399, VKApiCodes.CODE_CLEAR_CACHE_REQUESTED2, 103, FrameMetricsAggregator.EVERY_DURATION, 51, 8, 517, 225, 289, 470, 637, 731, 66, 255, 917, 269, 463, 830, 730, 433, 848, 585, 136, 538, MediaError.DetailedErrorCode.MEDIA_ERROR_MESSAGE, 90, 2, 290, 743, Opcodes.IFNONNULL, 655, MediaError.DetailedErrorCode.IMAGE_ERROR, 329, 49, 802, 580, 355, 588, 188, 462, 10, 134, 628, 320, 479, 130, 739, 71, 263, 318, 374, 601, Opcodes.CHECKCAST, 605, ParseException.VALIDATION_ERROR, 673, 687, 234, 722, 384, Opcodes.RETURN, 752, 607, 640, 455, 193, 689, 707, 805, 641, 48, 60, 732, 621, 895, 544, MediaRouter.GlobalMediaRouter.CallbackHandler.MSG_ROUTE_PRESENTATION_DISPLAY_CHANGED, 852, 655, 309, 697, 755, 756, 60, 231, 773, 434, 421, 726, 528, HttpStatus.SC_SERVICE_UNAVAILABLE, 118, 49, 795, 32, 144, 500, 238, 836, 394, 280, 566, 319, 9, 647, 550, 73, VKApiCodes.CODE_MSG_SEND_MSG_TOO_LONG, 342, 126, 32, 681, MediaError.DetailedErrorCode.SMOOTH_NETWORK, 792, 620, 60, 609, 441, Opcodes.GETFIELD, 791, 893, 754, 605, 383, 228, 749, 760, 213, 54, 297, 134, 54, 834, 299, 922, 191, 910, 532, 609, 829, 189, 20, Opcodes.GOTO, 29, 872, 449, 83, 402, 41, 656, HttpStatus.SC_HTTP_VERSION_NOT_SUPPORTED, 579, 481, 173, 404, ParseException.INVALID_LINKED_SESSION, 688, 95, 497, AddressConstants.ErrorCodes.ERROR_CODE_NO_APPLICABLE_ADDRESSES, 642, 543, 307, Opcodes.IF_ICMPEQ, VKApiCodes.CODE_MSG_DELETE_FOR_ALL_FAILED, 558, 648, 55, 497, 10}, new int[]{352, 77, 373, 504, 35, 599, 428, 207, 409, 574, 118, 498, 285, 380, 350, 492, 197, 265, 920, 155, VKApiCodes.CODE_MSG_SEND_MSG_TOO_LONG, 299, 229, 643, 294, 871, 306, 88, 87, 193, 352, 781, 846, 75, 327, 520, 435, 543, 203, 666, 249, 346, 781, 621, 640, 268, 794, 534, 539, 781, HttpStatus.SC_REQUEST_TIMEOUT, 390, 644, 102, 476, 499, 290, 632, 545, 37, 858, 916, 552, 41, 542, 289, ParseException.INVALID_FILE_NAME, 272, 383, VKApiCodes.CODE_VIDEO_ALREADY_ADDED, 485, 98, 752, 472, 761, 107, 784, 860, 658, 741, 290, 204, 681, HttpStatus.SC_PROXY_AUTHENTICATION_REQUIRED, 855, 85, 99, 62, 482, Opcodes.GETFIELD, 20, 297, 451, 593, VKApiCodes.CODE_MSG_SEND_TO_MANY_FWDS, ParseException.VALIDATION_ERROR, 808, 684, 287, 536, 561, 76, 653, 899, 729, 567, 744, 390, 513, Opcodes.CHECKCAST, 516, MediaRouter.GlobalMediaRouter.CallbackHandler.MSG_ROUTE_REMOVED, 240, 518, 794, 395, ValidationPath.MAX_PATH_LENGTH_BYTES, 848, 51, 610, 384, Opcodes.JSR, FacebookRequestErrorClassification.EC_INVALID_TOKEN, 826, 328, 596, 786, 303, 570, 381, 415, 641, Opcodes.IFGE, 237, Opcodes.DCMPL, 429, 531, 207, 676, 710, 89, Opcodes.JSR, 304, 402, 40, 708, 575, Opcodes.IF_ICMPGE, 864, 229, 65, 861, 841, 512, Opcodes.IF_ICMPLE, 477, 221, 92, 358, 785, 288, 357, 850, 836, 827, 736, 707, 94, 8, 494, 114, 521, 2, 499, 851, 543, Opcodes.DCMPG, 729, 771, 95, 248, 361, 578, 323, 856, 797, 289, 51, 684, 466, 533, 820, 669, 45, 902, 452, Opcodes.GOTO, 342, 244, 173, 35, 463, 651, 51, 699, 591, 452, 578, 37, 124, 298, MediaError.DetailedErrorCode.SMOOTH_NO_MEDIA_DATA, 552, 43, 427, ParseException.OPERATION_FORBIDDEN, 662, 777, 475, 850, 764, 364, 578, 911, 283, 711, 472, 420, 245, 288, 594, 394, FrameMetricsAggregator.EVERY_DURATION, 327, 589, 777, 699, 688, 43, HttpStatus.SC_REQUEST_TIMEOUT, 842, 383, 721, 521, 560, 644, VKApiCodes.CODE_INVITE_LINK_EXPIRED, 559, 62, Opcodes.I2B, 873, 663, VKApiCodes.CODE_INVITE_LINK_AVAILABLE_FOR_CLOSED_GROUPS, Opcodes.IF_ICMPEQ, 672, 729, 624, 59, 193, HttpStatus.SC_EXPECTATION_FAILED, Opcodes.IFLE, ParseException.INVALID_SESSION_TOKEN, 563, 564, 343, 693, 109, 608, 563, 365, Opcodes.PUTFIELD, 772, 677, 310, 248, 353, 708, 410, 579, 870, 617, 841, 632, 860, 289, 536, 35, 777, 618, 586, HttpStatus.SC_FAILED_DEPENDENCY, 833, 77, 597, 346, 269, 757, 632, 695, 751, MediaError.DetailedErrorCode.SMOOTH_NETWORK, 247, Opcodes.INVOKESTATIC, 45, 787, 680, 18, 66, HttpStatus.SC_PROXY_AUTHENTICATION_REQUIRED, 369, 54, 492, 228, 613, 830, 922, 437, 519, 644, MediaError.DetailedErrorCode.LOAD_FAILED, 789, 420, HttpStatus.SC_USE_PROXY, 441, 207, 300, 892, 827, ParseException.SCRIPT_ERROR, 537, 381, 662, 513, 56, ParseException.UNSUPPORTED_SERVICE, FacebookRequestErrorClassification.EC_TOO_MANY_USER_ACTION_CALLS, 242, 797, 838, 837, a.c, 224, 307, 631, 61, 87, 560, 310, 756, 665, 397, 808, 851, 309, 473, 795, 378, 31, 647, 915, 459, 806, 590, 731, 425, 216, 548, 249, MediaError.DetailedErrorCode.DASH_NETWORK, 881, 699, 535, 673, 782, 210, 815, MediaError.DetailedErrorCode.LOAD_FAILED, 303, 843, 922, 281, 73, 469, 791, 660, Opcodes.IF_ICMPGE, 498, StatusLine.HTTP_PERM_REDIRECT, 155, 422, VKApiCodes.CODE_CLEAR_CACHE_REQUESTED, 817, Opcodes.NEW, 62, 16, 425, 535, 336, 286, 437, 375, BaseQuickAdapter.HEADER_VIEW, 610, 296, Opcodes.INVOKESPECIAL, 923, ParseException.OBJECT_TOO_LARGE, 667, 751, 353, 62, 366, 691, 379, 687, 842, 37, 357, a.c, 742, 330, 5, 39, 923, MediaError.DetailedErrorCode.HLS_NETWORK_MASTER_PLAYLIST, HttpStatus.SC_FAILED_DEPENDENCY, 242, 749, MediaError.DetailedErrorCode.DASH_NETWORK, 54, 669, MediaError.DetailedErrorCode.HLS_SEGMENT_PARSING, 342, 299, 534, 105, 667, 488, 640, 672, 576, 540, MediaError.DetailedErrorCode.HLS_SEGMENT_PARSING, 486, 721, 610, 46, 656, 447, 171, 616, 464, FacebookRequestErrorClassification.EC_INVALID_TOKEN, 531, 297, MediaError.DetailedErrorCode.DASH_NETWORK, 762, 752, 533, 175, 134, 14, 381, 433, 717, 45, ParseException.INCORRECT_TYPE, 20, 596, 284, 736, 138, 646, 411, 877, 669, ParseException.SCRIPT_ERROR, VKApiCodes.CODE_CHAT_INVITE_MAKE_LINK_DENIED, 45, 780, HttpStatus.SC_PROXY_AUTHENTICATION_REQUIRED, Opcodes.IF_ICMPLE, MediaError.DetailedErrorCode.SMOOTH_NO_MEDIA_DATA, 899, Opcodes.IF_ACMPEQ, 726, 600, 325, 498, 655, 357, 752, ValidationPath.MAX_PATH_LENGTH_BYTES, 223, 849, 647, 63, 310, 863, ParseException.INVALID_LINKED_SESSION, 366, 304, 282, 738, 675, 410, 389, 244, 31, ParseException.INVALID_NESTED_KEY, 303, 263}};

    private PDF417ErrorCorrection() {
    }

    static int getErrorCorrectionCodewordCount(int i) {
        if (i < 0 || i > 8) {
            throw new IllegalArgumentException("Error correction level must be between 0 and 8!");
        }
        return 1 << (i + 1);
    }

    static int getRecommendedMinimumErrorCorrectionLevel(int i) throws WriterException {
        if (i <= 0) {
            throw new IllegalArgumentException("n must be > 0");
        }
        if (i <= 40) {
            return 2;
        }
        if (i <= 160) {
            return 3;
        }
        if (i <= 320) {
            return 4;
        }
        if (i <= 863) {
            return 5;
        }
        throw new WriterException("No recommendation possible");
    }

    static String generateErrorCorrection(CharSequence charSequence, int i) {
        int errorCorrectionCodewordCount = getErrorCorrectionCodewordCount(i);
        char[] cArr = new char[errorCorrectionCodewordCount];
        int length = charSequence.length();
        for (int i2 = 0; i2 < length; i2++) {
            int i3 = errorCorrectionCodewordCount - 1;
            int iCharAt = (charSequence.charAt(i2) + cArr[i3]) % PDF417Common.NUMBER_OF_CODEWORDS;
            while (i3 > 0) {
                cArr[i3] = (char) ((cArr[i3 - 1] + (929 - ((EC_COEFFICIENTS[i][i3] * iCharAt) % PDF417Common.NUMBER_OF_CODEWORDS))) % PDF417Common.NUMBER_OF_CODEWORDS);
                i3--;
            }
            cArr[0] = (char) ((929 - ((iCharAt * EC_COEFFICIENTS[i][0]) % PDF417Common.NUMBER_OF_CODEWORDS)) % PDF417Common.NUMBER_OF_CODEWORDS);
        }
        StringBuilder sb = new StringBuilder(errorCorrectionCodewordCount);
        for (int i4 = errorCorrectionCodewordCount - 1; i4 >= 0; i4--) {
            char c = cArr[i4];
            if (c != 0) {
                cArr[i4] = (char) (929 - c);
            }
            sb.append(cArr[i4]);
        }
        return sb.toString();
    }
}
