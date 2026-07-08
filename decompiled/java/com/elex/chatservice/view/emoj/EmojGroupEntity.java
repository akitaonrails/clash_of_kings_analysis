package com.elex.chatservice.view.emoj;

import com.alibaba.fastjson.annotation.JSONField;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.EmojSubscribeManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.downzip.DownLoadEntity;
import com.elex.chatservice.view.emoj.EmojIcon;
import com.google.firebase.analytics.FirebaseAnalytics;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class EmojGroupEntity {
    private String description;
    private List<EmojIcon> details;
    private transient DownLoadEntity downLoadEntity;
    private long endTime;
    private String groupId;
    private transient int icon;
    private String imageUrlPrefix;
    private String name;
    private String price;
    private transient String priceText;
    private transient int progress;
    private transient EmojIcon.Type type;

    @JSONField(serialize = false)
    public DownLoadEntity getDownLoadEntity() {
        return this.downLoadEntity;
    }

    @JSONField(serialize = false)
    public void setDownLoadEntity(DownLoadEntity downLoadEntity) {
        this.downLoadEntity = downLoadEntity;
    }

    @JSONField(serialize = false)
    public void setDownLoadEntity(boolean z) {
        if (this.downLoadEntity == null) {
            if (SwitchManager.isEnable(Constant.CHAT_EMOJI_SUBSCRIBE_OPT)) {
                String str = this.groupId;
                this.downLoadEntity = new DownLoadEntity(str, EmojSubscribeManager.getEmojZipCDNPath(str, this.imageUrlPrefix));
            } else {
                String str2 = this.groupId;
                this.downLoadEntity = new DownLoadEntity(str2, EmojSubscribeManager.getEmojZipCDNPath(str2));
            }
        }
        boolean zIsEmojGroupExist = EmojSubscribeManager.isEmojGroupExist(this.groupId);
        this.downLoadEntity.setStatus((z && zIsEmojGroupExist) ? DownLoadEntity.Status.FINISHED : DownLoadEntity.Status.WAITING);
        this.downLoadEntity.setDownloadPercent((z && zIsEmojGroupExist) ? 100 : 0);
    }

    @JSONField(serialize = false)
    public int getProgress() {
        return this.progress;
    }

    @JSONField(serialize = false)
    public void setProgress(int i) {
        this.progress = i;
    }

    @JSONField(serialize = false)
    public void setGroupId() {
        List<EmojIcon> list;
        this.type = EmojIcon.Type.BIG_EMOJ;
        if (StringUtils.isEmpty(this.groupId) || (list = this.details) == null || list.size() <= 0) {
            return;
        }
        getPriceText();
        for (EmojIcon emojIcon : this.details) {
            if (emojIcon != null) {
                emojIcon.setGroupId(this.groupId);
                emojIcon.setType(EmojIcon.Type.BIG_EMOJ);
            }
        }
    }

    public List<EmojIcon> getDetails() {
        return this.details;
    }

    public void setDetails(List<EmojIcon> list) {
        this.details = list;
    }

    public String getGroupId() {
        return this.groupId;
    }

    public void setGroupId(String str) {
        this.groupId = str;
    }

    public String getPrice() {
        return this.price;
    }

    public void setPrice(String str) {
        this.price = str;
    }

    public String getDescription() {
        return this.description;
    }

    public void setDescription(String str) {
        this.description = str;
    }

    public long getEndTime() {
        return this.endTime;
    }

    public void setEndTime(long j) {
        this.endTime = j;
    }

    public String getTabIconLocalPath() {
        return EmojSubscribeManager.getEmojTabLocalPath(this.groupId);
    }

    public String getTabIconCDNPath() {
        return EmojSubscribeManager.getEmojTabCDNPath(this.groupId);
    }

    public EmojGroupEntity() {
        this.imageUrlPrefix = "https://cok.eleximg.com/cok/config/chat_service_res/";
        this.priceText = "";
    }

    public EmojGroupEntity(int i, List<EmojIcon> list) {
        this.imageUrlPrefix = "https://cok.eleximg.com/cok/config/chat_service_res/";
        this.priceText = "";
        this.icon = i;
        this.details = list;
        this.type = EmojIcon.Type.NORMAL;
    }

    public EmojGroupEntity(int i, List<EmojIcon> list, EmojIcon.Type type) {
        this.imageUrlPrefix = "https://cok.eleximg.com/cok/config/chat_service_res/";
        this.priceText = "";
        this.icon = i;
        this.details = list;
        this.type = type;
    }

    public EmojGroupEntity(String str, String str2, String str3, String str4, List<EmojIcon> list) {
        this.imageUrlPrefix = "https://cok.eleximg.com/cok/config/chat_service_res/";
        this.priceText = "";
        this.groupId = str;
        this.details = list;
        this.name = str2;
        this.price = str3;
        this.description = str4;
        this.type = EmojIcon.Type.BIG_EMOJ;
    }

    @JSONField(serialize = false)
    public String getPriceText() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, FirebaseAnalytics.Param.PRICE, this.price, "priceText", this.priceText);
        if (StringUtils.isEmpty(this.priceText) && StringUtils.isNotEmpty(this.price)) {
            this.priceText = EmojSubscribeManager.getInstance().getExpressionPrice(this.price);
        }
        return this.priceText;
    }

    @JSONField(serialize = false)
    public int getIcon() {
        return this.icon;
    }

    @JSONField(serialize = false)
    public void setIcon(int i) {
        this.icon = i;
    }

    public String getName() {
        return this.name;
    }

    public void setName(String str) {
        this.name = str;
    }

    @JSONField(serialize = false)
    public EmojIcon.Type getType() {
        return this.type;
    }

    @JSONField(serialize = false)
    public void setType(EmojIcon.Type type) {
        this.type = type;
    }

    public void setImageUrlPrefix(String str) {
        this.imageUrlPrefix = str;
    }

    public String getImageUrlPrefix() {
        return this.imageUrlPrefix;
    }
}
