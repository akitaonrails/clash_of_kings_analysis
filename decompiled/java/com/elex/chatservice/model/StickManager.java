package com.elex.chatservice.model;

import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class StickManager {
    private static final String[] emojsOriginal = {"✌", "✌️", "💪", "😡", "😒", "😄", "👍", "😓"};
    private static final String[] emojsCustom = {"13", "13", "14", "15", "16", "17", "18", "19"};
    private static final double[] emojsScale = {-1.0d, -1.0d, -1.0d, 1.5d, 1.5d, 1.5d, 1.5d, 1.5d};

    public static String getPredefinedEmoj(String str) {
        String str2 = null;
        if (StringUtils.isEmpty(str) || str.length() > 2) {
            return null;
        }
        int i = 0;
        while (true) {
            String[] strArr = emojsOriginal;
            if (i >= strArr.length) {
                break;
            }
            if (str.equals(strArr[i])) {
                str2 = emojsCustom[i];
                break;
            }
            i++;
        }
        if (str2 == null) {
            return str2;
        }
        return "emoj" + str2;
    }

    public static double getPredefinedEmojScale(String str) {
        if (StringUtils.isEmpty(str) || str.length() > 2) {
            return -1.0d;
        }
        int i = 0;
        while (true) {
            String[] strArr = emojsOriginal;
            if (i >= strArr.length) {
                return -1.0d;
            }
            if (str.equals(strArr[i])) {
                return emojsScale[i];
            }
            i++;
        }
    }

    public static String getAliEmoj(String str) {
        Integer numDecode;
        try {
            numDecode = Integer.decode(str);
        } catch (Exception unused) {
            numDecode = null;
        }
        if (numDecode == null || numDecode.intValue() < 1 || numDecode.intValue() > 50) {
            return null;
        }
        return "ali" + Integer.toString(numDecode.intValue());
    }
}
