package com.appcoins.communication.requester;

import android.os.Parcelable;
import com.appcoins.sdk.core.logger.Logger;
import java.util.concurrent.Callable;
import java.util.concurrent.TimeUnit;

/* JADX INFO: loaded from: classes.dex */
public class MessageSenderSynchronizer {
    private final TaskQueueSynchronizer taskQueueSynchronizer = new TaskQueueSynchronizer();
    private final int timeout;

    public MessageSenderSynchronizer(int timeout) {
        this.timeout = timeout;
    }

    public Parcelable addTaskToQueue(Callable<Parcelable> task) {
        try {
            return this.taskQueueSynchronizer.executeTask(task, this.timeout, TimeUnit.MILLISECONDS);
        } catch (Exception e) {
            Logger.logError("Failed to send synchronized message: " + e);
            return null;
        }
    }
}
