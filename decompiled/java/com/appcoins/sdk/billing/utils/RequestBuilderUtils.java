package com.appcoins.sdk.billing.utils;

import com.appcoins.sdk.core.logger.Logger;
import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.util.List;
import java.util.Map;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes.dex */
public class RequestBuilderUtils {
    public static String buildUrl(String baseUrl, String endPoint, List<String> paths, Map<String, String> queries) {
        boolean zIsEmpty = queries.isEmpty();
        if (endPoint == null) {
            endPoint = "";
        }
        StringBuilder sb = new StringBuilder(baseUrl + endPoint);
        for (String str : paths) {
            if (str != null) {
                buildPath(str, sb);
            }
        }
        if (!zIsEmpty) {
            sb.append("?");
        }
        for (Map.Entry<String, String> entry : queries.entrySet()) {
            if (entry.getValue() != null && entry.getKey() != null) {
                buildQuery(entry, sb);
            }
        }
        if (!zIsEmpty) {
            sb.deleteCharAt(sb.length() - 1);
        }
        return sb.toString();
    }

    private static void buildQuery(Map.Entry<String, String> entry, StringBuilder urlBuilder) {
        String strEncode;
        String strEncode2 = "";
        try {
            strEncode = URLEncoder.encode(entry.getKey(), "utf-8");
        } catch (UnsupportedEncodingException e) {
            e = e;
            strEncode = "";
        }
        try {
            strEncode2 = URLEncoder.encode(entry.getValue(), "utf-8");
        } catch (UnsupportedEncodingException e2) {
            e = e2;
            Logger.logError("Failed to build query: " + e);
        }
        urlBuilder.append(strEncode);
        urlBuilder.append("=");
        urlBuilder.append(strEncode2);
        urlBuilder.append("&");
    }

    private static void buildPath(String path, StringBuilder urlBuilder) {
        String strEncode;
        try {
            strEncode = URLEncoder.encode(path, "utf-8");
        } catch (UnsupportedEncodingException e) {
            Logger.logError("Failed to build path: " + e);
            strEncode = "";
        }
        String strReplaceAll = strEncode.replaceAll("%3D", "=");
        urlBuilder.append("/");
        urlBuilder.append(strReplaceAll);
    }

    public static String buildBody(Map<String, Object> bodyKeys) {
        StringBuilder sb = new StringBuilder("{");
        if (bodyKeys != null) {
            for (Map.Entry<String, Object> entry : bodyKeys.entrySet()) {
                if (entry.getValue() != null) {
                    String string = entry.getValue().toString();
                    if (isString(entry.getValue())) {
                        string = JSONUtils.DOUBLE_QUOTE + string + JSONUtils.DOUBLE_QUOTE;
                    }
                    if (isMap(entry.getValue())) {
                        string = buildBody((Map) entry.getValue());
                    }
                    sb.append(JSONUtils.DOUBLE_QUOTE);
                    sb.append(entry.getKey());
                    sb.append("\":");
                    sb.append(string);
                    sb.append(",");
                }
            }
            if (!bodyKeys.isEmpty()) {
                sb.deleteCharAt(sb.length() - 1);
            }
        }
        sb.append("}");
        return sb.toString();
    }

    private static boolean isMap(Object value) {
        return value instanceof Map;
    }

    private static boolean isString(Object value) {
        if (value instanceof String) {
            String str = (String) value;
            if (!str.contains("{") && !str.contains("[")) {
                return true;
            }
        }
        return false;
    }
}
