package com.elex.chatservice.view.allianceshare.model;

import com.alibaba.fastjson.annotation.JSONField;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class AllianceShareInfo implements Comparable<AllianceShareInfo> {
    private String at;
    private AllianceShareAuthority authority;
    private List<AllianceShareComment> comment;
    private List<AllianceShareImageData> data;
    private String fid;
    private String id;
    private List<AllianceShareComment> like;
    private String msg;
    private int newComment = 0;
    private transient String readableTime = "";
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

    public List<AllianceShareImageData> getData() {
        return this.data;
    }

    public void setData(List<AllianceShareImageData> list) {
        this.data = list;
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

    @JSONField(serialize = false)
    public String getReadableTime() {
        if (StringUtils.isEmpty(this.readableTime) || TimeManager.getInstance().getCurrentTime() - TimeManager.getTimeInS(this.time) < 3600) {
            this.readableTime = TimeManager.getReadableTime(this.time);
        }
        return this.readableTime;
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

    public List<AllianceShareComment> getComment() {
        return this.comment;
    }

    public void setComment(List<AllianceShareComment> list) {
        this.comment = list;
    }

    public List<AllianceShareComment> getLike() {
        return this.like;
    }

    public void setLike(List<AllianceShareComment> list) {
        this.like = list;
    }

    public int getNewComment() {
        return this.newComment;
    }

    public void setNewComment(int i) {
        this.newComment = i;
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

    public UserInfo getUser() {
        UserManager.checkUser(this.sender, "", 0);
        return UserManager.getInstance().getUser(this.sender);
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

    public String getName() {
        if (getUser() != null) {
            return getUser().userName;
        }
        return this.sender;
    }

    public String getHeadPic() {
        if (getUser() != null) {
            return getUser().headPic;
        }
        return "";
    }

    public boolean isKingInfo() {
        return StringUtils.isNotEmpty(this.sender) && StringUtils.isNotEmpty(ChatServiceController.kingUid) && ChatServiceController.kingUid.equals(this.sender);
    }

    public boolean isSelfAllianceShare() {
        if (StringUtils.isEmpty(UserManager.getInstance().getCurrentUserId()) || StringUtils.isEmpty(this.sender)) {
            return false;
        }
        return UserManager.getInstance().getCurrentUserId().equals(this.sender);
    }

    public boolean hasLiked() {
        List<AllianceShareComment> list = this.like;
        if (list == null || list.size() <= 0) {
            return false;
        }
        for (AllianceShareComment allianceShareComment : this.like) {
            if (allianceShareComment != null && allianceShareComment.isSelfAllianceShareComment()) {
                return true;
            }
        }
        return false;
    }

    @Override // java.lang.Comparable
    public int compareTo(AllianceShareInfo allianceShareInfo) {
        if (allianceShareInfo == null) {
            return 0;
        }
        long time = allianceShareInfo.getTime() - this.time;
        if (time > 0) {
            return 1;
        }
        return time < 0 ? -1 : 0;
    }

    public String getSelfLikeId() {
        List<AllianceShareComment> list = this.like;
        if (list != null && list.size() > 0) {
            for (AllianceShareComment allianceShareComment : this.like) {
                if (allianceShareComment != null && allianceShareComment.isSelfAllianceShareComment()) {
                    return allianceShareComment.getId();
                }
            }
            return "";
        }
        return "";
    }
}
