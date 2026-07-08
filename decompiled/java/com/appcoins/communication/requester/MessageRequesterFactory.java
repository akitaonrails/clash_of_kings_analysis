package com.appcoins.communication.requester;

import android.content.Context;
import com.appcoins.communication.SyncIpcMessageRequester;

/* JADX INFO: loaded from: classes.dex */
public class MessageRequesterFactory {
    public static SyncIpcMessageRequester create(Context context, String processorPackage, String processorActivityUri, String requesterActivityUri, int timeout) {
        return new IntentSyncIpcMessageSender(new MessageRequesterSender(context, processorPackage, processorActivityUri, requesterActivityUri), new MessageRequesterSynchronizer(), new IdGenerator(), new MessageSenderSynchronizer(timeout), timeout);
    }
}
