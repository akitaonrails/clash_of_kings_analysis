package com.vk.api.sdk;

import androidx.core.app.NotificationCompat;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.vk.api.sdk.chain.ApiMethodPriorityChainCall;
import com.vk.api.sdk.chain.ChainArgs;
import com.vk.api.sdk.chain.ChainCall;
import com.vk.api.sdk.chain.HttpPostChainCall;
import com.vk.api.sdk.chain.InternalErrorRetryChainCall;
import com.vk.api.sdk.chain.InvalidCredentialsObserverChainCall;
import com.vk.api.sdk.chain.MethodChainCall;
import com.vk.api.sdk.chain.RateLimitReachedChainCall;
import com.vk.api.sdk.chain.TooManyRequestRetryChainCall;
import com.vk.api.sdk.chain.ValidationHandlerChainCall;
import com.vk.api.sdk.exceptions.VKApiException;
import com.vk.api.sdk.internal.ApiCommand;
import com.vk.api.sdk.okhttp.OkHttpExecutor;
import com.vk.api.sdk.okhttp.OkHttpExecutorConfig;
import com.vk.api.sdk.okhttp.OkHttpMethodCall;
import com.vk.api.sdk.utils.RateLimitTokenBackoff;
import com.vk.api.sdk.utils.tmr.TooManyRequestBackoffGlobal;
import java.io.IOException;
import kotlin.Lazy;
import kotlin.LazyKt;
import kotlin.Metadata;
import kotlin.Unit;
import kotlin.jvm.functions.Function0;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: VKApiManager.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0090\u0001\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0010\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\b\u0016\u0018\u00002\u00020\u0001B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J.\u0010\u001c\u001a\b\u0012\u0004\u0012\u0002H\u001e0\u001d\"\u0004\b\u0000\u0010\u001e2\u0006\u0010\u001f\u001a\u00020 2\u0010\b\u0002\u0010!\u001a\n\u0012\u0004\u0012\u0002H\u001e\u0018\u00010\"H\u0014J6\u0010#\u001a\b\u0012\u0004\u0012\u0002H\u001e0$\"\u0004\b\u0000\u0010\u001e2\u0006\u0010\u001f\u001a\u00020%2\b\u0010&\u001a\u0004\u0018\u00010'2\u000e\u0010!\u001a\n\u0012\u0004\u0012\u0002H\u001e\u0018\u00010\"H\u0014J*\u0010(\u001a\b\u0012\u0004\u0012\u0002H\u001e0)\"\u0004\b\u0000\u0010\u001e2\u0006\u0010\u001f\u001a\u00020 2\f\u0010*\u001a\b\u0012\u0004\u0012\u0002H\u001e0\u001dH\u0014J*\u0010+\u001a\b\u0012\u0004\u0012\u0002H\u001e0,\"\u0004\b\u0000\u0010\u001e2\u0006\u0010-\u001a\u00020.2\f\u0010*\u001a\b\u0012\u0004\u0012\u0002H\u001e0\u001dH\u0014J9\u0010/\u001a\u0002H\u001e\"\u0004\b\u0000\u0010\u001e2\u0006\u0010\u001f\u001a\u00020%2\n\b\u0002\u0010&\u001a\u0004\u0018\u00010'2\u0010\b\u0002\u0010!\u001a\n\u0012\u0004\u0012\u0002H\u001e\u0018\u00010\"H\u0007¢\u0006\u0002\u00100J\u000e\u0010/\u001a\u0002012\u0006\u0010\u001f\u001a\u00020 J+\u0010/\u001a\u0002H\u001e\"\u0004\b\u0000\u0010\u001e2\u0006\u0010\u001f\u001a\u00020 2\u0010\b\u0002\u0010!\u001a\n\u0012\u0004\u0012\u0002H\u001e\u0018\u00010\"¢\u0006\u0002\u00102J!\u0010/\u001a\u0002H\u001e\"\u0004\b\u0000\u0010\u001e2\f\u00103\u001a\b\u0012\u0004\u0012\u0002H\u001e04H\u0016¢\u0006\u0002\u00105J!\u00106\u001a\u0002H\u001e\"\u0004\b\u0000\u0010\u001e2\f\u00107\u001a\b\u0012\u0004\u0012\u0002H\u001e0\u001dH\u0014¢\u0006\u0002\u00108J\u0010\u00109\u001a\u0002012\b\u0010:\u001a\u0004\u0018\u00010;J\u0014\u0010<\u001a\u0002012\f\u0010=\u001a\b\u0012\u0004\u0012\u00020?0>J\u0018\u0010<\u001a\u0002012\u0006\u0010:\u001a\u00020;2\b\u0010@\u001a\u0004\u0018\u00010;J*\u0010A\u001a\b\u0012\u0004\u0012\u0002H\u001e0\u001d\"\u0004\b\u0000\u0010\u001e2\u0006\u0010\u001f\u001a\u00020%2\f\u0010*\u001a\b\u0012\u0004\u0012\u0002H\u001e0\u001dH\u0014J*\u0010A\u001a\b\u0012\u0004\u0012\u0002H\u001e0\u001d\"\u0004\b\u0000\u0010\u001e2\u0006\u0010\u001f\u001a\u00020 2\f\u0010*\u001a\b\u0012\u0004\u0012\u0002H\u001e0\u001dH\u0014R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006R\u001b\u0010\u0007\u001a\u00020\b8VX\u0096\u0084\u0002¢\u0006\f\n\u0004\b\u000b\u0010\f\u001a\u0004\b\t\u0010\nR\u001c\u0010\r\u001a\u0004\u0018\u00010\u000eX\u0086\u000e¢\u0006\u000e\n\u0000\u001a\u0004\b\u000f\u0010\u0010\"\u0004\b\u0011\u0010\u0012R\u001b\u0010\u0013\u001a\u00020\u00148DX\u0084\u0084\u0002¢\u0006\f\n\u0004\b\u0017\u0010\f\u001a\u0004\b\u0015\u0010\u0016R\u0016\u0010\u0018\u001a\u0004\u0018\u00010\u0019X\u0080\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u001b¨\u0006B"}, d2 = {"Lcom/vk/api/sdk/VKApiManager;", "", "config", "Lcom/vk/api/sdk/VKApiConfig;", "(Lcom/vk/api/sdk/VKApiConfig;)V", "getConfig", "()Lcom/vk/api/sdk/VKApiConfig;", "executor", "Lcom/vk/api/sdk/okhttp/OkHttpExecutor;", "getExecutor", "()Lcom/vk/api/sdk/okhttp/OkHttpExecutor;", "executor$delegate", "Lkotlin/Lazy;", "illegalCredentialsListener", "Lcom/vk/api/sdk/VKApiIllegalCredentialsListener;", "getIllegalCredentialsListener", "()Lcom/vk/api/sdk/VKApiIllegalCredentialsListener;", "setIllegalCredentialsListener", "(Lcom/vk/api/sdk/VKApiIllegalCredentialsListener;)V", "rateLimitBackoff", "Lcom/vk/api/sdk/utils/RateLimitTokenBackoff;", "getRateLimitBackoff", "()Lcom/vk/api/sdk/utils/RateLimitTokenBackoff;", "rateLimitBackoff$delegate", "validationHandler", "Lcom/vk/api/sdk/VKApiValidationHandler;", "getValidationHandler$vkcore_release", "()Lcom/vk/api/sdk/VKApiValidationHandler;", "createMethodChainCall", "Lcom/vk/api/sdk/chain/ChainCall;", "T", NotificationCompat.CATEGORY_CALL, "Lcom/vk/api/sdk/VKMethodCall;", "parser", "Lcom/vk/api/sdk/VKApiResponseParser;", "createPostMethodChainCall", "Lcom/vk/api/sdk/chain/HttpPostChainCall;", "Lcom/vk/api/sdk/VKHttpPostCall;", NotificationCompat.CATEGORY_PROGRESS, "Lcom/vk/api/sdk/VKApiProgressListener;", "createTooManyRequestRetryChainCall", "Lcom/vk/api/sdk/chain/TooManyRequestRetryChainCall;", "chainCall", "createValidationHandlerChainCall", "Lcom/vk/api/sdk/chain/ValidationHandlerChainCall;", "retryCount", "", "execute", "(Lcom/vk/api/sdk/VKHttpPostCall;Lcom/vk/api/sdk/VKApiProgressListener;Lcom/vk/api/sdk/VKApiResponseParser;)Ljava/lang/Object;", "", "(Lcom/vk/api/sdk/VKMethodCall;Lcom/vk/api/sdk/VKApiResponseParser;)Ljava/lang/Object;", "cmd", "Lcom/vk/api/sdk/internal/ApiCommand;", "(Lcom/vk/api/sdk/internal/ApiCommand;)Ljava/lang/Object;", "executeWithExceptionAdjust", "cc", "(Lcom/vk/api/sdk/chain/ChainCall;)Ljava/lang/Object;", "ignoreAccessToken", SDKConstants.PARAM_ACCESS_TOKEN, "", "setCredentials", "credentialsProvider", "Lkotlin/Lazy;", "Lcom/vk/api/sdk/VKApiCredentials;", "secret", "wrapCall", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public class VKApiManager {
    private final VKApiConfig config;

    /* JADX INFO: renamed from: executor$delegate, reason: from kotlin metadata */
    private final Lazy executor;
    private volatile VKApiIllegalCredentialsListener illegalCredentialsListener;

    /* JADX INFO: renamed from: rateLimitBackoff$delegate, reason: from kotlin metadata */
    private final Lazy rateLimitBackoff;
    private final VKApiValidationHandler validationHandler;

    public final <T> T execute(VKHttpPostCall call) throws InterruptedException, VKApiException, IOException {
        Intrinsics.checkNotNullParameter(call, "call");
        return (T) execute$default(this, call, null, null, 6, null);
    }

    public final <T> T execute(VKHttpPostCall call, VKApiProgressListener vKApiProgressListener) throws InterruptedException, VKApiException, IOException {
        Intrinsics.checkNotNullParameter(call, "call");
        return (T) execute$default(this, call, vKApiProgressListener, null, 4, null);
    }

    public VKApiManager(VKApiConfig config) {
        Intrinsics.checkNotNullParameter(config, "config");
        this.config = config;
        this.rateLimitBackoff = LazyKt.lazy(new Function0<RateLimitTokenBackoff>() { // from class: com.vk.api.sdk.VKApiManager$rateLimitBackoff$2
            {
                super(0);
            }

            /* JADX WARN: Can't rename method to resolve collision */
            @Override // kotlin.jvm.functions.Function0
            public final RateLimitTokenBackoff invoke() {
                return new RateLimitTokenBackoff(new RateLimitTokenBackoff.TokenPrefStore(this.this$0.getConfig().getContext()), this.this$0.getConfig().getRateLimitBackoffTimeoutMs(), 0L, 0.0f, null, 28, null);
            }
        });
        this.validationHandler = config.getValidationHandler();
        this.executor = LazyKt.lazy(new Function0<OkHttpExecutor>() { // from class: com.vk.api.sdk.VKApiManager$executor$2
            {
                super(0);
            }

            /* JADX WARN: Can't rename method to resolve collision */
            @Override // kotlin.jvm.functions.Function0
            public final OkHttpExecutor invoke() {
                return new OkHttpExecutor(new OkHttpExecutorConfig(this.this$0.getConfig()));
            }
        });
    }

    public final VKApiConfig getConfig() {
        return this.config;
    }

    protected final RateLimitTokenBackoff getRateLimitBackoff() {
        return (RateLimitTokenBackoff) this.rateLimitBackoff.getValue();
    }

    /* JADX INFO: renamed from: getValidationHandler$vkcore_release, reason: from getter */
    public final VKApiValidationHandler getValidationHandler() {
        return this.validationHandler;
    }

    public OkHttpExecutor getExecutor() {
        return (OkHttpExecutor) this.executor.getValue();
    }

    public final VKApiIllegalCredentialsListener getIllegalCredentialsListener() {
        return this.illegalCredentialsListener;
    }

    public final void setIllegalCredentialsListener(VKApiIllegalCredentialsListener vKApiIllegalCredentialsListener) {
        this.illegalCredentialsListener = vKApiIllegalCredentialsListener;
    }

    public final void setCredentials(String accessToken, String secret) {
        Intrinsics.checkNotNullParameter(accessToken, "accessToken");
        getExecutor().setCredentials(accessToken, secret);
    }

    public final void setCredentials(Lazy<VKApiCredentials> credentialsProvider) {
        Intrinsics.checkNotNullParameter(credentialsProvider, "credentialsProvider");
        getExecutor().setCredentials$vkcore_release(credentialsProvider);
    }

    public final void ignoreAccessToken(String accessToken) {
        getExecutor().ignoreAccessToken(accessToken);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Unit execute$lambda$0(String str) {
        return Unit.INSTANCE;
    }

    public final void execute(VKMethodCall call) throws InterruptedException, VKApiException, IOException {
        Intrinsics.checkNotNullParameter(call, "call");
        execute(call, new VKApiResponseParser() { // from class: com.vk.api.sdk.VKApiManager$$ExternalSyntheticLambda0
            @Override // com.vk.api.sdk.VKApiResponseParser
            public final Object parse(String str) {
                return VKApiManager.execute$lambda$0(str);
            }
        });
    }

    public static /* synthetic */ Object execute$default(VKApiManager vKApiManager, VKMethodCall vKMethodCall, VKApiResponseParser vKApiResponseParser, int i, Object obj) throws InterruptedException, VKApiException, IOException {
        if (obj != null) {
            throw new UnsupportedOperationException("Super calls with default arguments not supported in this target, function: execute");
        }
        if ((i & 2) != 0) {
            vKApiResponseParser = null;
        }
        return vKApiManager.execute(vKMethodCall, vKApiResponseParser);
    }

    public final <T> T execute(VKMethodCall call, VKApiResponseParser<T> parser) throws InterruptedException, VKApiException, IOException {
        Intrinsics.checkNotNullParameter(call, "call");
        return (T) executeWithExceptionAdjust(wrapCall(call, createMethodChainCall(call, parser)));
    }

    public <T> T execute(ApiCommand<T> cmd) throws InterruptedException, VKApiException, IOException {
        Intrinsics.checkNotNullParameter(cmd, "cmd");
        return cmd.execute(this);
    }

    protected <T> ChainCall<T> wrapCall(VKMethodCall call, ChainCall<? extends T> chainCall) {
        Intrinsics.checkNotNullParameter(call, "call");
        Intrinsics.checkNotNullParameter(chainCall, "chainCall");
        if (!call.getSkipValidation()) {
            chainCall = createValidationHandlerChainCall(call.getRetryCount(), chainCall);
        }
        RateLimitReachedChainCall rateLimitReachedChainCall = new RateLimitReachedChainCall(this, call.getMethod(), getRateLimitBackoff(), createTooManyRequestRetryChainCall(call, new InvalidCredentialsObserverChainCall(this, new ApiMethodPriorityChainCall(this, chainCall, call, this.config.getApiMethodPriorityBackoff()), 1)));
        return call.getRetryCount() > 0 ? new InternalErrorRetryChainCall(this, call.getRetryCount(), rateLimitReachedChainCall) : rateLimitReachedChainCall;
    }

    public static /* synthetic */ Object execute$default(VKApiManager vKApiManager, VKHttpPostCall vKHttpPostCall, VKApiProgressListener vKApiProgressListener, VKApiResponseParser vKApiResponseParser, int i, Object obj) throws InterruptedException, VKApiException, IOException {
        if (obj != null) {
            throw new UnsupportedOperationException("Super calls with default arguments not supported in this target, function: execute");
        }
        if ((i & 2) != 0) {
            vKApiProgressListener = null;
        }
        if ((i & 4) != 0) {
            vKApiResponseParser = null;
        }
        return vKApiManager.execute(vKHttpPostCall, vKApiProgressListener, vKApiResponseParser);
    }

    public final <T> T execute(VKHttpPostCall call, VKApiProgressListener progress, VKApiResponseParser<T> parser) throws InterruptedException, VKApiException, IOException {
        Intrinsics.checkNotNullParameter(call, "call");
        return (T) executeWithExceptionAdjust(wrapCall(call, createPostMethodChainCall(call, progress, parser)));
    }

    protected <T> ChainCall<T> wrapCall(VKHttpPostCall call, ChainCall<? extends T> chainCall) {
        Intrinsics.checkNotNullParameter(call, "call");
        Intrinsics.checkNotNullParameter(chainCall, "chainCall");
        ValidationHandlerChainCall<T> validationHandlerChainCallCreateValidationHandlerChainCall = createValidationHandlerChainCall(call.getRetryCount(), chainCall);
        return call.getRetryCount() > 0 ? new InternalErrorRetryChainCall(this, call.getRetryCount(), validationHandlerChainCallCreateValidationHandlerChainCall) : validationHandlerChainCallCreateValidationHandlerChainCall;
    }

    protected <T> ValidationHandlerChainCall<T> createValidationHandlerChainCall(int retryCount, ChainCall<? extends T> chainCall) {
        Intrinsics.checkNotNullParameter(chainCall, "chainCall");
        return new ValidationHandlerChainCall<>(this, retryCount, chainCall);
    }

    protected <T> T executeWithExceptionAdjust(ChainCall<? extends T> cc) throws Exception {
        Intrinsics.checkNotNullParameter(cc, "cc");
        T tCall = cc.call(new ChainArgs());
        Intrinsics.checkNotNull(tCall);
        return tCall;
    }

    public static /* synthetic */ ChainCall createMethodChainCall$default(VKApiManager vKApiManager, VKMethodCall vKMethodCall, VKApiResponseParser vKApiResponseParser, int i, Object obj) {
        if (obj != null) {
            throw new UnsupportedOperationException("Super calls with default arguments not supported in this target, function: createMethodChainCall");
        }
        if ((i & 2) != 0) {
            vKApiResponseParser = null;
        }
        return vKApiManager.createMethodChainCall(vKMethodCall, vKApiResponseParser);
    }

    protected <T> ChainCall<T> createMethodChainCall(VKMethodCall call, VKApiResponseParser<T> parser) {
        Intrinsics.checkNotNullParameter(call, "call");
        return new MethodChainCall(this, getExecutor(), new OkHttpMethodCall.Builder().from(call), this.config.getDeviceId().getValue(), this.config.getLang(), parser);
    }

    protected <T> HttpPostChainCall<T> createPostMethodChainCall(VKHttpPostCall call, VKApiProgressListener progress, VKApiResponseParser<T> parser) {
        Intrinsics.checkNotNullParameter(call, "call");
        return new HttpPostChainCall<>(this, getExecutor(), call, progress, parser);
    }

    protected <T> TooManyRequestRetryChainCall<T> createTooManyRequestRetryChainCall(VKMethodCall call, ChainCall<? extends T> chainCall) {
        Intrinsics.checkNotNullParameter(call, "call");
        Intrinsics.checkNotNullParameter(chainCall, "chainCall");
        return new TooManyRequestRetryChainCall<>(this, call.getRetryCount(), TooManyRequestBackoffGlobal.INSTANCE, chainCall);
    }
}
