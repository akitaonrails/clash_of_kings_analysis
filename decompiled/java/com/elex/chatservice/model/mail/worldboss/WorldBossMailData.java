package com.elex.chatservice.model.mail.worldboss;

import com.alibaba.fastjson.JSON;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.util.LogUtil;

/* JADX INFO: loaded from: classes3.dex */
public class WorldBossMailData extends MailData {
    private WorldBossMailContents detail;

    public WorldBossMailContents getDetail() {
        return this.detail;
    }

    public void setDetail(WorldBossMailContents worldBossMailContents) {
        this.detail = worldBossMailContents;
    }

    @Override // com.elex.chatservice.model.mail.MailData
    public void parseContents() {
        super.parseContents();
        String str = "";
        if (getContents().equals("")) {
            return;
        }
        try {
            this.detail = (WorldBossMailContents) JSON.parseObject(getContents(), WorldBossMailContents.class);
            this.hasMailOpend = true;
            if (this.detail == null || this.needParseByForce || this.detail.getAttList() == null || this.detail.getAttList().size() <= 0) {
                return;
            }
            int i = 0;
            while (true) {
                if (i >= this.detail.getAttList().size()) {
                    break;
                }
                AttListParams attListParams = this.detail.getAttList().get(i);
                if (attListParams != null) {
                    String name = attListParams.getName();
                    if (attListParams.getLeader() == 1 && name != null) {
                        str = name;
                        break;
                    }
                }
                i++;
            }
            this.contentText = LanguageManager.getLangByKey("137450", str);
            if (this.contentText.length() > 50) {
                this.contentText = this.contentText.substring(0, 50);
                this.contentText += "...";
            }
        } catch (Exception unused) {
            LogUtil.trackMessage("[WorldBossMailContents parseContents error]: contents:" + getContents());
        }
    }
}
