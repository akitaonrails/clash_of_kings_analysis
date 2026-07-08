package com.elex.chatservice.model;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class PicUpdateConfig {
    private List<String> update;
    private int version;

    public int getVersion() {
        return this.version;
    }

    public void setVersion(int i) {
        this.version = i;
    }

    public List<String> getUpdate() {
        return this.update;
    }

    public void setUpdate(List<String> list) {
        this.update = list;
    }
}
