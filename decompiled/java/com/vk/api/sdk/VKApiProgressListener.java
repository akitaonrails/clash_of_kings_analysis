package com.vk.api.sdk;

import kotlin.Metadata;

/* JADX INFO: compiled from: VKApiProgressListener.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0003\bf\u0018\u0000 \u00072\u00020\u0001:\u0001\u0007J\u0018\u0010\u0002\u001a\u00020\u00032\u0006\u0010\u0004\u001a\u00020\u00052\u0006\u0010\u0006\u001a\u00020\u0005H&¨\u0006\b"}, d2 = {"Lcom/vk/api/sdk/VKApiProgressListener;", "", "onProgress", "", "progressValue", "", "progressMaxValue", "Companion", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public interface VKApiProgressListener {

    /* JADX INFO: renamed from: Companion, reason: from kotlin metadata */
    public static final Companion INSTANCE = Companion.$$INSTANCE;

    void onProgress(int progressValue, int progressMaxValue);

    /* JADX INFO: compiled from: VKApiProgressListener.kt */
    @Metadata(d1 = {"\u0000\u0014\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\b\u0086\u0003\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002R\u0011\u0010\u0003\u001a\u00020\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006¨\u0006\u0007"}, d2 = {"Lcom/vk/api/sdk/VKApiProgressListener$Companion;", "", "()V", "EMPTY", "Lcom/vk/api/sdk/VKApiProgressListener;", "getEMPTY", "()Lcom/vk/api/sdk/VKApiProgressListener;", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public static final class Companion {
        static final /* synthetic */ Companion $$INSTANCE = new Companion();
        private static final VKApiProgressListener EMPTY = new VKApiProgressListener() { // from class: com.vk.api.sdk.VKApiProgressListener$Companion$EMPTY$1
            @Override // com.vk.api.sdk.VKApiProgressListener
            public void onProgress(int progressValue, int progressMaxValue) {
            }
        };

        private Companion() {
        }

        public final VKApiProgressListener getEMPTY() {
            return EMPTY;
        }
    }
}
