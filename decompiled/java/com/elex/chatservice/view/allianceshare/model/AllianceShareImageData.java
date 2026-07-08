package com.elex.chatservice.view.allianceshare.model;

import com.alibaba.fastjson.annotation.JSONField;
import com.elex.chatservice.view.allianceshare.util.AllianceShareManager;
import java.io.Serializable;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class AllianceShareImageData implements Serializable {
    private static final long serialVersionUID = 7411537046112373381L;
    private String h;
    private transient boolean hasOpenDetail = false;
    private String url;
    private String w;

    public String getUrl() {
        return this.url;
    }

    public void setUrl(String str) {
        this.url = str;
    }

    public String getW() {
        return this.w;
    }

    public void setW(String str) {
        this.w = str;
    }

    public String getH() {
        return this.h;
    }

    public void setH(String str) {
        this.h = str;
    }

    @JSONField(serialize = false)
    public String getLocalPath() {
        if (StringUtils.isNotEmpty(this.url)) {
            return AllianceShareManager.getInstance().getLocalAllianceShareImagePath(this.url);
        }
        return "";
    }

    @JSONField(serialize = false)
    public String getLocalThumbPath() {
        if (StringUtils.isNotEmpty(this.url)) {
            return AllianceShareManager.getInstance().getLocalAllianceShareImageThumbPath(this.url);
        }
        return "";
    }

    @JSONField(serialize = false)
    public String getServerPath() {
        if (StringUtils.isNotEmpty(this.url)) {
            return AllianceShareManager.getInstance().getServerAllianceShareImagePath(this.url);
        }
        return "";
    }

    @JSONField(serialize = false)
    public String getServerThumbPath() {
        if (StringUtils.isNotEmpty(this.url)) {
            return AllianceShareManager.getInstance().getServerAllianceShareImageThumbPath(this.url);
        }
        return "";
    }

    @JSONField(serialize = false)
    public int getWidth() {
        if (StringUtils.isNumeric(this.w)) {
            return Integer.parseInt(this.w);
        }
        return 0;
    }

    @JSONField(serialize = false)
    public int getHeight() {
        if (StringUtils.isNumeric(this.h)) {
            return Integer.parseInt(this.h);
        }
        return 0;
    }

    @JSONField(serialize = false)
    public boolean hasOpenDetail() {
        return this.hasOpenDetail;
    }

    @JSONField(serialize = false)
    public void setOpenDetail(boolean z) {
        this.hasOpenDetail = z;
    }
}
