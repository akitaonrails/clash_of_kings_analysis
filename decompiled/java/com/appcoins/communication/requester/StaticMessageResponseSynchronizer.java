package com.appcoins.communication.requester;

import android.os.Parcelable;
import com.appcoins.sdk.core.logger.Logger;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
class StaticMessageResponseSynchronizer {
    private static MessageRequesterListener messageReceivedListener;
    private static final Map<Long, Object> blockingObjects = new HashMap();
    private static final Map<Long, Parcelable> responses = new HashMap();

    private StaticMessageResponseSynchronizer() {
    }

    static void init() {
        messageReceivedListener = new MessageRequesterListener() { // from class: com.appcoins.communication.requester.StaticMessageResponseSynchronizer$$ExternalSyntheticLambda0
            @Override // com.appcoins.communication.requester.MessageRequesterListener
            public final void onMessageReceived(long j, Parcelable parcelable) {
                StaticMessageResponseSynchronizer.lambda$init$0(j, parcelable);
            }
        };
    }

    static /* synthetic */ void lambda$init$0(long j, Parcelable parcelable) {
        responses.put(Long.valueOf(j), parcelable);
        Object obj = blockingObjects.get(Long.valueOf(j));
        if (obj == null) {
            Logger.logWarning("There is no request for message id: " + j);
        } else {
            synchronized (obj) {
                obj.notifyAll();
            }
        }
    }

    public static Parcelable waitMessage(long requestCode, int timeout) throws IllegalStateException, InterruptedException {
        checkIfInitialized();
        Map<Long, Parcelable> map = responses;
        if (!map.containsKey(Long.valueOf(requestCode))) {
            Object obj = new Object();
            blockingObjects.put(Long.valueOf(requestCode), obj);
            synchronized (obj) {
                obj.wait(timeout);
            }
        }
        if (!map.containsKey(Long.valueOf(requestCode))) {
            throw new InterruptedException("timeout reached");
        }
        return map.get(Long.valueOf(requestCode));
    }

    private static void checkIfInitialized() throws IllegalStateException {
        if (messageReceivedListener == null) {
            throw new IllegalStateException("StaticMessageResponseSynchronizer class must be initialized before being used.");
        }
    }

    public static MessageRequesterListener getMessageListener() throws IllegalStateException {
        checkIfInitialized();
        return messageReceivedListener;
    }
}
