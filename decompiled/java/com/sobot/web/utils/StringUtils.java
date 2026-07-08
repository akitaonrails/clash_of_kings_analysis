package com.sobot.web.utils;

import android.content.Context;
import android.os.Build;
import android.text.Layout;
import android.text.StaticLayout;
import android.text.TextPaint;
import android.text.TextUtils;
import android.util.TypedValue;
import com.amazonaws.services.s3.internal.Constants;
import com.amazonaws.services.s3.model.InstructionFileId;
import java.io.UnsupportedEncodingException;
import java.text.DecimalFormat;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/* JADX INFO: loaded from: classes5.dex */
public final class StringUtils {
    private static final String CHARSET_NAME = "UTF-8";
    private static final char SEPARATOR = '_';
    private static Pattern p1 = Pattern.compile("<([a-zA-Z]+)[^<>]*>");

    public static boolean isURL(String str) {
        String lowerCase = str.toLowerCase();
        return lowerCase.startsWith("http") || lowerCase.startsWith("https") || lowerCase.startsWith("ftp") || lowerCase.startsWith("file");
    }

    public static List<String> getImgSrc(String str) {
        ArrayList arrayList = new ArrayList();
        Matcher matcher = Pattern.compile("<img.*src\\s*=\\s*(.*?)[^>]*?>", 2).matcher(str);
        String str2 = "";
        while (matcher.find()) {
            str2 = str2 + "," + matcher.group();
            Matcher matcher2 = Pattern.compile("src\\s*=\\s*\"?(.*?)(\"|>|\\s+)").matcher(str2);
            while (matcher2.find()) {
                arrayList.add(matcher2.group(1));
            }
        }
        return arrayList;
    }

    public static boolean isEmpty(Object obj) {
        return obj == null || "".equals(obj) || Constants.NULL_VERSION_ID.equals(obj);
    }

    public static boolean isNumber(String str) {
        return isInteger(str) || isDouble(str);
    }

    public static boolean isInteger(String str) {
        if (isEmpty(str)) {
            return false;
        }
        try {
            Integer.parseInt(str);
            return true;
        } catch (NumberFormatException unused) {
            return false;
        }
    }

    public static boolean isDouble(String str) {
        if (isEmpty(str)) {
            return false;
        }
        try {
            Double.parseDouble(str);
            if (str.length() > 0 && InstructionFileId.DOT.equals(str.substring(str.length() - 1, str.length()))) {
                return false;
            }
            if (str.contains(InstructionFileId.DOT)) {
                return true;
            }
        } catch (NumberFormatException unused) {
        }
        return false;
    }

    public static byte[] getBytes(String str) {
        if (str != null) {
            try {
                return str.getBytes("UTF-8");
            } catch (UnsupportedEncodingException unused) {
            }
        }
        return null;
    }

    public static String stripHtml(String str) {
        return isEmpty(str) ? "" : Pattern.compile("</?[^>]+>").matcher(str).replaceAll("");
    }

    public static String toMobileHtml(String str) {
        if (str == null) {
            return "";
        }
        return str.replaceAll("<([a-z]+?)\\s+?.*?>", "<$1>");
    }

    public static String htmlAbbr(String str, int i) {
        if (str == null) {
            return "";
        }
        StringBuffer stringBuffer = new StringBuffer();
        int i2 = 0;
        boolean z = false;
        boolean z2 = false;
        int length = 0;
        while (true) {
            if (i2 >= str.length()) {
                break;
            }
            char cCharAt = str.charAt(i2);
            if (cCharAt == '<') {
                z = true;
            } else if (cCharAt == '&') {
                z2 = true;
            } else if (cCharAt == '>' && z) {
                length--;
                z = false;
            } else if (cCharAt == ';' && z2) {
                z2 = false;
            }
            if (!z && !z2) {
                try {
                    length += String.valueOf(cCharAt).getBytes("GBK").length;
                } catch (UnsupportedEncodingException e) {
                    e.printStackTrace();
                }
            }
            if (length <= i - 3) {
                stringBuffer.append(cCharAt);
                i2++;
            } else {
                stringBuffer.append("...");
                break;
            }
        }
        Matcher matcher = p1.matcher(stringBuffer.toString().replaceAll("(>)[^<>]*(<?)", "$1$2").replaceAll("</?(AREA|BASE|BASEFONT|BODY|BR|COL|COLGROUP|DD|DT|FRAME|HEAD|HR|HTML|IMG|INPUT|ISINDEX|LI|LINK|META|OPTION|P|PARAM|TBODY|TD|TFOOT|TH|THEAD|TR|area|base|basefont|body|br|col|colgroup|dd|dt|frame|head|hr|html|img|input|isindex|li|link|meta|option|p|param|tbody|td|tfoot|th|thead|tr)[^<>]*/?>", "").replaceAll("<([a-zA-Z]+)[^<>]*>(.*?)</\\1>", "$2"));
        ArrayList arrayList = new ArrayList();
        while (matcher.find()) {
            arrayList.add(matcher.group(1));
        }
        for (int size = arrayList.size() - 1; size >= 0; size--) {
            stringBuffer.append("</");
            stringBuffer.append((String) arrayList.get(size));
            stringBuffer.append(">");
        }
        return stringBuffer.toString();
    }

    public static String camelCase(String str) {
        if (str == null) {
            return null;
        }
        String lowerCase = str.toLowerCase();
        StringBuilder sb = new StringBuilder(lowerCase.length());
        boolean z = false;
        for (int i = 0; i < lowerCase.length(); i++) {
            char cCharAt = lowerCase.charAt(i);
            if (cCharAt == '_') {
                z = true;
            } else if (z) {
                sb.append(Character.toUpperCase(cCharAt));
                z = false;
            } else {
                sb.append(cCharAt);
            }
        }
        return sb.toString();
    }

    public static String capCamelCase(String str) {
        if (str == null) {
            return null;
        }
        String strCamelCase = camelCase(str);
        return strCamelCase.substring(0, 1).toUpperCase() + strCamelCase.substring(1);
    }

    public static String uncamelCase(String str) {
        if (str == null) {
            return null;
        }
        StringBuilder sb = new StringBuilder();
        int i = 0;
        boolean z = false;
        while (i < str.length()) {
            char cCharAt = str.charAt(i);
            boolean zIsUpperCase = i < str.length() - 1 ? Character.isUpperCase(str.charAt(i + 1)) : true;
            if (i <= 0 || !Character.isUpperCase(cCharAt)) {
                z = false;
            } else {
                if (!z || !zIsUpperCase) {
                    sb.append(SEPARATOR);
                }
                z = true;
            }
            sb.append(Character.toLowerCase(cCharAt));
            i++;
        }
        return sb.toString();
    }

    public static String getRandomStr(int i) {
        char[] cArr = {'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z', '0', '1', '2', '3', '4', '5', '6', '7', '8', '9'};
        Random random = new Random();
        StringBuilder sb = new StringBuilder();
        for (int i2 = 0; i2 < i; i2++) {
            sb.append(String.valueOf(cArr[random.nextInt(36)]));
        }
        return sb.toString();
    }

    public static String getRandomNum(int i) {
        char[] cArr = {'0', '1', '2', '3', '4', '5', '6', '7', '8', '9'};
        Random random = new Random();
        StringBuilder sb = new StringBuilder();
        for (int i2 = 0; i2 < i; i2++) {
            sb.append(String.valueOf(cArr[random.nextInt(10)]));
        }
        return sb.toString();
    }

    public static boolean isZh(Context context) {
        return context.getResources().getConfiguration().locale.getLanguage().endsWith("zh");
    }

    public static String getMoney(String str) {
        try {
            return new DecimalFormat("0.00").format(Float.parseFloat(str));
        } catch (NumberFormatException | Exception unused) {
            return str;
        }
    }

    public static boolean isEmpty(String str) {
        return TextUtils.isEmpty(str) || Constants.NULL_VERSION_ID.equals(str) || "NULL".equals(str);
    }

    public static boolean isNoEmpty(String str) {
        return (TextUtils.isEmpty(str) || Constants.NULL_VERSION_ID.equals(str) || "NULL".equals(str)) ? false : true;
    }

    public static String checkStringIsNull(String str) {
        return (TextUtils.isEmpty(str) || Constants.NULL_VERSION_ID.equals(str) || "NULL".equals(str)) ? "" : str;
    }

    public static int calculateTextLines(float f, String str, int i, Context context) {
        StaticLayout staticLayout;
        if (context == null || TextUtils.isEmpty(str) || i <= 0) {
            return 0;
        }
        TextPaint textPaint = new TextPaint();
        textPaint.setAntiAlias(true);
        textPaint.setTextSize(TypedValue.applyDimension(2, f, context.getResources().getDisplayMetrics()));
        if (Build.VERSION.SDK_INT >= 23) {
            staticLayout = StaticLayout.Builder.obtain(str, 0, str.length(), textPaint, i).setAlignment(Layout.Alignment.ALIGN_NORMAL).setLineSpacing(0.0f, 1.0f).setIncludePad(false).build();
        } else {
            staticLayout = new StaticLayout(str, textPaint, i, Layout.Alignment.ALIGN_NORMAL, 1.0f, 0.0f, false);
        }
        return staticLayout.getLineCount();
    }

    public static int calculateTextLinesWithSpacing(float f, String str, int i, float f2, float f3, Context context) {
        StaticLayout staticLayout;
        if (context == null || TextUtils.isEmpty(str) || i <= 0) {
            return 0;
        }
        TextPaint textPaint = new TextPaint();
        textPaint.setAntiAlias(true);
        textPaint.setTextSize(TypedValue.applyDimension(2, f, context.getResources().getDisplayMetrics()));
        if (Build.VERSION.SDK_INT >= 23) {
            staticLayout = StaticLayout.Builder.obtain(str, 0, str.length(), textPaint, i).setAlignment(Layout.Alignment.ALIGN_NORMAL).setLineSpacing(f2, f3).setIncludePad(false).build();
        } else {
            staticLayout = new StaticLayout(str, textPaint, i, Layout.Alignment.ALIGN_NORMAL, f3, f2, false);
        }
        return staticLayout.getLineCount();
    }
}
