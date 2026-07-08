package com.elex.chatservice.thread;

import android.os.AsyncTask;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;

/* JADX INFO: loaded from: classes3.dex */
public class ThreadExecutorWrapper {
    public static void executeTask(Runnable runnable) {
        if (SwitchManager.isDisable(Constant.CHAT_OPT_THREAD_ASYNC_TASK)) {
            ThreadExecutor.getInstance().execute(runnable);
        } else {
            AsyncTask.THREAD_POOL_EXECUTOR.execute(runnable);
        }
    }
}
