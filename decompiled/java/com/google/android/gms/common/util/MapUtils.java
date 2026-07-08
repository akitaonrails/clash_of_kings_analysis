package com.google.android.gms.common.util;

import com.amazonaws.services.s3.internal.Constants;
import java.util.HashMap;
import net.sf.json.util.JSONUtils;

/* JADX INFO: compiled from: com.google.android.gms:play-services-basement@@18.2.0 */
/* JADX INFO: loaded from: classes3.dex */
public class MapUtils {
    public static void writeStringMapToJson(StringBuilder sb, HashMap<String, String> map) {
        sb.append("{");
        boolean z = true;
        for (String str : map.keySet()) {
            if (!z) {
                sb.append(",");
            }
            String str2 = map.get(str);
            sb.append(JSONUtils.DOUBLE_QUOTE);
            sb.append(str);
            sb.append("\":");
            if (str2 == null) {
                sb.append(Constants.NULL_VERSION_ID);
            } else {
                sb.append(JSONUtils.DOUBLE_QUOTE);
                sb.append(str2);
                sb.append(JSONUtils.DOUBLE_QUOTE);
            }
            z = false;
        }
        sb.append("}");
    }
}
