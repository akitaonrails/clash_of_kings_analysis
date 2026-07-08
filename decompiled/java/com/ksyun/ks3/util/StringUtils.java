package com.ksyun.ks3.util;

import java.io.UnsupportedEncodingException;
import java.lang.reflect.Field;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collection;
import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public class StringUtils {
    public static final int MAX_BUCKET_NAME_LENGTH = 63;
    public static final int MIN_BUCKET_NAME_LENGTH = 3;
    private static List<Class<?>> clazzs = Arrays.asList(String.class, Boolean.class, Integer.class, Long.class, Double.class, Float.class, Short.class, Byte.class, Collection.class, Map.class, HashMap.class, ArrayList.class, HashSet.class, Date.class);

    public static String join(Object[] objArr, String str) {
        StringBuffer stringBuffer = new StringBuffer();
        boolean z = false;
        for (Object obj : objArr) {
            if (z) {
                stringBuffer.append(String.valueOf(str) + obj);
            } else {
                stringBuffer.append(obj);
                z = true;
            }
        }
        return stringBuffer.toString();
    }

    public static String join(int[] iArr, String str) {
        StringBuffer stringBuffer = new StringBuffer();
        boolean z = false;
        for (int i : iArr) {
            Integer numValueOf = Integer.valueOf(i);
            if (z) {
                stringBuffer.append(String.valueOf(str) + numValueOf);
            } else {
                stringBuffer.append(numValueOf);
                z = true;
            }
        }
        return stringBuffer.toString();
    }

    public static String join(byte[] bArr, String str) {
        StringBuffer stringBuffer = new StringBuffer();
        boolean z = false;
        for (byte b : bArr) {
            Byte bValueOf = Byte.valueOf(b);
            if (z) {
                stringBuffer.append(String.valueOf(str) + bValueOf);
            } else {
                stringBuffer.append(bValueOf);
                z = true;
            }
        }
        return stringBuffer.toString();
    }

    public static String join(List<String> list, String str) {
        return join(list.toArray(), str);
    }

    public static boolean isBlank(String str) {
        return str == null || str.trim().length() == 0;
    }

    public static String validateBucketName(String str) {
        if (str != null && str.length() >= 3 && str.length() <= 63) {
            int i = 0;
            char c = 0;
            while (i < str.length()) {
                char cCharAt = str.charAt(i);
                if ((cCharAt < 'A' || cCharAt > 'Z') && cCharAt != ' ' && cCharAt != '\t' && cCharAt != '\r' && cCharAt != '\n') {
                    if (cCharAt == '.') {
                        if (c == '.' || c == '-') {
                            return null;
                        }
                    } else if (cCharAt == '-') {
                        if (c == '.') {
                            return null;
                        }
                    } else if (cCharAt < '0' || ((cCharAt > '9' && cCharAt < 'a') || cCharAt > 'z')) {
                    }
                    i++;
                    c = cCharAt;
                }
            }
            if (c == '.' || c == '-') {
                return null;
            }
            return str;
        }
        return null;
    }

    public static String object2string(Object obj) {
        return object2string(0, obj, null);
    }

    private static String object2string(int i, Object obj, Field field) {
        Object obj2;
        StringBuffer stringBuffer = new StringBuffer();
        StringBuffer stringBuffer2 = new StringBuffer();
        for (int i2 = 0; i2 < i - 1; i2++) {
            stringBuffer2.append("       ");
        }
        String string = stringBuffer2.toString();
        if (field != null) {
            stringBuffer.append("\n" + string + field.getName() + "=" + obj.getClass() + "\n");
        } else {
            stringBuffer.append("\n" + string + obj.getClass() + "\n");
        }
        if (i != 0) {
            stringBuffer2.append("       ");
        }
        String string2 = stringBuffer2.toString();
        Field[] declaredFields = obj.getClass().getDeclaredFields();
        HashMap map = new HashMap();
        for (Field field2 : declaredFields) {
            field2.setAccessible(true);
            try {
                obj2 = field2.get(obj);
            } catch (IllegalAccessException e) {
                e.printStackTrace();
                obj2 = null;
            } catch (IllegalArgumentException e2) {
                e2.printStackTrace();
                obj2 = null;
            }
            if (obj2 != null) {
                if (clazzs.contains(obj2.getClass())) {
                    stringBuffer.append(String.valueOf(string2) + field2.getName() + "=" + obj2.toString() + "\n");
                } else if (obj2.getClass().isEnum()) {
                    stringBuffer.append(String.valueOf(string2) + field2.getName() + "=" + obj2.toString() + "\n");
                } else {
                    map.put(field2, obj2);
                }
            } else if (obj2 == null) {
                stringBuffer.append(String.valueOf(string2) + field2.getName() + "=null\n");
            }
        }
        for (Map.Entry entry : map.entrySet()) {
            stringBuffer.append(object2string(i + 1, entry.getValue(), (Field) entry.getKey()));
        }
        return stringBuffer.toString();
    }

    public static byte[] getBytesUnchecked(String str, String str2) {
        if (str == null) {
            return null;
        }
        try {
            return str.getBytes(str2);
        } catch (UnsupportedEncodingException e) {
            throw newIllegalStateException(str2, e);
        }
    }

    private static IllegalStateException newIllegalStateException(String str, UnsupportedEncodingException unsupportedEncodingException) {
        return new IllegalStateException(String.valueOf(str) + ": " + unsupportedEncodingException);
    }
}
