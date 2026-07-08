package com.appcoins.communication.requester;

import android.os.Parcelable;

/* JADX INFO: loaded from: classes.dex */
interface MessageRequesterListener {
    void onMessageReceived(long requestCode, Parcelable returnValue);
}
