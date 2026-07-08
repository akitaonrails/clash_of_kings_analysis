package com.appcoins.communication;

import android.os.Parcelable;
import com.appcoins.communication.requester.MainThreadException;

/* JADX INFO: loaded from: classes.dex */
public interface SyncIpcMessageRequester {
    Parcelable sendMessage(int methodId, Parcelable arguments) throws MainThreadException, InterruptedException;
}
