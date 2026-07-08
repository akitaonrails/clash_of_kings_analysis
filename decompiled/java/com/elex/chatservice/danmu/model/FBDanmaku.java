package com.elex.chatservice.danmu.model;

/* JADX INFO: loaded from: classes3.dex */
public class FBDanmaku extends FTDanmaku {
    @Override // com.elex.chatservice.danmu.model.FTDanmaku, com.elex.chatservice.danmu.model.BaseDanmaku
    public int getType() {
        return 4;
    }

    public FBDanmaku(Duration duration) {
        super(duration);
    }
}
