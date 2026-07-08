package com.elex.timeline.model;

import android.text.TextUtils;
import com.elex.chatservice.model.LanguageManager;
import com.elex.timeline.manager.UserManager;
import com.elex.timeline.utils.TimeLineLanguageKeys;
import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
@JsonIgnoreProperties(ignoreUnknown = true)
public class HeadBox extends BaseModel implements Serializable {

    @JsonIgnore
    private String boxId;
    private String boxName;
    private String buttonTitle;
    private String clickButtonTips;
    private int getWay;
    private String imagePath;

    @JsonIgnore
    private boolean lock = true;
    private String lockIcon;
    private long onlineTime;
    private int showOrder;
    private String topicId;

    @JsonIgnore
    private boolean use;

    public boolean isTimeout() {
        return false;
    }

    public boolean canClick() {
        return (TextUtils.isEmpty(this.topicId) && TextUtils.isEmpty(this.clickButtonTips)) ? false : true;
    }

    public String getBoxName() {
        return LanguageManager.getLangByKey(this.boxName);
    }

    public void setBoxId(String str) {
        this.boxId = str;
    }

    public String getBoxId() {
        return this.boxId;
    }

    public boolean isUse() {
        User user = UserManager.getInstance().user;
        if (user == null || TextUtils.isEmpty(user.getHeadBoxImagePath()) || TextUtils.isEmpty(this.imagePath)) {
            return false;
        }
        return user.getHeadBoxImagePath().equals(this.imagePath);
    }

    public boolean isLock() {
        return this.lock;
    }

    public void setLock(boolean z) {
        this.lock = z;
    }

    public void setBoxName(String str) {
        this.boxName = str;
    }

    public String getButtonTitle() {
        return this.buttonTitle;
    }

    public void setButtonTitle(String str) {
        this.buttonTitle = str;
    }

    public String getImagePath() {
        return this.imagePath;
    }

    public void setImagePath(String str) {
        this.imagePath = str;
    }

    public String getLockIcon() {
        return this.lockIcon;
    }

    public void setLockIcon(String str) {
        this.lockIcon = str;
    }

    public long getOnlineTime() {
        return this.onlineTime;
    }

    public void setOnlineTime(long j) {
        this.onlineTime = j;
    }

    public int getShowOrder() {
        return this.showOrder;
    }

    public void setShowOrder(int i) {
        this.showOrder = i;
    }

    public String getTopicId() {
        return this.topicId;
    }

    public void setTopicId(String str) {
        this.topicId = str;
    }

    public String getButtonText() {
        if (isLock()) {
            return LanguageManager.getLangByKey(getButtonTitle()) + ">";
        }
        if (isUse()) {
            return LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_HEAD_USING);
        }
        return LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_HEAD_USED);
    }

    public int getGetWay() {
        return this.getWay;
    }

    public void setGetWay(int i) {
        this.getWay = i;
    }

    public boolean isFree() {
        return this.getWay == 0;
    }

    public String getClickButtonTips() {
        return LanguageManager.getLangByKey(this.clickButtonTips);
    }

    public void setClickButtonTips(String str) {
        this.clickButtonTips = str;
    }
}
