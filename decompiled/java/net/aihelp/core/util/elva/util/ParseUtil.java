package net.aihelp.core.util.elva.util;

import java.util.regex.Pattern;

/* JADX INFO: loaded from: classes6.dex */
public class ParseUtil {
    public static boolean needBlankSplit(String str) {
        return str.toLowerCase().equals("pattern") || str.toLowerCase().equals("that");
    }

    public static String blankSplit(String str) {
        Pattern patternCompile = Pattern.compile("[一-龥가-\ud7af\u3040-ㇾ]+");
        if (str.length() == 0) {
            return str;
        }
        StringBuilder sb = new StringBuilder();
        int i = 0;
        while (i < str.length()) {
            int i2 = i + 1;
            String strSubstring = str.substring(i, i2);
            if (Pattern.matches(patternCompile.pattern(), strSubstring)) {
                sb.append(" ");
                sb.append(strSubstring);
                sb.append(" ");
            } else {
                sb.append(strSubstring);
            }
            i = i2;
        }
        return sb.toString();
    }
}
