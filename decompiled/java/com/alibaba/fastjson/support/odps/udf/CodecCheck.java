package com.alibaba.fastjson.support.odps.udf;

import com.alibaba.fastjson.JSON;
import com.aliyun.odps.udf.UDF;
import com.parse.ParseException;

/* JADX INFO: loaded from: classes.dex */
public class CodecCheck extends UDF {
    public String evaluate() throws Exception {
        A a2 = new A();
        a2.setId(ParseException.INVALID_ACL);
        a2.setName("xxx");
        JSON.parseObject(JSON.toJSONString(a2), A.class);
        return "ok";
    }

    public static class A {
        private int id;
        private String name;

        public int getId() {
            return this.id;
        }

        public void setId(int i) {
            this.id = i;
        }

        public String getName() {
            return this.name;
        }

        public void setName(String str) {
            this.name = str;
        }
    }
}
