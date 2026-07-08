package com.appcoins.communication.requester;

import android.os.Parcelable;

/* JADX INFO: loaded from: classes.dex */
class MessageRequesterSynchronizer {
    public MessageRequesterSynchronizer() {
        StaticMessageResponseSynchronizer.init();
    }

    public Parcelable waitMessage(long requestCode, int timeout) throws InterruptedException {
        return StaticMessageResponseSynchronizer.waitMessage(requestCode, timeout);
    }
}
