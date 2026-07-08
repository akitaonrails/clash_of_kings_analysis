package com.elex.timeline.model;

import android.text.TextUtils;
import com.elex.chatservice.model.LanguageManager;
import com.elex.timeline.utils.ColorCache;
import com.elex.timeline.utils.TopicUtils;
import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
@JsonIgnoreProperties(ignoreUnknown = true)
public class SpecialText implements Serializable {
    private String backGroundColor;
    private String canClickVersion;
    private int isDialog;
    private String text;
    private int textBold;
    private String textColor;
    private int underlineBold;
    private String underlineColor;

    @JsonIgnore
    private ColorCache textColorCache = new ColorCache();

    @JsonIgnore
    private ColorCache backgroundColorCache = new ColorCache();

    @JsonIgnore
    private ColorCache underlineColorCache = new ColorCache();

    public String getText() {
        if (isDialog()) {
            return LanguageManager.getLangByKey(this.text);
        }
        return this.text;
    }

    public void setText(String str) {
        this.text = str;
    }

    public boolean hasTextColor() {
        return !TextUtils.isEmpty(this.textColor);
    }

    public int getTextColor() {
        return this.textColorCache.getColor(this.textColor);
    }

    public void setTextColor(String str) {
        this.textColor = str;
    }

    public boolean isDialog() {
        return this.isDialog != 0;
    }

    public void setIsDialog(int i) {
        this.isDialog = i;
    }

    public String getCanClickVersion() {
        return this.canClickVersion;
    }

    public void setCanClickVersion(String str) {
        this.canClickVersion = str;
    }

    public boolean canClick() {
        return TopicUtils.canClick(this);
    }

    public boolean hasBackgroundColor() {
        return !TextUtils.isEmpty(this.backGroundColor);
    }

    public int getBackgroundColor() {
        return this.backgroundColorCache.getColor(this.backGroundColor);
    }

    public void setBackGroundColor(String str) {
        this.backGroundColor = str;
    }

    public boolean isTextBold() {
        return this.textBold != 0;
    }

    public void setTextBold(int i) {
        this.textBold = i;
    }

    public boolean isUnderlineBold() {
        return this.underlineBold != 0;
    }

    public void setUnderlineBold(int i) {
        this.underlineBold = i;
    }

    public boolean hasUnderlineColor() {
        return !TextUtils.isEmpty(this.underlineColor);
    }

    public int getUnderlineColor() {
        return this.underlineColorCache.getColor(this.underlineColor);
    }

    public void setUnderlineColor(String str) {
        this.underlineColor = str;
    }
}
