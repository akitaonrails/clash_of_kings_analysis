package com.vk.api.sdk.utils;

import android.content.Context;
import android.content.SharedPreferences;
import android.os.SystemClock;
import com.amazon.identity.auth.map.device.token.Token;
import java.util.concurrent.ConcurrentHashMap;
import kotlin.Lazy;
import kotlin.LazyKt;
import kotlin.Metadata;
import kotlin.Pair;
import kotlin.TuplesKt;
import kotlin.Unit;
import kotlin.jvm.functions.Function0;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;

/* JADX INFO: compiled from: RateLimitTokenBackoff.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000D\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\t\n\u0002\b\u0002\n\u0002\u0010\u0007\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0010\u000b\n\u0002\b\u0006\u0018\u00002\u00020\u0001:\u0003\u0018\u0019\u001aB9\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\b\b\u0002\u0010\u0006\u001a\u00020\u0005\u0012\b\b\u0002\u0010\u0007\u001a\u00020\b\u0012\u000e\b\u0002\u0010\t\u001a\b\u0012\u0004\u0012\u00020\u00050\n¢\u0006\u0002\u0010\u000bJ\u000e\u0010\f\u001a\u00020\r2\u0006\u0010\u000e\u001a\u00020\u000fJ\u0010\u0010\u0010\u001a\u00020\u00052\u0006\u0010\u0011\u001a\u00020\u0012H\u0002J\u000e\u0010\u0013\u001a\u00020\r2\u0006\u0010\u000e\u001a\u00020\u000fJ\u000e\u0010\u0014\u001a\u00020\u00152\u0006\u0010\u000e\u001a\u00020\u000fJ\b\u0010\u0016\u001a\u00020\u0005H\u0002J\u000e\u0010\u0017\u001a\u00020\u00052\u0006\u0010\u000e\u001a\u00020\u000fR\u000e\u0010\u0007\u001a\u00020\bX\u0082\u0004¢\u0006\u0002\n\u0000R\u000e\u0010\u0006\u001a\u00020\u0005X\u0082\u0004¢\u0006\u0002\n\u0000R\u000e\u0010\u0004\u001a\u00020\u0005X\u0082\u0004¢\u0006\u0002\n\u0000R\u000e\u0010\u0002\u001a\u00020\u0003X\u0082\u0004¢\u0006\u0002\n\u0000R\u0014\u0010\t\u001a\b\u0012\u0004\u0012\u00020\u00050\nX\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006\u001b"}, d2 = {"Lcom/vk/api/sdk/utils/RateLimitTokenBackoff;", "", "store", "Lcom/vk/api/sdk/utils/RateLimitTokenBackoff$TokenStore;", "minBackoffTime", "", "maxBackoffTime", "factor", "", "timeProvider", "Lkotlin/Function0;", "(Lcom/vk/api/sdk/utils/RateLimitTokenBackoff$TokenStore;JJFLkotlin/jvm/functions/Function0;)V", "backoff", "", "operationKey", "", "calculate", "retry", "", "reset", "shouldWait", "", RtspHeaders.Values.TIME, "waitTime", "TokenMemStore", "TokenPrefStore", "TokenStore", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class RateLimitTokenBackoff {
    private final float factor;
    private final long maxBackoffTime;
    private final long minBackoffTime;
    private final TokenStore store;
    private final Function0<Long> timeProvider;

    /* JADX INFO: compiled from: RateLimitTokenBackoff.kt */
    @Metadata(d1 = {"\u0000,\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000b\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\u0010\t\n\u0002\u0010\b\n\u0002\b\u0004\bf\u0018\u00002\u00020\u0001J\u0010\u0010\u0002\u001a\u00020\u00032\u0006\u0010\u0004\u001a\u00020\u0005H&J\u0010\u0010\u0006\u001a\u00020\u00072\u0006\u0010\u0004\u001a\u00020\u0005H&J$\u0010\b\u001a\u000e\u0012\u0004\u0012\u00020\n\u0012\u0004\u0012\u00020\u000b0\t2\u0006\u0010\u0004\u001a\u00020\u00052\u0006\u0010\f\u001a\u00020\nH&J\u0018\u0010\r\u001a\u00020\u00072\u0006\u0010\u0004\u001a\u00020\u00052\u0006\u0010\u000e\u001a\u00020\nH&¨\u0006\u000f"}, d2 = {"Lcom/vk/api/sdk/utils/RateLimitTokenBackoff$TokenStore;", "", "has", "", Token.KEY_TOKEN, "", "reset", "", "restore", "Lkotlin/Pair;", "", "", "default", "store", "value", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public interface TokenStore {
        boolean has(String token);

        void reset(String token);

        Pair<Long, Integer> restore(String token, long j);

        void store(String token, long value);
    }

    public RateLimitTokenBackoff(TokenStore store, long j, long j2, float f, Function0<Long> timeProvider) {
        Intrinsics.checkNotNullParameter(store, "store");
        Intrinsics.checkNotNullParameter(timeProvider, "timeProvider");
        this.store = store;
        this.minBackoffTime = j;
        this.maxBackoffTime = j2;
        this.factor = f;
        this.timeProvider = timeProvider;
    }

    public /* synthetic */ RateLimitTokenBackoff(TokenStore tokenStore, long j, long j2, float f, Function0 function0, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(tokenStore, j, (i & 4) != 0 ? j : j2, (i & 8) != 0 ? 1.5f : f, (i & 16) != 0 ? new Function0<Long>() { // from class: com.vk.api.sdk.utils.RateLimitTokenBackoff.1
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // kotlin.jvm.functions.Function0
            public final Long invoke() {
                return Long.valueOf(SystemClock.elapsedRealtime());
            }
        } : function0);
    }

    public final boolean shouldWait(String operationKey) {
        Intrinsics.checkNotNullParameter(operationKey, "operationKey");
        return waitTime(operationKey) > 0;
    }

    public final long waitTime(String operationKey) {
        Intrinsics.checkNotNullParameter(operationKey, "operationKey");
        if (!this.store.has(operationKey)) {
            return 0L;
        }
        Pair<Long, Integer> pairRestore = this.store.restore(operationKey, Long.MAX_VALUE);
        long jLongValue = pairRestore.component1().longValue();
        int iIntValue = pairRestore.component2().intValue();
        long jTime = time() - jLongValue;
        long jCalculate = calculate(iIntValue);
        if (jTime >= 0 && jTime < jCalculate) {
            return jCalculate - jTime;
        }
        return 0L;
    }

    public final void reset(String operationKey) {
        Intrinsics.checkNotNullParameter(operationKey, "operationKey");
        if (this.store.has(operationKey)) {
            this.store.reset(operationKey);
        }
    }

    public final void backoff(String operationKey) {
        Intrinsics.checkNotNullParameter(operationKey, "operationKey");
        this.store.store(operationKey, time());
    }

    private final long time() {
        return this.timeProvider.invoke().longValue();
    }

    private final long calculate(int retry) {
        long j = this.minBackoffTime;
        for (int i = 0; i < retry; i++) {
            j = (long) (j * this.factor);
        }
        return Math.min(j, this.maxBackoffTime);
    }

    /* JADX INFO: compiled from: RateLimitTokenBackoff.kt */
    @Metadata(d1 = {"\u0000<\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0010\u000b\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\u0010\t\n\u0002\u0010\b\n\u0002\b\u0005\u0018\u0000 \u00192\u00020\u0001:\u0001\u0019B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J\u0010\u0010\f\u001a\u00020\r2\u0006\u0010\u000e\u001a\u00020\u000fH\u0016J\u0010\u0010\u0010\u001a\u00020\u00112\u0006\u0010\u000e\u001a\u00020\u000fH\u0016J$\u0010\u0012\u001a\u000e\u0012\u0004\u0012\u00020\u0014\u0012\u0004\u0012\u00020\u00150\u00132\u0006\u0010\u000e\u001a\u00020\u000f2\u0006\u0010\u0016\u001a\u00020\u0014H\u0016J\u0018\u0010\u0017\u001a\u00020\u00112\u0006\u0010\u000e\u001a\u00020\u000f2\u0006\u0010\u0018\u001a\u00020\u0014H\u0016R#\u0010\u0005\u001a\n \u0007*\u0004\u0018\u00010\u00060\u00068BX\u0082\u0084\u0002¢\u0006\f\n\u0004\b\n\u0010\u000b\u001a\u0004\b\b\u0010\t¨\u0006\u001a"}, d2 = {"Lcom/vk/api/sdk/utils/RateLimitTokenBackoff$TokenPrefStore;", "Lcom/vk/api/sdk/utils/RateLimitTokenBackoff$TokenStore;", "context", "Landroid/content/Context;", "(Landroid/content/Context;)V", "prefStorage", "Landroid/content/SharedPreferences;", "kotlin.jvm.PlatformType", "getPrefStorage", "()Landroid/content/SharedPreferences;", "prefStorage$delegate", "Lkotlin/Lazy;", "has", "", Token.KEY_TOKEN, "", "reset", "", "restore", "Lkotlin/Pair;", "", "", "default", "store", "value", "Companion", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public static final class TokenPrefStore implements TokenStore {
        private static final String PREF_NAME = "rate_limit_backoff_storage";

        /* JADX INFO: renamed from: prefStorage$delegate, reason: from kotlin metadata */
        private final Lazy prefStorage;

        public TokenPrefStore(final Context context) {
            Intrinsics.checkNotNullParameter(context, "context");
            this.prefStorage = LazyKt.lazy(new Function0<SharedPreferences>() { // from class: com.vk.api.sdk.utils.RateLimitTokenBackoff$TokenPrefStore$prefStorage$2
                /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
                {
                    super(0);
                }

                /* JADX WARN: Can't rename method to resolve collision */
                @Override // kotlin.jvm.functions.Function0
                public final SharedPreferences invoke() {
                    return context.getSharedPreferences("rate_limit_backoff_storage", 0);
                }
            });
        }

        private final SharedPreferences getPrefStorage() {
            return (SharedPreferences) this.prefStorage.getValue();
        }

        @Override // com.vk.api.sdk.utils.RateLimitTokenBackoff.TokenStore
        public boolean has(String token) {
            Intrinsics.checkNotNullParameter(token, "token");
            return getPrefStorage().contains(token);
        }

        @Override // com.vk.api.sdk.utils.RateLimitTokenBackoff.TokenStore
        public void reset(String token) {
            Intrinsics.checkNotNullParameter(token, "token");
            getPrefStorage().edit().remove(token).apply();
        }

        @Override // com.vk.api.sdk.utils.RateLimitTokenBackoff.TokenStore
        public Pair<Long, Integer> restore(String token, long j) {
            Intrinsics.checkNotNullParameter(token, "token");
            return TuplesKt.to(Long.valueOf(getPrefStorage().getLong(token, j)), 0);
        }

        @Override // com.vk.api.sdk.utils.RateLimitTokenBackoff.TokenStore
        public void store(String token, long value) {
            Intrinsics.checkNotNullParameter(token, "token");
            getPrefStorage().edit().putLong(token, value).apply();
        }
    }

    /* JADX INFO: compiled from: RateLimitTokenBackoff.kt */
    @Metadata(d1 = {"\u00008\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\u0010\u000e\n\u0002\u0018\u0002\n\u0002\u0010\t\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\u0002\n\u0002\b\u0005\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u0010\u0010\u000b\u001a\u00020\f2\u0006\u0010\r\u001a\u00020\u0007H\u0016J\u0010\u0010\u000e\u001a\u00020\u000f2\u0006\u0010\r\u001a\u00020\u0007H\u0016J$\u0010\u0010\u001a\u000e\u0012\u0004\u0012\u00020\t\u0012\u0004\u0012\u00020\n0\b2\u0006\u0010\r\u001a\u00020\u00072\u0006\u0010\u0011\u001a\u00020\tH\u0016J\u0018\u0010\u0012\u001a\u00020\u000f2\u0006\u0010\r\u001a\u00020\u00072\u0006\u0010\u0013\u001a\u00020\tH\u0016R\u000e\u0010\u0003\u001a\u00020\u0004X\u0082\u0004¢\u0006\u0002\n\u0000R&\u0010\u0005\u001a\u001a\u0012\u0004\u0012\u00020\u0007\u0012\u0010\u0012\u000e\u0012\u0004\u0012\u00020\t\u0012\u0004\u0012\u00020\n0\b0\u0006X\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006\u0014"}, d2 = {"Lcom/vk/api/sdk/utils/RateLimitTokenBackoff$TokenMemStore;", "Lcom/vk/api/sdk/utils/RateLimitTokenBackoff$TokenStore;", "()V", "obj", "", "storage", "Ljava/util/concurrent/ConcurrentHashMap;", "", "Lkotlin/Pair;", "", "", "has", "", Token.KEY_TOKEN, "reset", "", "restore", "default", "store", "value", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public static final class TokenMemStore implements TokenStore {
        private final ConcurrentHashMap<String, Pair<Long, Integer>> storage = new ConcurrentHashMap<>();
        private final Object obj = new Object();

        @Override // com.vk.api.sdk.utils.RateLimitTokenBackoff.TokenStore
        public boolean has(String token) {
            Intrinsics.checkNotNullParameter(token, "token");
            return this.storage.containsKey(token);
        }

        @Override // com.vk.api.sdk.utils.RateLimitTokenBackoff.TokenStore
        public void reset(String token) {
            Intrinsics.checkNotNullParameter(token, "token");
            synchronized (this.obj) {
                this.storage.remove(token);
            }
        }

        @Override // com.vk.api.sdk.utils.RateLimitTokenBackoff.TokenStore
        public Pair<Long, Integer> restore(String token, long j) {
            Intrinsics.checkNotNullParameter(token, "token");
            Pair<Long, Integer> pair = this.storage.get(token);
            return pair == null ? TuplesKt.to(Long.valueOf(j), 0) : pair;
        }

        @Override // com.vk.api.sdk.utils.RateLimitTokenBackoff.TokenStore
        public void store(String token, long value) {
            Intrinsics.checkNotNullParameter(token, "token");
            synchronized (this.obj) {
                Pair<Long, Integer> pair = this.storage.get(token);
                this.storage.put(token, TuplesKt.to(Long.valueOf(value), Integer.valueOf(pair != null ? pair.getSecond().intValue() + 1 : 0)));
                Unit unit = Unit.INSTANCE;
            }
        }
    }
}
