package com.elex.chatservice.translate;

import com.elex.chatservice.translate.impl.TranslateV2Impl;

/* JADX INFO: loaded from: classes3.dex */
public interface Translate {

    public interface Listener {
        void onTranslateComplete(TranslateEntry translateEntry, TranslateResult translateResult);

        void onTranslateError(TranslateEntry translateEntry);
    }

    void translate(TranslateEntry translateEntry, Listener listener);

    public static class Factory {
        public static Translate create(String str) {
            return new TranslateV2Impl(str);
        }
    }
}
