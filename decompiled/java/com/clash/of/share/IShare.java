package com.clash.of.share;

/* JADX INFO: loaded from: classes.dex */
public interface IShare {

    public interface ShareListener {
        void onShareResult(int i, int i2);
    }

    void share(ShareContent shareContent);
}
