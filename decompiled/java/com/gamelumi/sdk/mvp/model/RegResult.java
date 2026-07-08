package com.gamelumi.sdk.mvp.model;

import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class RegResult {
    private MemberInfo memberInfo;
    private String resCode;
    private String resMsg;
    private String sign;

    public static List<RegResult> arrayRegResultFromData(String str) {
        return (List) new Gson().fromJson(str, new TypeToken<ArrayList<RegResult>>() { // from class: com.gamelumi.sdk.mvp.model.RegResult.1
        }.getType());
    }

    public String getResCode() {
        return this.resCode;
    }

    public void setResCode(String str) {
        this.resCode = str;
    }

    public String getResMsg() {
        return this.resMsg;
    }

    public void setResMsg(String str) {
        this.resMsg = str;
    }

    public String getSign() {
        return this.sign;
    }

    public void setSign(String str) {
        this.sign = str;
    }

    public MemberInfo getMemberInfo() {
        return this.memberInfo;
    }

    public void setMemberInfo(MemberInfo memberInfo) {
        this.memberInfo = memberInfo;
    }
}
