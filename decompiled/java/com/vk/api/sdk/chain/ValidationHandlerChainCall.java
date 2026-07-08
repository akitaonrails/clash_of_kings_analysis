package com.vk.api.sdk.chain;

import androidx.core.app.NotificationCompat;
import com.elex.chatservice.chatui.webview.WebViewActivity;
import com.vk.api.sdk.VKApiManager;
import com.vk.api.sdk.VKApiValidationHandler;
import com.vk.api.sdk.exceptions.VKApiException;
import com.vk.api.sdk.exceptions.VKApiExecutionException;
import java.util.concurrent.CountDownLatch;
import kotlin.Metadata;
import kotlin.Unit;
import kotlin.jvm.functions.Function3;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: ValidationHandlerChainCall.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000R\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0010\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0000\u0018\u0000*\u0004\b\u0000\u0010\u00012\b\u0012\u0004\u0012\u0002H\u00010\u0002B#\u0012\u0006\u0010\u0003\u001a\u00020\u0004\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\f\u0010\u0007\u001a\b\u0012\u0004\u0012\u00028\u00000\b¢\u0006\u0002\u0010\tJX\u0010\f\u001a\u0004\u0018\u0001H\u0001\"\u0004\b\u0001\u0010\u0001\"\u0004\b\u0002\u0010\r2\u0006\u0010\u000e\u001a\u00020\u000f2\b\u0010\u0010\u001a\u0004\u0018\u0001H\r2)\u0010\u0011\u001a%\u0012\u0004\u0012\u0002H\r\u0012\u0004\u0012\u00020\u000f\u0012\n\u0012\b\u0012\u0004\u0012\u0002H\u00010\u0013\u0012\u0004\u0012\u00020\u00140\u0012¢\u0006\u0002\b\u0015H\u0004¢\u0006\u0002\u0010\u0016J\u0017\u0010\u0017\u001a\u0004\u0018\u00018\u00002\u0006\u0010\u0018\u001a\u00020\u0019H\u0016¢\u0006\u0002\u0010\u001aJ\u0018\u0010\u001b\u001a\u00020\u00142\u0006\u0010\u001c\u001a\u00020\u001d2\u0006\u0010\u0018\u001a\u00020\u0019H\u0002J\u0018\u0010\u001e\u001a\u00020\u00142\u0006\u0010\u001c\u001a\u00020\u001d2\u0006\u0010\u0018\u001a\u00020\u0019H\u0002J\u0018\u0010\u001f\u001a\u00020\u00142\u0006\u0010\u001c\u001a\u00020\u001d2\u0006\u0010\u0018\u001a\u00020\u0019H\u0002J\u0010\u0010 \u001a\u00020\u00142\u0006\u0010\u001c\u001a\u00020\u001dH\u0002J\u001a\u0010!\u001a\u00020\u00142\b\u0010\"\u001a\u0004\u0018\u00010#2\u0006\u0010\u001c\u001a\u00020\u001dH\u0004R\u0017\u0010\u0007\u001a\b\u0012\u0004\u0012\u00028\u00000\b¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000b¨\u0006$"}, d2 = {"Lcom/vk/api/sdk/chain/ValidationHandlerChainCall;", "T", "Lcom/vk/api/sdk/chain/RetryChainCall;", "manager", "Lcom/vk/api/sdk/VKApiManager;", "retryLimit", "", "chain", "Lcom/vk/api/sdk/chain/ChainCall;", "(Lcom/vk/api/sdk/VKApiManager;ILcom/vk/api/sdk/chain/ChainCall;)V", "getChain", "()Lcom/vk/api/sdk/chain/ChainCall;", "awaitValidation", "H", WebViewActivity.EXTRA_KEY, "", "handler", "handlerMethod", "Lkotlin/Function3;", "Lcom/vk/api/sdk/VKApiValidationHandler$Callback;", "", "Lkotlin/ExtensionFunctionType;", "(Ljava/lang/String;Ljava/lang/Object;Lkotlin/jvm/functions/Function3;)Ljava/lang/Object;", NotificationCompat.CATEGORY_CALL, "args", "Lcom/vk/api/sdk/chain/ChainArgs;", "(Lcom/vk/api/sdk/chain/ChainArgs;)Ljava/lang/Object;", "handleCaptcha", "ex", "Lcom/vk/api/sdk/exceptions/VKApiExecutionException;", "handleException", "handleUserConfirmation", "handleValidation", "persistToken", "credentials", "Lcom/vk/api/sdk/VKApiValidationHandler$Credentials;", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class ValidationHandlerChainCall<T> extends RetryChainCall<T> {
    private final ChainCall<T> chain;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    /* JADX WARN: Multi-variable type inference failed */
    public ValidationHandlerChainCall(VKApiManager manager, int i, ChainCall<? extends T> chain) {
        super(manager, i);
        Intrinsics.checkNotNullParameter(manager, "manager");
        Intrinsics.checkNotNullParameter(chain, "chain");
        this.chain = chain;
    }

    public final ChainCall<T> getChain() {
        return this.chain;
    }

    @Override // com.vk.api.sdk.chain.ChainCall
    public T call(ChainArgs args) throws Exception {
        Intrinsics.checkNotNullParameter(args, "args");
        int retryLimit = getRetryLimit();
        if (retryLimit >= 0) {
            int i = 0;
            while (true) {
                try {
                    return this.chain.call(args);
                } catch (VKApiExecutionException e) {
                    handleException(e, args);
                    if (i == retryLimit) {
                        break;
                    }
                    i++;
                }
            }
        }
        throw new VKApiException("Can't confirm validation due to retry limit!");
    }

    private final void handleException(VKApiExecutionException ex, ChainArgs args) throws Exception {
        Unit unit;
        if (ex.isCaptchaError()) {
            handleCaptcha(ex, args);
            return;
        }
        if (ex.isValidationRequired()) {
            handleValidation(ex);
            return;
        }
        if (ex.isUserConfirmRequired()) {
            handleUserConfirmation(ex, args);
            return;
        }
        VKApiValidationHandler validationHandler = getManager().getValidationHandler();
        if (validationHandler != null) {
            validationHandler.tryToHandleException(ex, getManager());
            unit = Unit.INSTANCE;
        } else {
            unit = null;
        }
        if (unit == null) {
            throw ex;
        }
    }

    private final void handleUserConfirmation(VKApiExecutionException ex, ChainArgs args) throws VKApiExecutionException {
        Boolean bool = (Boolean) awaitValidation(ex.getUserConfirmText(), getManager().getValidationHandler(), ValidationHandlerChainCall$handleUserConfirmation$confirmation$1.INSTANCE);
        if (bool == null || Intrinsics.areEqual((Object) bool, (Object) false)) {
            throw ex;
        }
        args.setUserConfirmed(bool.booleanValue());
    }

    private final void handleValidation(VKApiExecutionException ex) throws VKApiExecutionException {
        persistToken((VKApiValidationHandler.Credentials) awaitValidation(ex.getValidationUrl(), getManager().getValidationHandler(), ValidationHandlerChainCall$handleValidation$credentials$1.INSTANCE), ex);
    }

    protected final void persistToken(VKApiValidationHandler.Credentials credentials, VKApiExecutionException ex) throws VKApiExecutionException {
        Intrinsics.checkNotNullParameter(ex, "ex");
        if (Intrinsics.areEqual(credentials, VKApiValidationHandler.Credentials.INSTANCE.getEMPTY())) {
            return;
        }
        if (credentials == null || !credentials.getIsValid()) {
            throw ex;
        }
        VKApiManager manager = getManager();
        String token = credentials.getToken();
        Intrinsics.checkNotNull(token);
        manager.setCredentials(token, credentials.getSecret());
    }

    private final void handleCaptcha(VKApiExecutionException ex, ChainArgs args) throws VKApiExecutionException {
        String str = (String) awaitValidation(ex.getCaptchaImg(), getManager().getValidationHandler(), ValidationHandlerChainCall$handleCaptcha$captcha$1.INSTANCE);
        if (str == null) {
            throw ex;
        }
        args.setCaptchaSid(ex.getCaptchaSid());
        args.setCaptchaKey(str);
    }

    protected final <T, H> T awaitValidation(String extra, H handler, Function3<? super H, ? super String, ? super VKApiValidationHandler.Callback<T>, Unit> handlerMethod) throws InterruptedException {
        Intrinsics.checkNotNullParameter(extra, "extra");
        Intrinsics.checkNotNullParameter(handlerMethod, "handlerMethod");
        if (handler == null) {
            return null;
        }
        CountDownLatch countDownLatch = new CountDownLatch(1);
        VKApiValidationHandler.Callback callback = new VKApiValidationHandler.Callback(countDownLatch);
        handlerMethod.invoke(handler, extra, callback);
        countDownLatch.await();
        return (T) callback.getValue();
    }
}
