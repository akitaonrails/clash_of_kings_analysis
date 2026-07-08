package net.util;

import java.util.Arrays;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public class MapFlattener {
    public static JSONObject flattenToJson(Map<String, Object> map) {
        return new JSONObject(flattenToMap(map));
    }

    public static Map<String, String> flattenToMap(Map<String, Object> map) {
        if (map == null) {
            return Collections.emptyMap();
        }
        LinkedHashMap linkedHashMap = new LinkedHashMap();
        flattenInternal(map, linkedHashMap);
        return linkedHashMap;
    }

    private static void flattenInternal(Map<String, Object> map, Map<String, String> map2) {
        for (Map.Entry<String, Object> entry : map.entrySet()) {
            String key = entry.getKey();
            Object value = entry.getValue();
            if (value == null) {
                map2.put(key, "");
            } else if (value instanceof Map) {
                flattenInternal((Map) value, map2);
            } else if (value instanceof List) {
                map2.put(key, joinList((List) value, ","));
            } else if (value.getClass().isArray()) {
                map2.put(key, joinList(Arrays.asList((Object[]) value), ","));
            } else {
                map2.put(key, String.valueOf(value));
            }
        }
    }

    private static String joinList(List<?> list, String str) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) {
                sb.append(str);
            }
            sb.append(list.get(i));
        }
        return sb.toString();
    }
}
