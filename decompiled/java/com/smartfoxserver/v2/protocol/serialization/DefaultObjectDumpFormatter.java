package com.smartfoxserver.v2.protocol.serialization;

import java.util.Arrays;

/* JADX INFO: loaded from: classes5.dex */
public class DefaultObjectDumpFormatter {
    public static final char TOKEN_DIVIDER = ';';
    public static final char TOKEN_INDENT_CLOSE = '}';
    public static final char TOKEN_INDENT_OPEN = '{';

    public static String prettyPrintByteArray(byte[] bArr) {
        return bArr == null ? "Null" : String.format("Byte[%s]", Integer.valueOf(bArr.length));
    }

    public static String prettyPrintDump(String str) {
        StringBuilder sb = new StringBuilder();
        int i = 0;
        for (int i2 = 0; i2 < str.length(); i2++) {
            char cCharAt = str.charAt(i2);
            if (cCharAt == '{') {
                i++;
                sb.append("\n");
                sb.append(getFormatTabs(i));
            } else if (cCharAt == '}') {
                i--;
                if (i < 0) {
                    throw new IllegalStateException("Argh! The indentPos is negative. TOKENS ARE NOT BALANCED!");
                }
                sb.append("\n");
                sb.append(getFormatTabs(i));
            } else if (cCharAt == ';') {
                sb.append("\n");
                sb.append(getFormatTabs(i));
            } else {
                sb.append(cCharAt);
            }
        }
        if (i != 0) {
            throw new IllegalStateException("Argh! The indentPos is not == 0. TOKENS ARE NOT BALANCED!");
        }
        return sb.toString();
    }

    private static String getFormatTabs(int i) {
        return strFill('\t', i);
    }

    private static String strFill(char c, int i) {
        char[] cArr = new char[i];
        Arrays.fill(cArr, c);
        return new String(cArr);
    }
}
