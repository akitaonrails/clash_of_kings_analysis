package com.vk.api.sdk.chain;

import androidx.core.app.NotificationCompat;
import com.vk.api.sdk.VKApiManager;
import com.vk.api.sdk.exceptions.VKApiException;
import com.vk.api.sdk.exceptions.VKApiExecutionException;
import com.vk.api.sdk.exceptions.VKApiIllegalResponseException;
import com.vk.api.sdk.exceptions.VKInternalServerErrorException;
import com.vk.api.sdk.utils.ExponentialBackoff;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: InternalErrorRetryChainCall.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0002\u0018\u0000*\u0004\b\u0000\u0010\u00012\b\u0012\u0004\u0012\u0002H\u00010\u0002B#\u0012\u0006\u0010\u0003\u001a\u00020\u0004\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\f\u0010\u0007\u001a\b\u0012\u0004\u0012\u00028\u00000\b¢\u0006\u0002\u0010\tJ\u0017\u0010\u000e\u001a\u0004\u0018\u00018\u00002\u0006\u0010\u000f\u001a\u00020\u0010H\u0016¢\u0006\u0002\u0010\u0011R\u000e\u0010\n\u001a\u00020\u000bX\u0082\u0004¢\u0006\u0002\n\u0000R\u0017\u0010\u0007\u001a\b\u0012\u0004\u0012\u00028\u00000\b¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\r¨\u0006\u0012"}, d2 = {"Lcom/vk/api/sdk/chain/InternalErrorRetryChainCall;", "T", "Lcom/vk/api/sdk/chain/RetryChainCall;", "manager", "Lcom/vk/api/sdk/VKApiManager;", "retryLimit", "", "chain", "Lcom/vk/api/sdk/chain/ChainCall;", "(Lcom/vk/api/sdk/VKApiManager;ILcom/vk/api/sdk/chain/ChainCall;)V", "backoff", "Lcom/vk/api/sdk/utils/ExponentialBackoff;", "getChain", "()Lcom/vk/api/sdk/chain/ChainCall;", NotificationCompat.CATEGORY_CALL, "args", "Lcom/vk/api/sdk/chain/ChainArgs;", "(Lcom/vk/api/sdk/chain/ChainArgs;)Ljava/lang/Object;", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class InternalErrorRetryChainCall<T> extends RetryChainCall<T> {
    private final ExponentialBackoff backoff;
    private final ChainCall<T> chain;

    public final ChainCall<T> getChain() {
        return this.chain;
    }

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    /* JADX WARN: Multi-variable type inference failed */
    public InternalErrorRetryChainCall(VKApiManager manager, int i, ChainCall<? extends T> chain) {
        super(manager, i);
        Intrinsics.checkNotNullParameter(manager, "manager");
        Intrinsics.checkNotNullParameter(chain, "chain");
        this.chain = chain;
        this.backoff = new ExponentialBackoff(1000L, 60000L, 1.5f, 0.0f, 0.0f, 24, null);
    }

    @Override // com.vk.api.sdk.chain.ChainCall
    public T call(ChainArgs args) throws Exception {
        Intrinsics.checkNotNullParameter(args, "args");
        VKInternalServerErrorException vKInternalServerErrorException = null;
        while (true) {
            if (getRetryLimit() >= 0 && this.backoff.getErrorsCount() > getRetryLimit()) {
                if (vKInternalServerErrorException == null) {
                    throw new VKApiException("api-call failed due to retry limits, but no exception has tracked");
                }
                throw vKInternalServerErrorException;
            }
            if (this.backoff.shouldWait()) {
                Thread.sleep(this.backoff.getDelayMs());
            }
            try {
                return this.chain.call(args);
            } catch (VKApiExecutionException e) {
                if (e.isInternalServerError()) {
                    logWarning("", e);
                    vKInternalServerErrorException = e;
                    this.backoff.onError();
                } else {
                    throw e;
                }
            } catch (VKApiIllegalResponseException e2) {
                logWarning("", e2);
                vKInternalServerErrorException = e2;
                this.backoff.onError();
            } catch (VKInternalServerErrorException e3) {
                logWarning("", e3);
                vKInternalServerErrorException = e3;
                this.backoff.onError();
            }
        }
    }
}
