package com.elex.chatservice.util.emoji;

import android.graphics.Typeface;
import android.widget.TextView;

/* JADX INFO: loaded from: classes3.dex */
public class EmojiUtils {
    private static Typeface typeFace;

    public static void setTypeface(TextView textView) {
        textView.setTypeface(typeFace);
    }

    public static String stringToUnicode(String str) {
        StringBuffer stringBuffer = new StringBuffer();
        for (int i = 0; i < str.length(); i++) {
            stringBuffer.append("\\u" + Integer.toHexString(str.charAt(i)));
        }
        return stringBuffer.toString();
    }

    public static String unicodeToString(String str) {
        StringBuffer stringBuffer = new StringBuffer();
        String[] strArrSplit = str.split("\\\\u");
        for (int i = 1; i < strArrSplit.length; i++) {
            stringBuffer.append((char) Integer.parseInt(strArrSplit[i], 16));
        }
        return stringBuffer.toString();
    }
}
