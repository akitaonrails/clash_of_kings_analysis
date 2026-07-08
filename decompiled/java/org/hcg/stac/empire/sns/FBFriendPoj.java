package org.hcg.stac.empire.sns;

/* JADX INFO: loaded from: classes7.dex */
public class FBFriendPoj {
    private boolean isChecked;
    private String picture;
    private String userid;
    private String username;

    public boolean isChecked() {
        return this.isChecked;
    }

    public void setChecked(boolean z) {
        this.isChecked = z;
    }

    public String getUserid() {
        return this.userid;
    }

    public void setUserid(String str) {
        this.userid = str;
    }

    public String getUsername() {
        return this.username;
    }

    public void setUsername(String str) {
        this.username = str;
    }

    public String getPicture() {
        return this.picture;
    }

    public void setPicture(String str) {
        this.picture = str;
    }

    public FBFriendPoj() {
    }

    public FBFriendPoj(String str, String str2) {
        this.userid = str;
        this.username = str2;
    }
}
