package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.common.api.PendingResult;
import com.google.android.gms.common.api.Result;
import com.google.android.gms.common.api.ResultCallback;
import com.google.android.gms.common.internal.Preconditions;
import java.util.concurrent.TimeUnit;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public abstract class zzi<T1 extends Result, T2 extends Result> extends PendingResult<T1> {
    private final PendingResult<T2> zza;

    protected zzi(PendingResult<T2> pendingResult) {
        this.zza = (PendingResult) Preconditions.checkNotNull(pendingResult);
    }

    @Override // com.google.android.gms.common.api.PendingResult
    public final void addStatusListener(PendingResult.StatusListener statusListener) {
        this.zza.addStatusListener(statusListener);
    }

    @Override // com.google.android.gms.common.api.PendingResult
    public final T1 await() {
        return (T1) zza(this.zza.await());
    }

    @Override // com.google.android.gms.common.api.PendingResult
    public final void cancel() {
        this.zza.cancel();
    }

    @Override // com.google.android.gms.common.api.PendingResult
    public final boolean isCanceled() {
        return this.zza.isCanceled();
    }

    @Override // com.google.android.gms.common.api.PendingResult
    public final void setResultCallback(ResultCallback<? super T1> resultCallback) {
        this.zza.setResultCallback(new zzg(this, resultCallback));
    }

    protected abstract T1 zza(T2 t2);

    @Override // com.google.android.gms.common.api.PendingResult
    public final T1 await(long j, TimeUnit timeUnit) {
        return (T1) zza(this.zza.await(j, timeUnit));
    }

    @Override // com.google.android.gms.common.api.PendingResult
    public final void setResultCallback(ResultCallback<? super T1> resultCallback, long j, TimeUnit timeUnit) {
        this.zza.setResultCallback(new zzh(this, resultCallback), j, timeUnit);
    }
}
