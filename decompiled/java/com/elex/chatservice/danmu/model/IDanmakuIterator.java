package com.elex.chatservice.danmu.model;

/* JADX INFO: loaded from: classes3.dex */
public interface IDanmakuIterator {
    boolean hasNext();

    BaseDanmaku next();

    void remove();

    void reset();
}
