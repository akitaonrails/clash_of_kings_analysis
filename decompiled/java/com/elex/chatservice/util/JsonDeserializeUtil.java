package com.elex.chatservice.util;

import com.alibaba.fastjson.JSON;

/* JADX INFO: loaded from: classes3.dex */
public class JsonDeserializeUtil {
    public static <T> T jsonToMailData(String str, Class<T> cls) {
        try {
            return (T) JSON.parseObject(str, cls);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }
}
