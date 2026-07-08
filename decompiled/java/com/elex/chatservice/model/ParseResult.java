package com.elex.chatservice.model;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ParseResult {
    private List<ColorFragment> colorExtraList;
    private String text;

    public String getText() {
        return this.text;
    }

    public void setText(String str) {
        this.text = str;
    }

    public List<ColorFragment> getColorExtraList() {
        return this.colorExtraList;
    }

    public void setColorExtraList(List<ColorFragment> list) {
        this.colorExtraList = list;
    }
}
