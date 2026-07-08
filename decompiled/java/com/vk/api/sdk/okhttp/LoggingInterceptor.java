package com.vk.api.sdk.okhttp;

import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import com.vk.api.sdk.utils.ThreadLocalDelegate;
import com.vk.api.sdk.utils.ThreadLocalDelegateKt;
import com.vk.api.sdk.utils.log.Logger;
import java.util.Collection;
import java.util.Collections;
import java.util.Map;
import kotlin.Lazy;
import kotlin.LazyKt;
import kotlin.Metadata;
import kotlin.TuplesKt;
import kotlin.collections.CollectionsKt;
import kotlin.collections.MapsKt;
import kotlin.jvm.functions.Function0;
import kotlin.jvm.functions.Function1;
import kotlin.jvm.internal.Intrinsics;
import kotlin.jvm.internal.PropertyReference1Impl;
import kotlin.jvm.internal.Reflection;
import kotlin.reflect.KProperty;
import kotlin.text.MatchResult;
import kotlin.text.Regex;
import kotlin.text.RegexOption;
import net.sf.json.util.JSONUtils;
import okhttp3.Interceptor;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import okhttp3.logging.HttpLoggingInterceptor;

/* JADX INFO: compiled from: LoggingInterceptor.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000R\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u001e\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0010\r\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\n\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0004\u0018\u0000 *2\u00020\u0001:\u0001*B\u0017\b\u0016\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005¢\u0006\u0002\u0010\u0006B#\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\f\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\t0\b\u0012\u0006\u0010\u0004\u001a\u00020\u0005¢\u0006\u0002\u0010\nJ\u0010\u0010$\u001a\u00020%2\u0006\u0010&\u001a\u00020'H\u0016J\u0010\u0010(\u001a\u00020\t2\u0006\u0010)\u001a\u00020\tH\u0002R\u001b\u0010\u000b\u001a\u00020\f8BX\u0082\u0084\u0002¢\u0006\f\n\u0004\b\u000f\u0010\u0010\u001a\u0004\b\r\u0010\u000eR\u000e\u0010\u0002\u001a\u00020\u0003X\u0082\u0004¢\u0006\u0002\n\u0000R\u0014\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\t0\bX\u0082\u0004¢\u0006\u0002\n\u0000R\u000e\u0010\u0004\u001a\u00020\u0005X\u0082\u0004¢\u0006\u0002\n\u0000R'\u0010\u0011\u001a\u000e\u0012\u0004\u0012\u00020\u0013\u0012\u0004\u0012\u00020\u00140\u00128BX\u0082\u0084\u0002¢\u0006\f\n\u0004\b\u0017\u0010\u0018\u001a\u0004\b\u0015\u0010\u0016R\u001b\u0010\u0019\u001a\u00020\u001a8BX\u0082\u0084\u0002¢\u0006\f\n\u0004\b\u001d\u0010\u0018\u001a\u0004\b\u001b\u0010\u001cR\u001b\u0010\u001e\u001a\u00020\u001a8BX\u0082\u0084\u0002¢\u0006\f\n\u0004\b \u0010\u0018\u001a\u0004\b\u001f\u0010\u001cR'\u0010!\u001a\u000e\u0012\u0004\u0012\u00020\u0013\u0012\u0004\u0012\u00020\u00140\u00128BX\u0082\u0084\u0002¢\u0006\f\n\u0004\b#\u0010\u0018\u001a\u0004\b\"\u0010\u0016¨\u0006+"}, d2 = {"Lcom/vk/api/sdk/okhttp/LoggingInterceptor;", "Lokhttp3/Interceptor;", "filterCredentials", "", "logger", "Lcom/vk/api/sdk/utils/log/Logger;", "(ZLcom/vk/api/sdk/utils/log/Logger;)V", "keysToFilter", "", "", "(ZLjava/util/Collection;Lcom/vk/api/sdk/utils/log/Logger;)V", "delegate", "Lokhttp3/logging/HttpLoggingInterceptor;", "getDelegate", "()Lokhttp3/logging/HttpLoggingInterceptor;", "delegate$delegate", "Lcom/vk/api/sdk/utils/ThreadLocalDelegate;", "sensitiveKeyRequestTransformer", "Lkotlin/Function1;", "Lkotlin/text/MatchResult;", "", "getSensitiveKeyRequestTransformer", "()Lkotlin/jvm/functions/Function1;", "sensitiveKeyRequestTransformer$delegate", "Lkotlin/Lazy;", "sensitiveKeysRequestRegex", "Lkotlin/text/Regex;", "getSensitiveKeysRequestRegex", "()Lkotlin/text/Regex;", "sensitiveKeysRequestRegex$delegate", "sensitiveKeysResponseRegex", "getSensitiveKeysResponseRegex", "sensitiveKeysResponseRegex$delegate", "sensitiveKeysResponseTransformer", "getSensitiveKeysResponseTransformer", "sensitiveKeysResponseTransformer$delegate", "intercept", "Lokhttp3/Response;", "chain", "Lokhttp3/Interceptor$Chain;", "removeSensitiveKeys", "msg", "Companion", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class LoggingInterceptor implements Interceptor {
    static final /* synthetic */ KProperty<Object>[] $$delegatedProperties = {Reflection.property1(new PropertyReference1Impl(LoggingInterceptor.class, "delegate", "getDelegate()Lokhttp3/logging/HttpLoggingInterceptor;", 0))};
    private static final Map<Logger.LogLevel, HttpLoggingInterceptor.Level> levelsMap = MapsKt.mapOf(TuplesKt.to(Logger.LogLevel.NONE, HttpLoggingInterceptor.Level.NONE), TuplesKt.to(Logger.LogLevel.ERROR, HttpLoggingInterceptor.Level.NONE), TuplesKt.to(Logger.LogLevel.WARNING, HttpLoggingInterceptor.Level.BASIC), TuplesKt.to(Logger.LogLevel.DEBUG, HttpLoggingInterceptor.Level.HEADERS), TuplesKt.to(Logger.LogLevel.VERBOSE, HttpLoggingInterceptor.Level.BODY), TuplesKt.to(Logger.LogLevel.NONE, HttpLoggingInterceptor.Level.NONE));

    /* JADX INFO: renamed from: delegate$delegate, reason: from kotlin metadata */
    private final ThreadLocalDelegate delegate;
    private final boolean filterCredentials;
    private final Collection<String> keysToFilter;
    private final Logger logger;

    /* JADX INFO: renamed from: sensitiveKeyRequestTransformer$delegate, reason: from kotlin metadata */
    private final Lazy sensitiveKeyRequestTransformer;

    /* JADX INFO: renamed from: sensitiveKeysRequestRegex$delegate, reason: from kotlin metadata */
    private final Lazy sensitiveKeysRequestRegex;

    /* JADX INFO: renamed from: sensitiveKeysResponseRegex$delegate, reason: from kotlin metadata */
    private final Lazy sensitiveKeysResponseRegex;

    /* JADX INFO: renamed from: sensitiveKeysResponseTransformer$delegate, reason: from kotlin metadata */
    private final Lazy sensitiveKeysResponseTransformer;

    public LoggingInterceptor(boolean z, Collection<String> keysToFilter, Logger logger) {
        Intrinsics.checkNotNullParameter(keysToFilter, "keysToFilter");
        Intrinsics.checkNotNullParameter(logger, "logger");
        this.filterCredentials = z;
        this.keysToFilter = keysToFilter;
        this.logger = logger;
        this.sensitiveKeysRequestRegex = LazyKt.lazy(new Function0<Regex>() { // from class: com.vk.api.sdk.okhttp.LoggingInterceptor$sensitiveKeysRequestRegex$2
            {
                super(0);
            }

            @Override // kotlin.jvm.functions.Function0
            public final Regex invoke() {
                String str = "(" + CollectionsKt.joinToString$default(this.this$0.keysToFilter, AESEncryptionHelper.SEPARATOR, null, null, 0, null, null, 62, null) + ")=[a-z0-9]+";
                Intrinsics.checkNotNullExpressionValue(str, "StringBuilder().apply {\n…]+\")\n        }.toString()");
                return new Regex(str, RegexOption.IGNORE_CASE);
            }
        });
        this.sensitiveKeyRequestTransformer = LazyKt.lazy(new Function0<Function1<? super MatchResult, ? extends String>>() { // from class: com.vk.api.sdk.okhttp.LoggingInterceptor$sensitiveKeyRequestTransformer$2
            @Override // kotlin.jvm.functions.Function0
            public final Function1<? super MatchResult, ? extends String> invoke() {
                return new Function1<MatchResult, String>() { // from class: com.vk.api.sdk.okhttp.LoggingInterceptor$sensitiveKeyRequestTransformer$2.1
                    @Override // kotlin.jvm.functions.Function1
                    public final String invoke(MatchResult match) {
                        Intrinsics.checkNotNullParameter(match, "match");
                        return match.getGroupValues().get(1) + "=<HIDE>";
                    }
                };
            }
        });
        this.sensitiveKeysResponseRegex = LazyKt.lazy(new Function0<Regex>() { // from class: com.vk.api.sdk.okhttp.LoggingInterceptor$sensitiveKeysResponseRegex$2
            {
                super(0);
            }

            @Override // kotlin.jvm.functions.Function0
            public final Regex invoke() {
                String str = "\"(" + CollectionsKt.joinToString$default(this.this$0.keysToFilter, AESEncryptionHelper.SEPARATOR, null, null, 0, null, null, 62, null) + ")\":\"[a-z0-9]+\"";
                Intrinsics.checkNotNullExpressionValue(str, "StringBuilder().apply {\n…\\\"\")\n        }.toString()");
                return new Regex(str, RegexOption.IGNORE_CASE);
            }
        });
        this.sensitiveKeysResponseTransformer = LazyKt.lazy(new Function0<Function1<? super MatchResult, ? extends String>>() { // from class: com.vk.api.sdk.okhttp.LoggingInterceptor$sensitiveKeysResponseTransformer$2
            @Override // kotlin.jvm.functions.Function0
            public final Function1<? super MatchResult, ? extends String> invoke() {
                return new Function1<MatchResult, String>() { // from class: com.vk.api.sdk.okhttp.LoggingInterceptor$sensitiveKeysResponseTransformer$2.1
                    @Override // kotlin.jvm.functions.Function1
                    public final String invoke(MatchResult match) {
                        Intrinsics.checkNotNullParameter(match, "match");
                        return JSONUtils.DOUBLE_QUOTE + match.getGroupValues().get(1) + "\":<HIDE>";
                    }
                };
            }
        });
        this.delegate = ThreadLocalDelegateKt.threadLocal(new Function0<HttpLoggingInterceptor>() { // from class: com.vk.api.sdk.okhttp.LoggingInterceptor$delegate$2
            {
                super(0);
            }

            @Override // kotlin.jvm.functions.Function0
            public final HttpLoggingInterceptor invoke() {
                final LoggingInterceptor loggingInterceptor = this.this$0;
                return new HttpLoggingInterceptor(new HttpLoggingInterceptor.Logger() { // from class: com.vk.api.sdk.okhttp.LoggingInterceptor$delegate$2.1
                    @Override // okhttp3.logging.HttpLoggingInterceptor.Logger
                    public void log(String message) {
                        Intrinsics.checkNotNullParameter(message, "message");
                        if (loggingInterceptor.filterCredentials) {
                            message = filterCredentials(message);
                        }
                        Logger.DefaultImpls.log$default(loggingInterceptor.logger, loggingInterceptor.logger.getLogLevel().getValue(), message, null, 4, null);
                    }

                    private final String filterCredentials(String msg) {
                        return loggingInterceptor.removeSensitiveKeys(msg);
                    }
                });
            }
        });
    }

    /* JADX WARN: 'this' call moved to the top of the method (can break code semantics) */
    public LoggingInterceptor(boolean z, Logger logger) {
        this(z, CollectionsKt.listOf((Object[]) new String[]{"access_token", "key", "client_secret"}), logger);
        Intrinsics.checkNotNullParameter(logger, "logger");
    }

    private final Regex getSensitiveKeysRequestRegex() {
        return (Regex) this.sensitiveKeysRequestRegex.getValue();
    }

    private final Function1<MatchResult, CharSequence> getSensitiveKeyRequestTransformer() {
        return (Function1) this.sensitiveKeyRequestTransformer.getValue();
    }

    private final Regex getSensitiveKeysResponseRegex() {
        return (Regex) this.sensitiveKeysResponseRegex.getValue();
    }

    private final Function1<MatchResult, CharSequence> getSensitiveKeysResponseTransformer() {
        return (Function1) this.sensitiveKeysResponseTransformer.getValue();
    }

    private final HttpLoggingInterceptor getDelegate() {
        return (HttpLoggingInterceptor) this.delegate.getValue(this, $$delegatedProperties[0]);
    }

    @Override // okhttp3.Interceptor
    public Response intercept(Interceptor.Chain chain) {
        Logger.LogLevel value;
        HttpLoggingInterceptor.Level level;
        Intrinsics.checkNotNullParameter(chain, "chain");
        Request request = chain.request();
        RequestBody requestBodyBody = request.body();
        long jContentLength = requestBodyBody != null ? requestBodyBody.contentLength() : 0L;
        LogLevelRequestTag logLevelRequestTag = (LogLevelRequestTag) request.tag(LogLevelRequestTag.class);
        if (logLevelRequestTag == null || (value = logLevelRequestTag.getLevel()) == null) {
            value = this.logger.getLogLevel().getValue();
        }
        HttpLoggingInterceptor delegate = getDelegate();
        if (jContentLength > 64 || jContentLength <= 0) {
            level = levelsMap.get(Collections.min(CollectionsKt.listOf((Object[]) new Logger.LogLevel[]{value, Logger.LogLevel.WARNING})));
        } else {
            level = levelsMap.get(value);
        }
        Intrinsics.checkNotNull(level);
        delegate.level(level);
        return getDelegate().intercept(chain);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public final String removeSensitiveKeys(String msg) {
        return getSensitiveKeysResponseRegex().replace(getSensitiveKeysRequestRegex().replace(msg, getSensitiveKeyRequestTransformer()), getSensitiveKeysResponseTransformer());
    }
}
