package io.branch.referral;

import android.os.AsyncTask;

/* JADX INFO: loaded from: classes6.dex */
public abstract class BranchAsyncTask<Params, Progress, Result> extends AsyncTask<Params, Progress, Result> {
    public final AsyncTask<Params, Progress, Result> executeTask(Params... paramsArr) {
        try {
            return executeOnExecutor(AsyncTask.THREAD_POOL_EXECUTOR, paramsArr);
        } catch (Exception unused) {
            return execute(paramsArr);
        }
    }
}
