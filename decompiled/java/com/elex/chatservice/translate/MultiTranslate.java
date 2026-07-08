package com.elex.chatservice.translate;

import com.elex.chatservice.translate.impl.MultiTranslateV1Impl;

/* JADX INFO: loaded from: classes3.dex */
public interface MultiTranslate {

    public interface Listener {
        void onTranslateComplete(MultiTranslateEntry multiTranslateEntry, MultiTranslateResult multiTranslateResult);

        void onTranslateError(MultiTranslateEntry multiTranslateEntry);
    }

    void translate(MultiTranslateEntry multiTranslateEntry, Listener listener);

    public static class Factory {
        public static MultiTranslate create(String str) {
            return new MultiTranslateV1Impl(str);
        }
    }
}
