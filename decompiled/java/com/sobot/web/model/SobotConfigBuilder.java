package com.sobot.web.model;

import java.io.Serializable;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public class SobotConfigBuilder implements Serializable {
    private String agentid;
    private String color;
    private String companyId;
    private Map<String, String> customer_fields;
    private String email;
    private String face;
    private String groupid;
    private String is_vip;
    private String local;
    private Map<String, String> params;
    private String partnerid;
    private String qq;
    private String realname;
    private String remark;
    private String robotid;
    private String tel;
    private String type;
    private String uname;
    private String vip_level;

    public String getCompanyId() {
        return this.companyId;
    }

    public void setCompanyId(String str) {
        this.companyId = str;
    }

    public String getLocal() {
        return this.local;
    }

    public void setLocal(String str) {
        this.local = str;
    }

    public String getPartnerid() {
        return this.partnerid;
    }

    public void setPartnerid(String str) {
        this.partnerid = str;
    }

    public String getRobotid() {
        return this.robotid;
    }

    public void setRobotid(String str) {
        this.robotid = str;
    }

    public String getQq() {
        return this.qq;
    }

    public void setQq(String str) {
        this.qq = str;
    }

    public String getRemark() {
        return this.remark;
    }

    public void setRemark(String str) {
        this.remark = str;
    }

    public String getFace() {
        return this.face;
    }

    public void setFace(String str) {
        this.face = str;
    }

    public Map<String, String> getParams() {
        return this.params;
    }

    public void setParams(Map<String, String> map) {
        this.params = map;
    }

    public String getGroupid() {
        return this.groupid;
    }

    public void setGroupid(String str) {
        this.groupid = str;
    }

    public String getUname() {
        return this.uname;
    }

    public void setUname(String str) {
        this.uname = str;
    }

    public String getRealname() {
        return this.realname;
    }

    public void setRealname(String str) {
        this.realname = str;
    }

    public String getTel() {
        return this.tel;
    }

    public void setTel(String str) {
        this.tel = str;
    }

    public String getEmail() {
        return this.email;
    }

    public void setEmail(String str) {
        this.email = str;
    }

    public String getIs_vip() {
        return this.is_vip;
    }

    public void setIs_vip(String str) {
        this.is_vip = str;
    }

    public String getVip_level() {
        return this.vip_level;
    }

    public void setVip_level(String str) {
        this.vip_level = str;
    }

    public Map<String, String> getCustomer_fields() {
        return this.customer_fields;
    }

    public void setCustomer_fields(Map<String, String> map) {
        this.customer_fields = map;
    }

    public String getType() {
        return this.type;
    }

    public void setType(String str) {
        this.type = str;
    }

    public String getColor() {
        return this.color;
    }

    public void setColor(String str) {
        this.color = str;
    }

    public String getAgentid() {
        return this.agentid;
    }

    public void setAgentid(String str) {
        this.agentid = str;
    }
}
