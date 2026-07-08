package com.ksyun.ks3.util;

import com.loopj.android.http.RequestParams;
import java.util.Map;
import org.apache.http.Header;
import org.apache.http.HeaderElement;
import org.apache.http.ParseException;

/* JADX INFO: loaded from: classes5.dex */
public class ModelUtil {
    public static Header[] convertHeaderArray(Map<String, String> map) {
        Header[] headerArr = new Header[map.size()];
        int i = 0;
        for (final Map.Entry<String, String> entry : map.entrySet()) {
            headerArr[i] = new Header() { // from class: com.ksyun.ks3.util.ModelUtil.1
                @Override // org.apache.http.Header
                public HeaderElement[] getElements() throws ParseException {
                    return null;
                }

                @Override // org.apache.http.Header
                public String getValue() {
                    return (String) entry.getValue();
                }

                @Override // org.apache.http.Header
                public String getName() {
                    return (String) entry.getKey();
                }
            };
            i++;
        }
        return headerArr;
    }

    public static RequestParams convertRequsetParams(Map<String, String> map) {
        return new RequestParams(map);
    }
}
