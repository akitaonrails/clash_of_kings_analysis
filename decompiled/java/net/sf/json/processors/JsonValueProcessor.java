package net.sf.json.processors;

import net.sf.json.JsonConfig;

/* JADX INFO: loaded from: classes6.dex */
public interface JsonValueProcessor {
    Object processArrayValue(Object obj, JsonConfig jsonConfig);

    Object processObjectValue(String str, Object obj, JsonConfig jsonConfig);
}
