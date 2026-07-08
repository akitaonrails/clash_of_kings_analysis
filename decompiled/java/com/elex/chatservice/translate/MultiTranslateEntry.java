package com.elex.chatservice.translate;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class MultiTranslateEntry {
    public final String channelId;
    public final int channelType;
    public final String dstLang;
    public final boolean isAuto;
    public final List<String> messages;
    public final String srcLang = "";

    public MultiTranslateEntry(int i, String str, List<String> list, String str2, boolean z) {
        this.channelType = i;
        this.channelId = str;
        this.messages = list;
        this.dstLang = str2;
        this.isAuto = z;
    }
}
