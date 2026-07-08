package net.aihelp.core.util.elva.util;

import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes6.dex */
public class Escaper {
    private static final String[] regex = {"\\.", "\\*", "\\+", "\\[", "\\^", "\\-", "\\]", "\\(", "\\)", "\\?", "\\|", "\\{", "\\}", "\\$"};

    public static String escapeRegex(String str) {
        String str2 = "";
        try {
            String strReplaceAll = str.replaceAll("\\\\", "\\\\\\\\");
            int length = regex.length;
            for (int i = 0; i < length; i++) {
                str2 = regex[i];
                strReplaceAll = strReplaceAll.replaceAll(str2, "\\" + str2);
            }
            return strReplaceAll;
        } catch (RuntimeException e) {
            throw new RuntimeException(e.getMessage() + "\nWhen trying to escape \"" + str2 + "\" in \"" + str + JSONUtils.DOUBLE_QUOTE, e);
        }
    }
}
