package com.naver.glink.android.sdk.a;

import android.content.Context;
import android.text.TextUtils;
import com.elex.ecg.chatui.helper.MessageSpanList;
import com.naver.glink.android.sdk.R;
import net.sf.json.util.JSONUtils;
import org.slf4j.Marker;

/* JADX INFO: compiled from: StringUtils.java */
/* JADX INFO: loaded from: classes5.dex */
public class l {
    public static boolean a(String str) {
        return TextUtils.isEmpty(str) || TextUtils.isEmpty(str.replaceAll("\\s+", ""));
    }

    public static String a(Context context, int i) {
        String string = context.getString(R.string.count_format, Integer.valueOf(Math.min(i, MessageSpanList.ALLIANCE_ALL_COLOR_INDEX)));
        if (i <= 9999) {
            return string;
        }
        return string + Marker.ANY_NON_NULL_MARKER;
    }

    public static String b(String str) {
        return TextUtils.isEmpty(str) ? str : str.replace("&lt;", "<").replace("&gt;", ">").replace("&amp;", "&").replace("&#39;", "\\").replace("&quot;", JSONUtils.DOUBLE_QUOTE);
    }
}
