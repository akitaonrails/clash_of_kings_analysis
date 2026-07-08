package com.alibaba.fastjson.support.odps.udf;

import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONPath;
import com.alibaba.fastjson.serializer.SerializeConfig;
import com.aliyun.odps.udf.UDF;

/* JADX INFO: loaded from: classes.dex */
public class JSONContains extends UDF {
    public JSONContains() {
        SerializeConfig.getGlobalInstance().setAsmEnable(false);
    }

    public Boolean evaluate(String str, String str2) throws Exception {
        return Boolean.valueOf(JSONPath.contains(JSON.parse(str), str2));
    }
}
