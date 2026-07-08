package com.elex.chatservice.util;

/* JADX INFO: loaded from: classes3.dex */
public class TranlateText {
    private String trans = "";
    private String orig = "";

    public String toString() {
        return "[TranlateText:]  trans: " + this.trans + " orig: " + this.orig;
    }

    public String getTrans() {
        return this.trans;
    }

    public void setTrans(String str) {
        this.trans = str;
    }

    public String getOrig() {
        return this.orig;
    }

    public void setOrig(String str) {
        this.orig = str;
    }
}
