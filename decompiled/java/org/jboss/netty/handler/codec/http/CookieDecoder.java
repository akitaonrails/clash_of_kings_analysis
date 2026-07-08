package org.jboss.netty.handler.codec.http;

import com.amazon.identity.auth.map.device.token.MAPCookie;
import java.text.ParseException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Set;
import java.util.TreeSet;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes7.dex */
public class CookieDecoder {
    private static final String COMMA = ",";
    private static final Pattern PATTERN = Pattern.compile("(?:\\s|[;,])*\\$*([^;=]+)(?:=(?:[\"']((?:\\\\.|[^\"])*)[\"']|([^;,]*)))?(\\s*(?:[;,]+\\s*|$))");

    public Set<Cookie> decode(String str) {
        int i;
        int i2;
        ArrayList arrayList;
        ArrayList arrayList2;
        String str2;
        String str3;
        int i3;
        ArrayList arrayList3 = new ArrayList(8);
        ArrayList arrayList4 = new ArrayList(8);
        extractKeyValuePairs(str, arrayList3, arrayList4);
        if (arrayList3.isEmpty()) {
            return Collections.emptySet();
        }
        if (arrayList3.get(0).equalsIgnoreCase("Version")) {
            try {
                i = Integer.parseInt(arrayList4.get(0));
            } catch (NumberFormatException unused) {
                i = 0;
            }
            i2 = 1;
        } else {
            i = 0;
            i2 = 0;
        }
        if (arrayList3.size() <= i2) {
            return Collections.emptySet();
        }
        TreeSet treeSet = new TreeSet();
        while (i2 < arrayList3.size()) {
            String str4 = arrayList3.get(i2);
            String str5 = arrayList4.get(i2);
            if (str5 == null) {
                str5 = "";
            }
            DefaultCookie defaultCookie = new DefaultCookie(str4, str5);
            treeSet.add(defaultCookie);
            ArrayList arrayList5 = new ArrayList(2);
            int i4 = i2 + 1;
            String str6 = null;
            TreeSet treeSet2 = treeSet;
            String str7 = null;
            String str8 = null;
            String str9 = null;
            boolean z = false;
            int i5 = -1;
            boolean z2 = false;
            boolean z3 = false;
            while (true) {
                if (i4 >= arrayList3.size()) {
                    arrayList = arrayList3;
                    arrayList2 = arrayList4;
                    str2 = str6;
                    str3 = str7;
                    break;
                }
                String str10 = arrayList3.get(i4);
                arrayList = arrayList3;
                String str11 = arrayList4.get(i4);
                arrayList2 = arrayList4;
                if ("Discard".equalsIgnoreCase(str10)) {
                    z3 = true;
                } else if (MAPCookie.KEY_SECURE.equalsIgnoreCase(str10)) {
                    z2 = true;
                } else if ("HTTPOnly".equalsIgnoreCase(str10)) {
                    z = true;
                } else if (MAPCookie.KEY_COMMENT.equalsIgnoreCase(str10)) {
                    str6 = str11;
                } else if ("CommentURL".equalsIgnoreCase(str10)) {
                    str7 = str11;
                } else if (MAPCookie.KEY_DOMAIN.equalsIgnoreCase(str10)) {
                    str8 = str11;
                } else if (MAPCookie.KEY_PATH.equalsIgnoreCase(str10)) {
                    str9 = str11;
                } else if ("Expires".equalsIgnoreCase(str10)) {
                    try {
                        long time = new CookieDateFormat().parse(str11).getTime() - System.currentTimeMillis();
                        if (time <= 0) {
                            str2 = str6;
                            str3 = str7;
                            i3 = 0;
                        } else {
                            str2 = str6;
                            str3 = str7;
                            try {
                                i3 = ((int) (time / 1000)) + (time % 1000 != 0 ? 1 : 0);
                            } catch (ParseException unused2) {
                            }
                        }
                        i5 = i3;
                    } catch (ParseException unused3) {
                        str2 = str6;
                        str3 = str7;
                    }
                    str6 = str2;
                    str7 = str3;
                } else {
                    str2 = str6;
                    str3 = str7;
                    if ("Max-Age".equalsIgnoreCase(str10)) {
                        i3 = Integer.parseInt(str11);
                        i5 = i3;
                        str6 = str2;
                        str7 = str3;
                    } else {
                        if ("Version".equalsIgnoreCase(str10)) {
                            i = Integer.parseInt(str11);
                        } else {
                            if (!"Port".equalsIgnoreCase(str10)) {
                                break;
                            }
                            for (String str12 : str11.split(",")) {
                                try {
                                    arrayList5.add(Integer.valueOf(str12));
                                } catch (NumberFormatException unused4) {
                                }
                            }
                        }
                        str6 = str2;
                        str7 = str3;
                    }
                }
                i4++;
                i2++;
                arrayList4 = arrayList2;
                arrayList3 = arrayList;
            }
            defaultCookie.setVersion(i);
            defaultCookie.setMaxAge(i5);
            defaultCookie.setPath(str9);
            defaultCookie.setDomain(str8);
            defaultCookie.setSecure(z2);
            defaultCookie.setHttpOnly(z);
            if (i > 0) {
                defaultCookie.setComment(str2);
            }
            if (i > 1) {
                defaultCookie.setCommentUrl(str3);
                defaultCookie.setPorts(arrayList5);
                defaultCookie.setDiscard(z3);
            }
            i2++;
            treeSet = treeSet2;
            arrayList4 = arrayList2;
            arrayList3 = arrayList;
        }
        return treeSet;
    }

    private void extractKeyValuePairs(String str, List<String> list, List<String> list2) {
        Matcher matcher = PATTERN.matcher(str);
        int iEnd = 0;
        String str2 = null;
        String str3 = null;
        String str4 = null;
        while (matcher.find(iEnd)) {
            iEnd = matcher.end();
            String strGroup = matcher.group(1);
            String strGroup2 = matcher.group(3);
            if (strGroup2 == null) {
                strGroup2 = decodeValue(matcher.group(2));
            }
            String strGroup3 = matcher.group(4);
            if (str2 == null) {
                str3 = strGroup2 == null ? "" : strGroup2;
                str2 = strGroup;
            } else if (strGroup2 == null && !"Discard".equalsIgnoreCase(strGroup) && !MAPCookie.KEY_SECURE.equalsIgnoreCase(strGroup) && !"HTTPOnly".equalsIgnoreCase(strGroup)) {
                str3 = str3 + str4 + strGroup;
            } else {
                list.add(str2);
                list2.add(str3);
                str2 = strGroup;
                str3 = strGroup2;
            }
            str4 = strGroup3;
        }
        if (str2 != null) {
            list.add(str2);
            list2.add(str3);
        }
    }

    private String decodeValue(String str) {
        return str == null ? str : str.replace("\\\"", JSONUtils.DOUBLE_QUOTE).replace("\\\\", "\\");
    }
}
