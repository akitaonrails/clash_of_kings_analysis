package com.appcoins.communication.requester;

import android.os.Looper;
import android.os.Parcelable;
import com.appcoins.communication.SyncIpcMessageRequester;
import java.util.concurrent.Callable;

/* JADX INFO: loaded from: classes.dex */
public class IntentSyncIpcMessageSender implements SyncIpcMessageRequester {
    private final IdGenerator idGenerator;
    private final MessageRequesterSynchronizer messageResponseSynchronizer;
    private final MessageRequesterSender messageSender;
    private final MessageSenderSynchronizer messageSenderSynchronizer;
    private final int timeout;

    public IntentSyncIpcMessageSender(MessageRequesterSender messageSender, MessageRequesterSynchronizer messageResponseSynchronizer, IdGenerator idGenerator, MessageSenderSynchronizer messageSenderSynchronizer, int timeout) {
        this.messageSender = messageSender;
        this.messageResponseSynchronizer = messageResponseSynchronizer;
        this.idGenerator = idGenerator;
        this.messageSenderSynchronizer = messageSenderSynchronizer;
        this.timeout = timeout;
    }

    @Override // com.appcoins.communication.SyncIpcMessageRequester
    public Parcelable sendMessage(final int methodId, final Parcelable arguments) throws MainThreadException {
        if (Looper.myLooper() == Looper.getMainLooper()) {
            throw new MainThreadException("sendMessage");
        }
        return this.messageSenderSynchronizer.addTaskToQueue(new Callable() { // from class: com.appcoins.communication.requester.IntentSyncIpcMessageSender$$ExternalSyntheticLambda0
            @Override // java.util.concurrent.Callable
            public final Object call() {
                return this.f$0.m260xb1a38669(methodId, arguments);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$sendMessage$0$com-appcoins-communication-requester-IntentSyncIpcMessageSender, reason: not valid java name */
    /* synthetic */ Parcelable m260xb1a38669(int i, Parcelable parcelable) throws Exception {
        long jGenerateRequestCode = this.idGenerator.generateRequestCode();
        this.messageSender.sendMessage(jGenerateRequestCode, i, parcelable);
        return this.messageResponseSynchronizer.waitMessage(jGenerateRequestCode, this.timeout);
    }
}
