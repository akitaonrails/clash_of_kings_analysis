package com.alibaba.fastjson.support.odps.udf;

import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONPath;
import com.alibaba.fastjson.serializer.SerializeConfig;
import com.aliyun.odps.udf.UDF;

/* JADX INFO: loaded from: classes.dex */
public class JSONExtract extends UDF {
    public JSONExtract() {
        SerializeConfig.getGlobalInstance().setAsmEnable(false);
    }

    public String evaluate(String str, String str2) throws Exception {
        return JSON.toJSONString(JSONPath.eval(JSON.parse(str), str2));
    }
}
