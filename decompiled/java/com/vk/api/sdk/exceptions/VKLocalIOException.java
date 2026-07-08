package com.vk.api.sdk.exceptions;

import java.io.IOException;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: VKLocalIOException.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u0003\n\u0002\b\u0003\u0018\u0000 \u00052\u00020\u0001:\u0001\u0005B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004¨\u0006\u0006"}, d2 = {"Lcom/vk/api/sdk/exceptions/VKLocalIOException;", "Ljava/io/IOException;", "throwable", "", "(Ljava/lang/Throwable;)V", "Companion", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class VKLocalIOException extends IOException {
    public static final long serialVersionUID = 3940183432046758205L;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    public VKLocalIOException(Throwable throwable) {
        super(throwable);
        Intrinsics.checkNotNullParameter(throwable, "throwable");
    }
}
