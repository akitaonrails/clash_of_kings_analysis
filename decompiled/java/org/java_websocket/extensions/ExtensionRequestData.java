package org.java_websocket.extensions;

import java.util.LinkedHashMap;
import java.util.Map;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes7.dex */
public class ExtensionRequestData {
    public static final String EMPTY_VALUE = "";
    private String extensionName;
    private Map<String, String> extensionParameters = new LinkedHashMap();

    private ExtensionRequestData() {
    }

    public static ExtensionRequestData parseExtensionRequest(String str) {
        String strTrim;
        ExtensionRequestData extensionRequestData = new ExtensionRequestData();
        String[] strArrSplit = str.split(";");
        extensionRequestData.extensionName = strArrSplit[0].trim();
        for (int i = 1; i < strArrSplit.length; i++) {
            String[] strArrSplit2 = strArrSplit[i].split("=");
            if (strArrSplit2.length <= 1) {
                strTrim = "";
            } else {
                strTrim = strArrSplit2[1].trim();
                if ((strTrim.startsWith(JSONUtils.DOUBLE_QUOTE) && strTrim.endsWith(JSONUtils.DOUBLE_QUOTE)) || (strTrim.startsWith(JSONUtils.SINGLE_QUOTE) && strTrim.endsWith(JSONUtils.SINGLE_QUOTE) && strTrim.length() > 2)) {
                    strTrim = strTrim.substring(1, strTrim.length() - 1);
                }
            }
            extensionRequestData.extensionParameters.put(strArrSplit2[0].trim(), strTrim);
        }
        return extensionRequestData;
    }

    public String getExtensionName() {
        return this.extensionName;
    }

    public Map<String, String> getExtensionParameters() {
        return this.extensionParameters;
    }
}
