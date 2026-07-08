package com.elex.chatservice.danmu.model;

import com.elex.chatservice.danmu.util.DanmakuUtils;

/* JADX INFO: loaded from: classes3.dex */
public class Danmaku extends BaseDanmaku {
    @Override // com.elex.chatservice.danmu.model.BaseDanmaku
    public float getBottom() {
        return 0.0f;
    }

    @Override // com.elex.chatservice.danmu.model.BaseDanmaku
    public float getLeft() {
        return 0.0f;
    }

    @Override // com.elex.chatservice.danmu.model.BaseDanmaku
    public float[] getRectAtTime(IDisplayer iDisplayer, long j) {
        return null;
    }

    @Override // com.elex.chatservice.danmu.model.BaseDanmaku
    public float getRight() {
        return 0.0f;
    }

    @Override // com.elex.chatservice.danmu.model.BaseDanmaku
    public float getTop() {
        return 0.0f;
    }

    @Override // com.elex.chatservice.danmu.model.BaseDanmaku
    public int getType() {
        return 0;
    }

    @Override // com.elex.chatservice.danmu.model.BaseDanmaku
    public boolean isShown() {
        return false;
    }

    @Override // com.elex.chatservice.danmu.model.BaseDanmaku
    public void layout(IDisplayer iDisplayer, float f, float f2) {
    }

    public Danmaku(CharSequence charSequence) {
        DanmakuUtils.fillText(this, charSequence);
    }
}
