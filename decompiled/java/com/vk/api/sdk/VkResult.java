package com.vk.api.sdk;

import com.vk.api.sdk.exceptions.VKApiExecutionException;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: VkResult.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u0000\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\b6\u0018\u0000*\n\b\u0000\u0010\u0001 \u0001*\u00020\u00022\u00020\u0002:\u0002\u0004\u0005B\u0007\b\u0004¢\u0006\u0002\u0010\u0003\u0082\u0001\u0002\u0006\u0007¨\u0006\b"}, d2 = {"Lcom/vk/api/sdk/VkResult;", "T", "", "()V", "Failure", "Success", "Lcom/vk/api/sdk/VkResult$Failure;", "Lcom/vk/api/sdk/VkResult$Success;", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public abstract class VkResult<T> {
    public /* synthetic */ VkResult(DefaultConstructorMarker defaultConstructorMarker) {
        this();
    }

    private VkResult() {
    }

    /* JADX INFO: compiled from: VkResult.kt */
    @Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u0000\n\u0002\u0018\u0002\n\u0002\b\u0006\u0018\u0000*\n\b\u0001\u0010\u0001 \u0001*\u00020\u00022\b\u0012\u0004\u0012\u0002H\u00010\u0003B\r\u0012\u0006\u0010\u0004\u001a\u00028\u0001¢\u0006\u0002\u0010\u0005R\u0013\u0010\u0004\u001a\u00028\u0001¢\u0006\n\n\u0002\u0010\b\u001a\u0004\b\u0006\u0010\u0007¨\u0006\t"}, d2 = {"Lcom/vk/api/sdk/VkResult$Success;", "T", "", "Lcom/vk/api/sdk/VkResult;", "data", "(Ljava/lang/Object;)V", "getData", "()Ljava/lang/Object;", "Ljava/lang/Object;", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public static final class Success<T> extends VkResult<T> {
        private final T data;

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public Success(T data) {
            super(null);
            Intrinsics.checkNotNullParameter(data, "data");
            this.data = data;
        }

        public final T getData() {
            return this.data;
        }
    }

    /* JADX INFO: compiled from: VkResult.kt */
    @Metadata(d1 = {"\u0000\u0016\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0010\u0001\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0004\u0018\u00002\b\u0012\u0004\u0012\u00020\u00020\u0001B\r\u0012\u0006\u0010\u0003\u001a\u00020\u0004¢\u0006\u0002\u0010\u0005R\u0011\u0010\u0003\u001a\u00020\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0006\u0010\u0007¨\u0006\b"}, d2 = {"Lcom/vk/api/sdk/VkResult$Failure;", "Lcom/vk/api/sdk/VkResult;", "", "exception", "Lcom/vk/api/sdk/exceptions/VKApiExecutionException;", "(Lcom/vk/api/sdk/exceptions/VKApiExecutionException;)V", "getException", "()Lcom/vk/api/sdk/exceptions/VKApiExecutionException;", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public static final class Failure extends VkResult {
        private final VKApiExecutionException exception;

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public Failure(VKApiExecutionException exception) {
            super(null);
            Intrinsics.checkNotNullParameter(exception, "exception");
            this.exception = exception;
        }

        public final VKApiExecutionException getException() {
            return this.exception;
        }
    }
}
