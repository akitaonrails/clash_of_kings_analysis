package com.gamelumi.sdk.mvp.model;

/* JADX INFO: loaded from: classes3.dex */
public class RoleInfo {
    private String gameName;
    private String id;
    private String name;
    private String server;

    public RoleInfo() {
    }

    public RoleInfo(String str, String str2, String str3, String str4) {
        this.name = str;
        this.server = str2;
        this.gameName = str3;
        this.id = str4;
    }

    public String getName() {
        return this.name;
    }

    public void setName(String str) {
        this.name = str;
    }

    public String getServer() {
        return this.server;
    }

    public void setServer(String str) {
        this.server = str;
    }

    public String getGameName() {
        return this.gameName;
    }

    public void setGameName(String str) {
        this.gameName = str;
    }

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public String toString() {
        return "RoleInfo{name='" + this.name + "', server='" + this.server + "', gameName='" + this.gameName + "', id='" + this.id + "'}";
    }
}
