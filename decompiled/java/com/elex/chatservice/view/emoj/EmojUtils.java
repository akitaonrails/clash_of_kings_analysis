package com.elex.chatservice.view.emoj;

import android.content.Context;
import android.text.Spannable;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;
import java.util.regex.Pattern;

/* JADX INFO: loaded from: classes3.dex */
public class EmojUtils {
    public static final String DELETE_KEY = "em_delete_delete_expression";
    public static final String ee_1 = "[):]";
    public static final String ee_10 = "[:(]";
    public static final String ee_11 = "[:'(]";
    public static final String ee_12 = "[:|]";
    public static final String ee_13 = "[(a)]";
    public static final String ee_14 = "[8o|]";
    public static final String ee_15 = "[8-|]";
    public static final String ee_16 = "[+o(]";
    public static final String ee_17 = "[<o)]";
    public static final String ee_18 = "[|-)]";
    public static final String ee_19 = "[*-)]";
    public static final String ee_2 = "[:D]";
    public static final String ee_20 = "[:-#]";
    public static final String ee_21 = "[:-*]";
    public static final String ee_22 = "[^o)]";
    public static final String ee_23 = "[8-)]";
    public static final String ee_24 = "[(|)]";
    public static final String ee_25 = "[(u)]";
    public static final String ee_26 = "[(S)]";
    public static final String ee_27 = "[(*)]";
    public static final String ee_28 = "[(#)]";
    public static final String ee_29 = "[(R)]";
    public static final String ee_3 = "[;)]";
    public static final String ee_30 = "[({)]";
    public static final String ee_31 = "[(})]";
    public static final String ee_32 = "[(k)]";
    public static final String ee_33 = "[(F)]";
    public static final String ee_34 = "[(W)]";
    public static final String ee_35 = "[(D)]";
    public static final String ee_4 = "[:-o]";
    public static final String ee_5 = "[:p]";
    public static final String ee_6 = "[(H)]";
    public static final String ee_7 = "[:@]";
    public static final String ee_8 = "[:s]";
    public static final String ee_9 = "[:$]";
    private static final Spannable.Factory spannableFactory = Spannable.Factory.getInstance();
    private static final Map<Pattern, Object> emoticons = new HashMap();

    static {
        EmojGroupEntity data = DefaultEmojDatas.getData();
        if (data != null && data.getDetails() != null) {
            for (EmojIcon emojIcon : data.getDetails()) {
                addPattern(emojIcon.getEmojId(), Integer.valueOf(emojIcon.getIcon()));
            }
        }
        EmojGroupEntity data2 = GifEmojDatas.getData();
        if (data2 == null || data2.getDetails() == null) {
            return;
        }
        for (EmojIcon emojIcon2 : data2.getDetails()) {
            addPattern(emojIcon2.getEmojId(), Integer.valueOf(emojIcon2.getIcon()));
        }
    }

    public static void addPattern(String str, Object obj) {
        emoticons.put(Pattern.compile(Pattern.quote(str)), obj);
    }

    /* JADX WARN: Removed duplicated region for block: B:26:0x0095  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static boolean addEmojData(android.content.Context r11, android.text.Spannable r12) {
        /*
            java.util.Map<java.util.regex.Pattern, java.lang.Object> r0 = com.elex.chatservice.view.emoj.EmojUtils.emoticons
            java.util.Set r0 = r0.entrySet()
            java.util.Iterator r0 = r0.iterator()
            r1 = 0
            r2 = 0
        Lc:
            boolean r3 = r0.hasNext()
            if (r3 == 0) goto Lae
            java.lang.Object r3 = r0.next()
            java.util.Map$Entry r3 = (java.util.Map.Entry) r3
            java.lang.Object r4 = r3.getKey()
            java.util.regex.Pattern r4 = (java.util.regex.Pattern) r4
            java.util.regex.Matcher r4 = r4.matcher(r12)
        L22:
            boolean r5 = r4.find()
            if (r5 == 0) goto Lc
            int r5 = r4.start()
            int r6 = r4.end()
            java.lang.Class<android.text.style.ImageSpan> r7 = android.text.style.ImageSpan.class
            java.lang.Object[] r5 = r12.getSpans(r5, r6, r7)
            android.text.style.ImageSpan[] r5 = (android.text.style.ImageSpan[]) r5
            int r6 = r5.length
            r7 = 0
        L3a:
            if (r7 >= r6) goto L58
            r8 = r5[r7]
            int r9 = r12.getSpanStart(r8)
            int r10 = r4.start()
            if (r9 < r10) goto L22
            int r9 = r12.getSpanEnd(r8)
            int r10 = r4.end()
            if (r9 > r10) goto L22
            r12.removeSpan(r8)
            int r7 = r7 + 1
            goto L3a
        L58:
            java.lang.Object r2 = r3.getValue()
            boolean r5 = r2 instanceof java.lang.String
            r6 = 33
            if (r5 == 0) goto L95
            r5 = r2
            java.lang.String r5 = (java.lang.String) r5
            java.lang.String r7 = "http"
            boolean r7 = r5.startsWith(r7)
            if (r7 != 0) goto L95
            java.io.File r2 = new java.io.File
            r2.<init>(r5)
            boolean r5 = r2.exists()
            if (r5 == 0) goto L94
            boolean r5 = r2.isDirectory()
            if (r5 == 0) goto L7f
            goto L94
        L7f:
            android.text.style.ImageSpan r5 = new android.text.style.ImageSpan
            android.net.Uri r2 = android.net.Uri.fromFile(r2)
            r5.<init>(r11, r2)
            int r2 = r4.start()
            int r7 = r4.end()
            r12.setSpan(r5, r2, r7, r6)
            goto Lab
        L94:
            return r1
        L95:
            android.text.style.ImageSpan r5 = new android.text.style.ImageSpan
            java.lang.Integer r2 = (java.lang.Integer) r2
            int r2 = r2.intValue()
            r5.<init>(r11, r2)
            int r2 = r4.start()
            int r7 = r4.end()
            r12.setSpan(r5, r2, r7, r6)
        Lab:
            r2 = 1
            goto L22
        Lae:
            return r2
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.emoj.EmojUtils.addEmojData(android.content.Context, android.text.Spannable):boolean");
    }

    public static Spannable getEmojSpannableText(Context context, CharSequence charSequence) {
        Spannable spannableNewSpannable = spannableFactory.newSpannable(charSequence);
        addEmojData(context, spannableNewSpannable);
        return spannableNewSpannable;
    }

    public static boolean containsKey(String str) {
        Iterator<Map.Entry<Pattern, Object>> it = emoticons.entrySet().iterator();
        while (it.hasNext()) {
            if (it.next().getKey().matcher(str).find()) {
                return true;
            }
        }
        return false;
    }

    public static int getEmojSpannableSize() {
        return emoticons.size();
    }
}
