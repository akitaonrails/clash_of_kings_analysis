package com.elex.chatservice.view.allianceshare.model;

import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class AllianceShareComment implements Comparable<AllianceShareComment> {
    private String at;
    private AllianceShareAuthority authority;
    private String fid;
    private String id;
    private String msg;
    private String sender;
    private int status;
    private long time;
    private int type;

    public String getAt() {
        return this.at;
    }

    public void setAt(String str) {
        this.at = str;
    }

    public AllianceShareAuthority getAuthority() {
        return this.authority;
    }

    public void setAuthority(AllianceShareAuthority allianceShareAuthority) {
        this.authority = allianceShareAuthority;
    }

    public String getFid() {
        return this.fid;
    }

    public void setFid(String str) {
        this.fid = str;
    }

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public String getMsg() {
        return this.msg;
    }

    public void setMsg(String str) {
        this.msg = str;
    }

    public String getSender() {
        return this.sender;
    }

    public void setSender(String str) {
        this.sender = str;
    }

    public int getStatus() {
        return this.status;
    }

    public void setStatus(int i) {
        this.status = i;
    }

    public long getTime() {
        return this.time;
    }

    public void setTime(long j) {
        this.time = j;
    }

    public int getType() {
        return this.type;
    }

    public void setType(int i) {
        this.type = i;
    }

    public boolean isComment() {
        return this.type == 102;
    }

    public boolean isLike() {
        return this.type == 101;
    }

    public UserInfo getUser() {
        UserManager.checkUser(this.sender, "", 0);
        return UserManager.getInstance().getUser(this.sender);
    }

    public UserInfo getAtUser() {
        UserManager.checkUser(this.at, "", 0);
        return UserManager.getInstance().getUser(this.at);
    }

    public String getName() {
        if (getUser() != null) {
            return getUser().userName;
        }
        return this.sender;
    }

    public String getAtName() {
        if (getAtUser() != null) {
            return getAtUser().userName;
        }
        return this.at;
    }

    public boolean isSelfAllianceShareComment() {
        if (StringUtils.isEmpty(UserManager.getInstance().getCurrentUserId()) || StringUtils.isEmpty(this.sender)) {
            return false;
        }
        return UserManager.getInstance().getCurrentUserId().equals(this.sender);
    }

    public String getVipLabel() {
        return getVip() + " ";
    }

    public String getVip() {
        if (getUser() != null) {
            return getUser().getVipInfo();
        }
        return "";
    }

    public String getAllianceLabel() {
        if (isInAlliance()) {
            return "(" + getASN() + ") ";
        }
        return "";
    }

    public boolean isInAlliance() {
        return !getASN().equals("");
    }

    public String getASN() {
        if (getUser() != null) {
            return getUser().asn;
        }
        return "";
    }

    public String getHeadPic() {
        if (getUser() != null) {
            return getUser().headPic;
        }
        return "";
    }

    @Override // java.lang.Comparable
    public int compareTo(AllianceShareComment allianceShareComment) {
        if (allianceShareComment == null) {
            return 0;
        }
        long time = this.time - allianceShareComment.getTime();
        if (time > 0) {
            return 1;
        }
        return time < 0 ? -1 : 0;
    }
}
