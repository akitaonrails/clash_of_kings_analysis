package com.gamelumi.sdk.mvp.model;

import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;
import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class MemberInfo implements Serializable {
    private Object createTime;
    private String email;
    private String fullName;
    private String loginId;
    private String loginPwd;
    private String memberNo;
    private Object status;
    private String telphone;
    private Object updateTime;
    private String userType;

    public static List<MemberInfo> arrayMemberInfoBeanFromData(String str) {
        return (List) new Gson().fromJson(str, new TypeToken<ArrayList<MemberInfo>>() { // from class: com.gamelumi.sdk.mvp.model.MemberInfo.1
        }.getType());
    }

    public String getMemberNo() {
        return this.memberNo;
    }

    private void setMemberNo(String str) {
        this.memberNo = str;
    }

    public String getLoginId() {
        return this.loginId;
    }

    private void setLoginId(String str) {
        this.loginId = str;
    }

    public String getLoginPwd() {
        return this.loginPwd;
    }

    private void setLoginPwd(String str) {
        this.loginPwd = str;
    }

    public String getFullName() {
        return this.fullName;
    }

    private void setFullName(String str) {
        this.fullName = str;
    }

    public String getEmail() {
        return this.email;
    }

    private void setEmail(String str) {
        this.email = str;
    }

    public String getTelphone() {
        return this.telphone;
    }

    private void setTelphone(String str) {
        this.telphone = str;
    }

    public Object getStatus() {
        return this.status;
    }

    private void setStatus(Object obj) {
        this.status = obj;
    }

    public String getUserType() {
        return this.userType;
    }

    private void setUserType(String str) {
        this.userType = str;
    }

    public Object getCreateTime() {
        return this.createTime;
    }

    private void setCreateTime(Object obj) {
        this.createTime = obj;
    }

    public Object getUpdateTime() {
        return this.updateTime;
    }

    private void setUpdateTime(Object obj) {
        this.updateTime = obj;
    }
}
