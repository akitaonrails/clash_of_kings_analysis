package org.jboss.netty.util.internal;

import java.util.ArrayList;
import net.aihelp.ui.helper.LogoutMqttHelper;

/* JADX INFO: loaded from: classes7.dex */
public class ConversionUtil {
    private static final String[] INTEGERS = {"0", "1", "2", "3", LogoutMqttHelper.LOGOUT_TYPE_FORM_DISPLAY, "5", LogoutMqttHelper.LOGOUT_TYPE_ACTION_DISPLAY, LogoutMqttHelper.LOGOUT_TYPE_FORM_GOTO_PAGE, LogoutMqttHelper.LOGOUT_TYPE_FORM_SUBMIT, "9", "10", "11", "12", "13", "14", "15"};

    public static int toInt(Object obj) {
        if (obj instanceof Number) {
            return ((Number) obj).intValue();
        }
        return Integer.parseInt(String.valueOf(obj));
    }

    public static boolean toBoolean(Object obj) {
        if (obj instanceof Boolean) {
            return ((Boolean) obj).booleanValue();
        }
        if (obj instanceof Number) {
            return ((Number) obj).intValue() != 0;
        }
        String strValueOf = String.valueOf(obj);
        if (strValueOf.length() == 0) {
            return false;
        }
        try {
            return Integer.parseInt(strValueOf) != 0;
        } catch (NumberFormatException unused) {
            char upperCase = Character.toUpperCase(strValueOf.charAt(0));
            return upperCase == 'T' || upperCase == 'Y';
        }
    }

    public static String[] toStringArray(Object obj) {
        if (obj instanceof String[]) {
            return (String[]) obj;
        }
        if (obj instanceof Iterable) {
            ArrayList arrayList = new ArrayList();
            for (Object obj2 : (Iterable) obj) {
                if (obj2 == null) {
                    arrayList.add(null);
                } else {
                    arrayList.add(String.valueOf(obj2));
                }
            }
            return (String[]) arrayList.toArray(new String[arrayList.size()]);
        }
        return String.valueOf(obj).split("[, \\t\\n\\r\\f\\e\\a]");
    }

    public static String toString(int i) {
        if (i >= 0) {
            String[] strArr = INTEGERS;
            if (i < strArr.length) {
                return strArr[i];
            }
        }
        return Integer.toString(i);
    }

    private ConversionUtil() {
    }
}
