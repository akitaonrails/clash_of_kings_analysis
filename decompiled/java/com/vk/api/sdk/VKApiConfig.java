package com.vk.api.sdk;

import android.content.Context;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.vk.api.sdk.VKOkHttpProvider;
import com.vk.api.sdk.exceptions.VKApiCodes;
import com.vk.api.sdk.utils.ApiMethodPriorityBackoff;
import com.vk.api.sdk.utils.log.DefaultApiLogger;
import com.vk.api.sdk.utils.log.Logger;
import java.util.concurrent.TimeUnit;
import kotlin.Lazy;
import kotlin.LazyKt;
import kotlin.Metadata;
import kotlin.jvm.functions.Function0;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: VKApiConfig.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000r\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\t\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b)\n\u0002\u0018\u0002\n\u0002\b\"\b\u0086\b\u0018\u0000 q2\u00020\u0001:\u0002pqB£\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\b\b\u0002\u0010\u0004\u001a\u00020\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t\u0012\u000e\b\u0002\u0010\n\u001a\b\u0012\u0004\u0012\u00020\f0\u000b\u0012\b\b\u0002\u0010\r\u001a\u00020\f\u0012\b\b\u0002\u0010\u000e\u001a\u00020\u000f\u0012\b\b\u0002\u0010\u0010\u001a\u00020\u0011\u0012\u000e\b\u0002\u0010\u0012\u001a\b\u0012\u0004\u0012\u00020\f0\u000b\u0012\u0010\b\u0002\u0010\u0013\u001a\n\u0012\u0006\u0012\u0004\u0018\u00010\f0\u000b\u0012\b\b\u0002\u0010\u0014\u001a\u00020\f\u0012\b\b\u0002\u0010\u0015\u001a\u00020\u0016\u0012\u000e\b\u0002\u0010\u0017\u001a\b\u0012\u0004\u0012\u00020\u00160\u000b\u0012\b\b\u0002\u0010\u0018\u001a\u00020\u0005\u0012\u000e\b\u0002\u0010\u0019\u001a\b\u0012\u0004\u0012\u00020\f0\u001a\u0012\u000e\b\u0002\u0010\u001b\u001a\b\u0012\u0004\u0012\u00020\f0\u001a\u0012\b\b\u0002\u0010\u001c\u001a\u00020\u001d\u0012\u000e\b\u0002\u0010\u001e\u001a\b\u0012\u0004\u0012\u00020\f0\u000b\u0012\b\b\u0002\u0010\u001f\u001a\u00020 \u0012\b\b\u0002\u0010!\u001a\u00020\"\u0012\u0010\b\u0002\u0010#\u001a\n\u0012\u0006\u0012\u0004\u0018\u00010\f0\u000b\u0012\b\b\u0002\u0010$\u001a\u00020\u0016\u0012\n\b\u0002\u0010%\u001a\u0004\u0018\u00010&¢\u0006\u0002\u0010'J\u0006\u0010O\u001a\u00020PJ\u000e\u0010Q\u001a\u00020P2\u0006\u0010\u0002\u001a\u00020\u0003J\t\u0010R\u001a\u00020\u0003HÆ\u0003J\u0016\u0010S\u001a\n\u0012\u0006\u0012\u0004\u0018\u00010\f0\u000bHÀ\u0003¢\u0006\u0002\bTJ\t\u0010U\u001a\u00020\fHÆ\u0003J\t\u0010V\u001a\u00020\u0016HÆ\u0003J\u000f\u0010W\u001a\b\u0012\u0004\u0012\u00020\u00160\u000bHÆ\u0003J\t\u0010X\u001a\u00020\u0005HÆ\u0003J\u000f\u0010Y\u001a\b\u0012\u0004\u0012\u00020\f0\u001aHÆ\u0003J\u000f\u0010Z\u001a\b\u0012\u0004\u0012\u00020\f0\u001aHÆ\u0003J\t\u0010[\u001a\u00020\u001dHÆ\u0003J\u000f\u0010\\\u001a\b\u0012\u0004\u0012\u00020\f0\u000bHÆ\u0003J\t\u0010]\u001a\u00020 HÆ\u0003J\t\u0010^\u001a\u00020\u0005HÆ\u0003J\t\u0010_\u001a\u00020\"HÆ\u0003J\u0011\u0010`\u001a\n\u0012\u0006\u0012\u0004\u0018\u00010\f0\u000bHÆ\u0003J\t\u0010a\u001a\u00020\u0016HÆ\u0003J\u000b\u0010b\u001a\u0004\u0018\u00010&HÆ\u0003J\u000b\u0010c\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010d\u001a\u0004\u0018\u00010\tHÆ\u0003J\u000f\u0010e\u001a\b\u0012\u0004\u0012\u00020\f0\u000bHÆ\u0003J\t\u0010f\u001a\u00020\fHÆ\u0003J\t\u0010g\u001a\u00020\u000fHÆ\u0003J\t\u0010h\u001a\u00020\u0011HÆ\u0003J\u0014\u0010i\u001a\b\u0012\u0004\u0012\u00020\f0\u000bHÀ\u0003¢\u0006\u0002\bjJ©\u0002\u0010k\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\u000e\b\u0002\u0010\n\u001a\b\u0012\u0004\u0012\u00020\f0\u000b2\b\b\u0002\u0010\r\u001a\u00020\f2\b\b\u0002\u0010\u000e\u001a\u00020\u000f2\b\b\u0002\u0010\u0010\u001a\u00020\u00112\u000e\b\u0002\u0010\u0012\u001a\b\u0012\u0004\u0012\u00020\f0\u000b2\u0010\b\u0002\u0010\u0013\u001a\n\u0012\u0006\u0012\u0004\u0018\u00010\f0\u000b2\b\b\u0002\u0010\u0014\u001a\u00020\f2\b\b\u0002\u0010\u0015\u001a\u00020\u00162\u000e\b\u0002\u0010\u0017\u001a\b\u0012\u0004\u0012\u00020\u00160\u000b2\b\b\u0002\u0010\u0018\u001a\u00020\u00052\u000e\b\u0002\u0010\u0019\u001a\b\u0012\u0004\u0012\u00020\f0\u001a2\u000e\b\u0002\u0010\u001b\u001a\b\u0012\u0004\u0012\u00020\f0\u001a2\b\b\u0002\u0010\u001c\u001a\u00020\u001d2\u000e\b\u0002\u0010\u001e\u001a\b\u0012\u0004\u0012\u00020\f0\u000b2\b\b\u0002\u0010\u001f\u001a\u00020 2\b\b\u0002\u0010!\u001a\u00020\"2\u0010\b\u0002\u0010#\u001a\n\u0012\u0006\u0012\u0004\u0018\u00010\f0\u000b2\b\b\u0002\u0010$\u001a\u00020\u00162\n\b\u0002\u0010%\u001a\u0004\u0018\u00010&HÆ\u0001J\u0013\u0010l\u001a\u00020\u00162\b\u0010m\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010n\u001a\u00020\u0005HÖ\u0001J\t\u0010o\u001a\u00020\fHÖ\u0001R\u001a\u0010\u0012\u001a\b\u0012\u0004\u0012\u00020\f0\u000bX\u0080\u0004¢\u0006\b\n\u0000\u001a\u0004\b(\u0010)R\u0013\u0010\b\u001a\u0004\u0018\u00010\t¢\u0006\b\n\u0000\u001a\u0004\b*\u0010+R\u0011\u0010!\u001a\u00020\"¢\u0006\b\n\u0000\u001a\u0004\b,\u0010-R\u0011\u0010\u0004\u001a\u00020\u0005¢\u0006\b\n\u0000\u001a\u0004\b.\u0010/R\u0011\u0010\u0018\u001a\u00020\u0005¢\u0006\b\n\u0000\u001a\u0004\b0\u0010/R\u0011\u0010\u0014\u001a\u00020\f¢\u0006\b\n\u0000\u001a\u0004\b1\u00102R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b3\u00104R\u0017\u0010\u001e\u001a\b\u0012\u0004\u0012\u00020\f0\u000b¢\u0006\b\n\u0000\u001a\u0004\b5\u0010)R\u0017\u0010\u0017\u001a\b\u0012\u0004\u0012\u00020\u00160\u000b¢\u0006\b\n\u0000\u001a\u0004\b6\u0010)R\u0017\u0010\n\u001a\b\u0012\u0004\u0012\u00020\f0\u000b¢\u0006\b\n\u0000\u001a\u0004\b7\u0010)R\u0011\u0010$\u001a\u00020\u0016¢\u0006\b\n\u0000\u001a\u0004\b8\u00109R\u0019\u0010#\u001a\n\u0012\u0006\u0012\u0004\u0018\u00010\f0\u000b¢\u0006\b\n\u0000\u001a\u0004\b:\u0010)R\u0017\u0010\u0019\u001a\b\u0012\u0004\u0012\u00020\f0\u001a¢\u0006\b\n\u0000\u001a\u0004\b;\u0010<R\u0011\u0010\u001c\u001a\u00020\u001d¢\u0006\b\n\u0000\u001a\u0004\b=\u0010>R\u0011\u0010?\u001a\u00020\f8F¢\u0006\u0006\u001a\u0004\b@\u00102R\u0017\u0010\u001b\u001a\b\u0012\u0004\u0012\u00020\f0\u001a¢\u0006\b\n\u0000\u001a\u0004\bA\u0010<R\u0011\u0010\u0015\u001a\u00020\u0016¢\u0006\b\n\u0000\u001a\u0004\bB\u00109R\u0011\u0010\u0010\u001a\u00020\u0011¢\u0006\b\n\u0000\u001a\u0004\bC\u0010DR\u0011\u0010\u000e\u001a\u00020\u000f¢\u0006\b\n\u0000\u001a\u0004\bE\u0010FR\u0011\u0010\u001f\u001a\u00020 ¢\u0006\b\n\u0000\u001a\u0004\bG\u0010HR\u0013\u0010%\u001a\u0004\u0018\u00010&¢\u0006\b\n\u0000\u001a\u0004\bI\u0010JR\u001c\u0010\u0013\u001a\n\u0012\u0006\u0012\u0004\u0018\u00010\f0\u000bX\u0080\u0004¢\u0006\b\n\u0000\u001a\u0004\bK\u0010)R\u0013\u0010\u0006\u001a\u0004\u0018\u00010\u0007¢\u0006\b\n\u0000\u001a\u0004\bL\u0010MR\u0011\u0010\r\u001a\u00020\f¢\u0006\b\n\u0000\u001a\u0004\bN\u00102¨\u0006r"}, d2 = {"Lcom/vk/api/sdk/VKApiConfig;", "", "context", "Landroid/content/Context;", "appId", "", "validationHandler", "Lcom/vk/api/sdk/VKApiValidationHandler;", "apiCallListener", "Lcom/vk/api/sdk/VKApiCallListener;", "deviceId", "Lkotlin/Lazy;", "", "version", "okHttpProvider", "Lcom/vk/api/sdk/VKOkHttpProvider;", "logger", "Lcom/vk/api/sdk/utils/log/Logger;", SDKConstants.PARAM_ACCESS_TOKEN, "secret", "clientSecret", "logFilterCredentials", "", "debugCycleCalls", "callsPerSecondLimit", "httpApiHostProvider", "Lkotlin/Function0;", "langProvider", "keyValueStorage", "Lcom/vk/api/sdk/VKKeyValueStorage;", "customApiEndpoint", "rateLimitBackoffTimeoutMs", "", "apiMethodPriorityBackoff", "Lcom/vk/api/sdk/utils/ApiMethodPriorityBackoff;", "externalDeviceId", "enableAnonymousToken", "responseValidator", "Lcom/vk/api/sdk/VKApiResponseValidator;", "(Landroid/content/Context;ILcom/vk/api/sdk/VKApiValidationHandler;Lcom/vk/api/sdk/VKApiCallListener;Lkotlin/Lazy;Ljava/lang/String;Lcom/vk/api/sdk/VKOkHttpProvider;Lcom/vk/api/sdk/utils/log/Logger;Lkotlin/Lazy;Lkotlin/Lazy;Ljava/lang/String;ZLkotlin/Lazy;ILkotlin/jvm/functions/Function0;Lkotlin/jvm/functions/Function0;Lcom/vk/api/sdk/VKKeyValueStorage;Lkotlin/Lazy;JLcom/vk/api/sdk/utils/ApiMethodPriorityBackoff;Lkotlin/Lazy;ZLcom/vk/api/sdk/VKApiResponseValidator;)V", "getAccessToken$vkcore_release", "()Lkotlin/Lazy;", "getApiCallListener", "()Lcom/vk/api/sdk/VKApiCallListener;", "getApiMethodPriorityBackoff", "()Lcom/vk/api/sdk/utils/ApiMethodPriorityBackoff;", "getAppId", "()I", "getCallsPerSecondLimit", "getClientSecret", "()Ljava/lang/String;", "getContext", "()Landroid/content/Context;", "getCustomApiEndpoint", "getDebugCycleCalls", "getDeviceId", "getEnableAnonymousToken", "()Z", "getExternalDeviceId", "getHttpApiHostProvider", "()Lkotlin/jvm/functions/Function0;", "getKeyValueStorage", "()Lcom/vk/api/sdk/VKKeyValueStorage;", VKApiCodes.PARAM_LANG, "getLang", "getLangProvider", "getLogFilterCredentials", "getLogger", "()Lcom/vk/api/sdk/utils/log/Logger;", "getOkHttpProvider", "()Lcom/vk/api/sdk/VKOkHttpProvider;", "getRateLimitBackoffTimeoutMs", "()J", "getResponseValidator", "()Lcom/vk/api/sdk/VKApiResponseValidator;", "getSecret$vkcore_release", "getValidationHandler", "()Lcom/vk/api/sdk/VKApiValidationHandler;", "getVersion", "buildUpon", "Lcom/vk/api/sdk/VKApiConfig$Builder;", "builder", "component1", "component10", "component10$vkcore_release", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component18", "component19", "component2", "component20", "component21", "component22", "component23", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "component9$vkcore_release", "copy", "equals", "other", "hashCode", "toString", "Builder", "Companion", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class VKApiConfig {
    public static final String DEFAULT_API_DOMAIN = "api.vk.com";
    public static final String DEFAULT_API_ENDPOINT = "https://api.vk.com/method";
    public static final String DEFAULT_API_VERSION = "5.131";
    public static final String DEFAULT_DOMAIN = "vk.com";
    public static final String DEFAULT_LANGUAGE = "en";
    public static final String DEFAULT_OAUTH_DOMAIN = "oauth.vk.com";
    public static final String DEFAULT_STATIC_DOMAIN = "static.vk.com";
    private final Lazy<String> accessToken;
    private final VKApiCallListener apiCallListener;
    private final ApiMethodPriorityBackoff apiMethodPriorityBackoff;
    private final int appId;
    private final int callsPerSecondLimit;
    private final String clientSecret;
    private final Context context;
    private final Lazy<String> customApiEndpoint;
    private final Lazy<Boolean> debugCycleCalls;
    private final Lazy<String> deviceId;
    private final boolean enableAnonymousToken;
    private final Lazy<String> externalDeviceId;
    private final Function0<String> httpApiHostProvider;
    private final VKKeyValueStorage keyValueStorage;
    private final Function0<String> langProvider;
    private final boolean logFilterCredentials;
    private final Logger logger;
    private final VKOkHttpProvider okHttpProvider;
    private final long rateLimitBackoffTimeoutMs;
    private final VKApiResponseValidator responseValidator;
    private final Lazy<String> secret;
    private final VKApiValidationHandler validationHandler;
    private final String version;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKApiConfig copy$default(VKApiConfig vKApiConfig, Context context, int i, VKApiValidationHandler vKApiValidationHandler, VKApiCallListener vKApiCallListener, Lazy lazy, String str, VKOkHttpProvider vKOkHttpProvider, Logger logger, Lazy lazy2, Lazy lazy3, String str2, boolean z, Lazy lazy4, int i2, Function0 function0, Function0 function02, VKKeyValueStorage vKKeyValueStorage, Lazy lazy5, long j, ApiMethodPriorityBackoff apiMethodPriorityBackoff, Lazy lazy6, boolean z2, VKApiResponseValidator vKApiResponseValidator, int i3, Object obj) {
        return vKApiConfig.copy((i3 & 1) != 0 ? vKApiConfig.context : context, (i3 & 2) != 0 ? vKApiConfig.appId : i, (i3 & 4) != 0 ? vKApiConfig.validationHandler : vKApiValidationHandler, (i3 & 8) != 0 ? vKApiConfig.apiCallListener : vKApiCallListener, (i3 & 16) != 0 ? vKApiConfig.deviceId : lazy, (i3 & 32) != 0 ? vKApiConfig.version : str, (i3 & 64) != 0 ? vKApiConfig.okHttpProvider : vKOkHttpProvider, (i3 & 128) != 0 ? vKApiConfig.logger : logger, (i3 & 256) != 0 ? vKApiConfig.accessToken : lazy2, (i3 & 512) != 0 ? vKApiConfig.secret : lazy3, (i3 & 1024) != 0 ? vKApiConfig.clientSecret : str2, (i3 & 2048) != 0 ? vKApiConfig.logFilterCredentials : z, (i3 & 4096) != 0 ? vKApiConfig.debugCycleCalls : lazy4, (i3 & 8192) != 0 ? vKApiConfig.callsPerSecondLimit : i2, (i3 & 16384) != 0 ? vKApiConfig.httpApiHostProvider : function0, (i3 & 32768) != 0 ? vKApiConfig.langProvider : function02, (i3 & 65536) != 0 ? vKApiConfig.keyValueStorage : vKKeyValueStorage, (i3 & 131072) != 0 ? vKApiConfig.customApiEndpoint : lazy5, (i3 & 262144) != 0 ? vKApiConfig.rateLimitBackoffTimeoutMs : j, (i3 & 524288) != 0 ? vKApiConfig.apiMethodPriorityBackoff : apiMethodPriorityBackoff, (1048576 & i3) != 0 ? vKApiConfig.externalDeviceId : lazy6, (i3 & 2097152) != 0 ? vKApiConfig.enableAnonymousToken : z2, (i3 & 4194304) != 0 ? vKApiConfig.responseValidator : vKApiResponseValidator);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Context getContext() {
        return this.context;
    }

    public final Lazy<String> component10$vkcore_release() {
        return this.secret;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final String getClientSecret() {
        return this.clientSecret;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final boolean getLogFilterCredentials() {
        return this.logFilterCredentials;
    }

    public final Lazy<Boolean> component13() {
        return this.debugCycleCalls;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final int getCallsPerSecondLimit() {
        return this.callsPerSecondLimit;
    }

    public final Function0<String> component15() {
        return this.httpApiHostProvider;
    }

    public final Function0<String> component16() {
        return this.langProvider;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final VKKeyValueStorage getKeyValueStorage() {
        return this.keyValueStorage;
    }

    public final Lazy<String> component18() {
        return this.customApiEndpoint;
    }

    /* JADX INFO: renamed from: component19, reason: from getter */
    public final long getRateLimitBackoffTimeoutMs() {
        return this.rateLimitBackoffTimeoutMs;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getAppId() {
        return this.appId;
    }

    /* JADX INFO: renamed from: component20, reason: from getter */
    public final ApiMethodPriorityBackoff getApiMethodPriorityBackoff() {
        return this.apiMethodPriorityBackoff;
    }

    public final Lazy<String> component21() {
        return this.externalDeviceId;
    }

    /* JADX INFO: renamed from: component22, reason: from getter */
    public final boolean getEnableAnonymousToken() {
        return this.enableAnonymousToken;
    }

    /* JADX INFO: renamed from: component23, reason: from getter */
    public final VKApiResponseValidator getResponseValidator() {
        return this.responseValidator;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final VKApiValidationHandler getValidationHandler() {
        return this.validationHandler;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final VKApiCallListener getApiCallListener() {
        return this.apiCallListener;
    }

    public final Lazy<String> component5() {
        return this.deviceId;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getVersion() {
        return this.version;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final VKOkHttpProvider getOkHttpProvider() {
        return this.okHttpProvider;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Logger getLogger() {
        return this.logger;
    }

    public final Lazy<String> component9$vkcore_release() {
        return this.accessToken;
    }

    public final VKApiConfig copy(Context context, int appId, VKApiValidationHandler validationHandler, VKApiCallListener apiCallListener, Lazy<String> deviceId, String version, VKOkHttpProvider okHttpProvider, Logger logger, Lazy<String> accessToken, Lazy<String> secret, String clientSecret, boolean logFilterCredentials, Lazy<Boolean> debugCycleCalls, int callsPerSecondLimit, Function0<String> httpApiHostProvider, Function0<String> langProvider, VKKeyValueStorage keyValueStorage, Lazy<String> customApiEndpoint, long rateLimitBackoffTimeoutMs, ApiMethodPriorityBackoff apiMethodPriorityBackoff, Lazy<String> externalDeviceId, boolean enableAnonymousToken, VKApiResponseValidator responseValidator) {
        Intrinsics.checkNotNullParameter(context, "context");
        Intrinsics.checkNotNullParameter(deviceId, "deviceId");
        Intrinsics.checkNotNullParameter(version, "version");
        Intrinsics.checkNotNullParameter(okHttpProvider, "okHttpProvider");
        Intrinsics.checkNotNullParameter(logger, "logger");
        Intrinsics.checkNotNullParameter(accessToken, "accessToken");
        Intrinsics.checkNotNullParameter(secret, "secret");
        Intrinsics.checkNotNullParameter(clientSecret, "clientSecret");
        Intrinsics.checkNotNullParameter(debugCycleCalls, "debugCycleCalls");
        Intrinsics.checkNotNullParameter(httpApiHostProvider, "httpApiHostProvider");
        Intrinsics.checkNotNullParameter(langProvider, "langProvider");
        Intrinsics.checkNotNullParameter(keyValueStorage, "keyValueStorage");
        Intrinsics.checkNotNullParameter(customApiEndpoint, "customApiEndpoint");
        Intrinsics.checkNotNullParameter(apiMethodPriorityBackoff, "apiMethodPriorityBackoff");
        Intrinsics.checkNotNullParameter(externalDeviceId, "externalDeviceId");
        return new VKApiConfig(context, appId, validationHandler, apiCallListener, deviceId, version, okHttpProvider, logger, accessToken, secret, clientSecret, logFilterCredentials, debugCycleCalls, callsPerSecondLimit, httpApiHostProvider, langProvider, keyValueStorage, customApiEndpoint, rateLimitBackoffTimeoutMs, apiMethodPriorityBackoff, externalDeviceId, enableAnonymousToken, responseValidator);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof VKApiConfig)) {
            return false;
        }
        VKApiConfig vKApiConfig = (VKApiConfig) other;
        return Intrinsics.areEqual(this.context, vKApiConfig.context) && this.appId == vKApiConfig.appId && Intrinsics.areEqual(this.validationHandler, vKApiConfig.validationHandler) && Intrinsics.areEqual(this.apiCallListener, vKApiConfig.apiCallListener) && Intrinsics.areEqual(this.deviceId, vKApiConfig.deviceId) && Intrinsics.areEqual(this.version, vKApiConfig.version) && Intrinsics.areEqual(this.okHttpProvider, vKApiConfig.okHttpProvider) && Intrinsics.areEqual(this.logger, vKApiConfig.logger) && Intrinsics.areEqual(this.accessToken, vKApiConfig.accessToken) && Intrinsics.areEqual(this.secret, vKApiConfig.secret) && Intrinsics.areEqual(this.clientSecret, vKApiConfig.clientSecret) && this.logFilterCredentials == vKApiConfig.logFilterCredentials && Intrinsics.areEqual(this.debugCycleCalls, vKApiConfig.debugCycleCalls) && this.callsPerSecondLimit == vKApiConfig.callsPerSecondLimit && Intrinsics.areEqual(this.httpApiHostProvider, vKApiConfig.httpApiHostProvider) && Intrinsics.areEqual(this.langProvider, vKApiConfig.langProvider) && Intrinsics.areEqual(this.keyValueStorage, vKApiConfig.keyValueStorage) && Intrinsics.areEqual(this.customApiEndpoint, vKApiConfig.customApiEndpoint) && this.rateLimitBackoffTimeoutMs == vKApiConfig.rateLimitBackoffTimeoutMs && Intrinsics.areEqual(this.apiMethodPriorityBackoff, vKApiConfig.apiMethodPriorityBackoff) && Intrinsics.areEqual(this.externalDeviceId, vKApiConfig.externalDeviceId) && this.enableAnonymousToken == vKApiConfig.enableAnonymousToken && Intrinsics.areEqual(this.responseValidator, vKApiConfig.responseValidator);
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r1v22, types: [int] */
    /* JADX WARN: Type inference failed for: r1v41 */
    /* JADX WARN: Type inference failed for: r1v44 */
    /* JADX WARN: Type inference failed for: r3v0 */
    /* JADX WARN: Type inference failed for: r3v1, types: [int] */
    /* JADX WARN: Type inference failed for: r3v2 */
    public int hashCode() {
        int iHashCode = ((this.context.hashCode() * 31) + this.appId) * 31;
        VKApiValidationHandler vKApiValidationHandler = this.validationHandler;
        int iHashCode2 = (iHashCode + (vKApiValidationHandler == null ? 0 : vKApiValidationHandler.hashCode())) * 31;
        VKApiCallListener vKApiCallListener = this.apiCallListener;
        int iHashCode3 = (((((((((((((((iHashCode2 + (vKApiCallListener == null ? 0 : vKApiCallListener.hashCode())) * 31) + this.deviceId.hashCode()) * 31) + this.version.hashCode()) * 31) + this.okHttpProvider.hashCode()) * 31) + this.logger.hashCode()) * 31) + this.accessToken.hashCode()) * 31) + this.secret.hashCode()) * 31) + this.clientSecret.hashCode()) * 31;
        boolean z = this.logFilterCredentials;
        ?? r1 = z;
        if (z) {
            r1 = 1;
        }
        int iHashCode4 = (((((((((((((((((((iHashCode3 + r1) * 31) + this.debugCycleCalls.hashCode()) * 31) + this.callsPerSecondLimit) * 31) + this.httpApiHostProvider.hashCode()) * 31) + this.langProvider.hashCode()) * 31) + this.keyValueStorage.hashCode()) * 31) + this.customApiEndpoint.hashCode()) * 31) + VKApiConfig$$ExternalSyntheticBackport0.m(this.rateLimitBackoffTimeoutMs)) * 31) + this.apiMethodPriorityBackoff.hashCode()) * 31) + this.externalDeviceId.hashCode()) * 31;
        boolean z2 = this.enableAnonymousToken;
        int i = (iHashCode4 + (z2 ? 1 : z2)) * 31;
        VKApiResponseValidator vKApiResponseValidator = this.responseValidator;
        return i + (vKApiResponseValidator != null ? vKApiResponseValidator.hashCode() : 0);
    }

    public String toString() {
        return "VKApiConfig(context=" + this.context + ", appId=" + this.appId + ", validationHandler=" + this.validationHandler + ", apiCallListener=" + this.apiCallListener + ", deviceId=" + this.deviceId + ", version=" + this.version + ", okHttpProvider=" + this.okHttpProvider + ", logger=" + this.logger + ", accessToken=" + this.accessToken + ", secret=" + this.secret + ", clientSecret=" + this.clientSecret + ", logFilterCredentials=" + this.logFilterCredentials + ", debugCycleCalls=" + this.debugCycleCalls + ", callsPerSecondLimit=" + this.callsPerSecondLimit + ", httpApiHostProvider=" + this.httpApiHostProvider + ", langProvider=" + this.langProvider + ", keyValueStorage=" + this.keyValueStorage + ", customApiEndpoint=" + this.customApiEndpoint + ", rateLimitBackoffTimeoutMs=" + this.rateLimitBackoffTimeoutMs + ", apiMethodPriorityBackoff=" + this.apiMethodPriorityBackoff + ", externalDeviceId=" + this.externalDeviceId + ", enableAnonymousToken=" + this.enableAnonymousToken + ", responseValidator=" + this.responseValidator + ')';
    }

    public VKApiConfig(Context context, int i, VKApiValidationHandler vKApiValidationHandler, VKApiCallListener vKApiCallListener, Lazy<String> deviceId, String version, VKOkHttpProvider okHttpProvider, Logger logger, Lazy<String> accessToken, Lazy<String> secret, String clientSecret, boolean z, Lazy<Boolean> debugCycleCalls, int i2, Function0<String> httpApiHostProvider, Function0<String> langProvider, VKKeyValueStorage keyValueStorage, Lazy<String> customApiEndpoint, long j, ApiMethodPriorityBackoff apiMethodPriorityBackoff, Lazy<String> externalDeviceId, boolean z2, VKApiResponseValidator vKApiResponseValidator) {
        Intrinsics.checkNotNullParameter(context, "context");
        Intrinsics.checkNotNullParameter(deviceId, "deviceId");
        Intrinsics.checkNotNullParameter(version, "version");
        Intrinsics.checkNotNullParameter(okHttpProvider, "okHttpProvider");
        Intrinsics.checkNotNullParameter(logger, "logger");
        Intrinsics.checkNotNullParameter(accessToken, "accessToken");
        Intrinsics.checkNotNullParameter(secret, "secret");
        Intrinsics.checkNotNullParameter(clientSecret, "clientSecret");
        Intrinsics.checkNotNullParameter(debugCycleCalls, "debugCycleCalls");
        Intrinsics.checkNotNullParameter(httpApiHostProvider, "httpApiHostProvider");
        Intrinsics.checkNotNullParameter(langProvider, "langProvider");
        Intrinsics.checkNotNullParameter(keyValueStorage, "keyValueStorage");
        Intrinsics.checkNotNullParameter(customApiEndpoint, "customApiEndpoint");
        Intrinsics.checkNotNullParameter(apiMethodPriorityBackoff, "apiMethodPriorityBackoff");
        Intrinsics.checkNotNullParameter(externalDeviceId, "externalDeviceId");
        this.context = context;
        this.appId = i;
        this.validationHandler = vKApiValidationHandler;
        this.apiCallListener = vKApiCallListener;
        this.deviceId = deviceId;
        this.version = version;
        this.okHttpProvider = okHttpProvider;
        this.logger = logger;
        this.accessToken = accessToken;
        this.secret = secret;
        this.clientSecret = clientSecret;
        this.logFilterCredentials = z;
        this.debugCycleCalls = debugCycleCalls;
        this.callsPerSecondLimit = i2;
        this.httpApiHostProvider = httpApiHostProvider;
        this.langProvider = langProvider;
        this.keyValueStorage = keyValueStorage;
        this.customApiEndpoint = customApiEndpoint;
        this.rateLimitBackoffTimeoutMs = j;
        this.apiMethodPriorityBackoff = apiMethodPriorityBackoff;
        this.externalDeviceId = externalDeviceId;
        this.enableAnonymousToken = z2;
        this.responseValidator = vKApiResponseValidator;
    }

    public final Context getContext() {
        return this.context;
    }

    public final int getAppId() {
        return this.appId;
    }

    public final VKApiValidationHandler getValidationHandler() {
        return this.validationHandler;
    }

    public final VKApiCallListener getApiCallListener() {
        return this.apiCallListener;
    }

    public /* synthetic */ VKApiConfig(Context context, int i, VKApiValidationHandler vKApiValidationHandler, VKApiCallListener vKApiCallListener, Lazy lazy, String str, VKOkHttpProvider vKOkHttpProvider, Logger logger, Lazy lazy2, Lazy lazy3, String str2, boolean z, Lazy lazy4, int i2, Function0 function0, Function0 function02, VKKeyValueStorage vKKeyValueStorage, Lazy lazy5, long j, ApiMethodPriorityBackoff apiMethodPriorityBackoff, Lazy lazy6, boolean z2, VKApiResponseValidator vKApiResponseValidator, int i3, DefaultConstructorMarker defaultConstructorMarker) {
        Lazy lazy7;
        int i4;
        VKPreferencesKeyValueStorage vKPreferencesKeyValueStorage;
        Lazy lazy8;
        long millis;
        int i5 = (i3 & 2) != 0 ? 0 : i;
        VKApiValidationHandler vKApiValidationHandler2 = (i3 & 4) != 0 ? null : vKApiValidationHandler;
        VKApiCallListener vKApiCallListener2 = (i3 & 8) != 0 ? null : vKApiCallListener;
        Lazy lazy9 = (i3 & 16) != 0 ? LazyKt.lazy(new Function0<String>() { // from class: com.vk.api.sdk.VKApiConfig.1
            @Override // kotlin.jvm.functions.Function0
            public final String invoke() {
                return "";
            }
        }) : lazy;
        String str3 = (i3 & 32) != 0 ? DEFAULT_API_VERSION : str;
        VKOkHttpProvider.DefaultProvider defaultProvider = (i3 & 64) != 0 ? new VKOkHttpProvider.DefaultProvider() : vKOkHttpProvider;
        DefaultApiLogger defaultApiLogger = (i3 & 128) != 0 ? new DefaultApiLogger(LazyKt.lazy(new Function0<Logger.LogLevel>() { // from class: com.vk.api.sdk.VKApiConfig.2
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // kotlin.jvm.functions.Function0
            public final Logger.LogLevel invoke() {
                return Logger.LogLevel.NONE;
            }
        }), "VKSdkApi") : logger;
        Lazy lazy10 = (i3 & 256) != 0 ? LazyKt.lazy(new Function0<String>() { // from class: com.vk.api.sdk.VKApiConfig.3
            @Override // kotlin.jvm.functions.Function0
            public final String invoke() {
                return "";
            }
        }) : lazy2;
        Lazy lazy11 = (i3 & 512) != 0 ? LazyKt.lazy(new Function0() { // from class: com.vk.api.sdk.VKApiConfig.4
            @Override // kotlin.jvm.functions.Function0
            public final Void invoke() {
                return null;
            }
        }) : lazy3;
        String str4 = (i3 & 1024) != 0 ? "" : str2;
        boolean z3 = (i3 & 2048) != 0 ? true : z;
        Lazy lazy12 = (i3 & 4096) != 0 ? LazyKt.lazy(new Function0<Boolean>() { // from class: com.vk.api.sdk.VKApiConfig.5
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // kotlin.jvm.functions.Function0
            public final Boolean invoke() {
                return false;
            }
        }) : lazy4;
        int i6 = (i3 & 8192) != 0 ? 3 : i2;
        AnonymousClass6 anonymousClass6 = (i3 & 16384) != 0 ? new Function0<String>() { // from class: com.vk.api.sdk.VKApiConfig.6
            @Override // kotlin.jvm.functions.Function0
            public final String invoke() {
                return VKApiConfig.DEFAULT_API_DOMAIN;
            }
        } : function0;
        AnonymousClass7 anonymousClass7 = (i3 & 32768) != 0 ? new Function0<String>() { // from class: com.vk.api.sdk.VKApiConfig.7
            @Override // kotlin.jvm.functions.Function0
            public final String invoke() {
                return "en";
            }
        } : function02;
        Function0 function03 = anonymousClass6;
        if ((i3 & 65536) != 0) {
            i4 = i6;
            lazy7 = lazy12;
            vKPreferencesKeyValueStorage = new VKPreferencesKeyValueStorage(context, null, 2, null);
        } else {
            lazy7 = lazy12;
            i4 = i6;
            vKPreferencesKeyValueStorage = vKKeyValueStorage;
        }
        Lazy lazy13 = (131072 & i3) != 0 ? LazyKt.lazy(new Function0<String>() { // from class: com.vk.api.sdk.VKApiConfig.8
            @Override // kotlin.jvm.functions.Function0
            public final String invoke() {
                return VKApiConfig.DEFAULT_API_ENDPOINT;
            }
        }) : lazy5;
        if ((i3 & 262144) != 0) {
            lazy8 = lazy13;
            millis = TimeUnit.HOURS.toMillis(1L);
        } else {
            lazy8 = lazy13;
            millis = j;
        }
        this(context, i5, vKApiValidationHandler2, vKApiCallListener2, lazy9, str3, defaultProvider, defaultApiLogger, lazy10, lazy11, str4, z3, lazy7, i4, function03, anonymousClass7, vKPreferencesKeyValueStorage, lazy8, millis, (524288 & i3) != 0 ? ApiMethodPriorityBackoff.INSTANCE.getDEFAULT() : apiMethodPriorityBackoff, (i3 & 1048576) != 0 ? LazyKt.lazy(new Function0() { // from class: com.vk.api.sdk.VKApiConfig.9
            @Override // kotlin.jvm.functions.Function0
            public final Void invoke() {
                return null;
            }
        }) : lazy6, (i3 & 2097152) != 0 ? true : z2, (i3 & 4194304) != 0 ? null : vKApiResponseValidator);
    }

    public final Lazy<String> getDeviceId() {
        return this.deviceId;
    }

    public final String getVersion() {
        return this.version;
    }

    public final VKOkHttpProvider getOkHttpProvider() {
        return this.okHttpProvider;
    }

    public final Logger getLogger() {
        return this.logger;
    }

    public final Lazy<String> getAccessToken$vkcore_release() {
        return this.accessToken;
    }

    public final Lazy<String> getSecret$vkcore_release() {
        return this.secret;
    }

    public final String getClientSecret() {
        return this.clientSecret;
    }

    public final boolean getLogFilterCredentials() {
        return this.logFilterCredentials;
    }

    public final Lazy<Boolean> getDebugCycleCalls() {
        return this.debugCycleCalls;
    }

    public final int getCallsPerSecondLimit() {
        return this.callsPerSecondLimit;
    }

    public final Function0<String> getHttpApiHostProvider() {
        return this.httpApiHostProvider;
    }

    public final Function0<String> getLangProvider() {
        return this.langProvider;
    }

    public final VKKeyValueStorage getKeyValueStorage() {
        return this.keyValueStorage;
    }

    public final Lazy<String> getCustomApiEndpoint() {
        return this.customApiEndpoint;
    }

    public final long getRateLimitBackoffTimeoutMs() {
        return this.rateLimitBackoffTimeoutMs;
    }

    public final ApiMethodPriorityBackoff getApiMethodPriorityBackoff() {
        return this.apiMethodPriorityBackoff;
    }

    public final Lazy<String> getExternalDeviceId() {
        return this.externalDeviceId;
    }

    public final boolean getEnableAnonymousToken() {
        return this.enableAnonymousToken;
    }

    public final VKApiResponseValidator getResponseValidator() {
        return this.responseValidator;
    }

    public final String getLang() {
        return this.langProvider.invoke();
    }

    public final Builder builder(Context context) {
        Intrinsics.checkNotNullParameter(context, "context");
        Function0 function0 = null;
        return new Builder(new VKApiConfig(context, 0, new VKDefaultValidationHandler(context), null, null, null, null, null, null, null, null, false, null, 0, function0, function0, null, null, 0L, null, null, false, null, 8388602, null));
    }

    public final Builder buildUpon() {
        return new Builder(this);
    }

    /* JADX INFO: compiled from: VKApiConfig.kt */
    @Metadata(d1 = {"\u0000X\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0004\n\u0002\u0010\b\n\u0002\b\b\n\u0002\u0018\u0002\n\u0002\b\b\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\t\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\u000f\b\u0000\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J\u0006\u0010\u0005\u001a\u00020\u0003J\u000e\u0010\u0006\u001a\u00020\u00002\u0006\u0010\u0007\u001a\u00020\bJ\u000e\u0010\t\u001a\u00020\u00002\u0006\u0010\n\u001a\u00020\u000bJ\u000e\u0010\f\u001a\u00020\u00002\u0006\u0010\r\u001a\u00020\u000bJ\u000e\u0010\u000e\u001a\u00020\u00002\u0006\u0010\u000f\u001a\u00020\u0010J\u000e\u0010\u0011\u001a\u00020\u00002\u0006\u0010\u0012\u001a\u00020\u0010J\u000e\u0010\u0013\u001a\u00020\u00002\u0006\u0010\u0014\u001a\u00020\u000bJ\u000e\u0010\u0015\u001a\u00020\u00002\u0006\u0010\u0016\u001a\u00020\u000bJ\u000e\u0010\u0017\u001a\u00020\u00002\u0006\u0010\u0018\u001a\u00020\u0019J\u000e\u0010\u001a\u001a\u00020\u00002\u0006\u0010\u001b\u001a\u00020\bJ\u000e\u0010\u001c\u001a\u00020\u00002\u0006\u0010\u001d\u001a\u00020\u000bJ\u0010\u0010\u001e\u001a\u00020\u00002\b\u0010\u001f\u001a\u0004\u0018\u00010\u000bJ\u0014\u0010 \u001a\u00020\u00002\f\u0010!\u001a\b\u0012\u0004\u0012\u00020\u000b0\"J\u0014\u0010#\u001a\u00020\u00002\f\u0010$\u001a\b\u0012\u0004\u0012\u00020\u000b0\"J\u000e\u0010%\u001a\u00020\u00002\u0006\u0010&\u001a\u00020\bJ\u000e\u0010'\u001a\u00020\u00002\u0006\u0010(\u001a\u00020)J\u000e\u0010*\u001a\u00020\u00002\u0006\u0010+\u001a\u00020,J\u000e\u0010-\u001a\u00020\u00002\u0006\u0010.\u001a\u00020/J\u0010\u00100\u001a\u00020\u00002\b\u00101\u001a\u0004\u0018\u000102R\u000e\u0010\u0002\u001a\u00020\u0003X\u0082\u000e¢\u0006\u0002\n\u0000¨\u00063"}, d2 = {"Lcom/vk/api/sdk/VKApiConfig$Builder;", "", "config", "Lcom/vk/api/sdk/VKApiConfig;", "(Lcom/vk/api/sdk/VKApiConfig;)V", "build", "enableAnonymousToken", "enable", "", "setAccessToken", SDKConstants.PARAM_ACCESS_TOKEN, "", "setApiVersion", "version", "setAppId", "id", "", "setCallsPerSecondLimit", "limit", "setClientSecret", "clientSecret", "setCustomApiEndpoint", "endpoint", "setCustomValueStorage", "storage", "Lcom/vk/api/sdk/VKKeyValueStorage;", "setDebugCycleCalls", "debugCycleCalls", "setDeviceID", "deviceId", "setExternalDeviceID", "externalDeviceId", "setHttpApiHostProvider", "hostProvider", "Lkotlin/Function0;", "setLangProvider", "langProvider", "setLogFilterCredentials", "filter", "setLogger", "logger", "Lcom/vk/api/sdk/utils/log/Logger;", "setOkHttpProvider", "okHttpProvider", "Lcom/vk/api/sdk/VKOkHttpProvider;", "setRateLimitBackoff", "rateLimitBackoffTimeoutMs", "", "setValidationHandler", "vkApiValidationHandler", "Lcom/vk/api/sdk/VKApiValidationHandler;", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public static final class Builder {
        private VKApiConfig config;

        public Builder(VKApiConfig config) {
            Intrinsics.checkNotNullParameter(config, "config");
            this.config = config;
        }

        public final Builder setLogger(Logger logger) {
            Intrinsics.checkNotNullParameter(logger, "logger");
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, null, logger, null, null, null, false, null, 0, null, null, null, null, 0L, null, null, false, null, 8388479, null);
            return this;
        }

        public final Builder setAppId(int id) {
            this.config = VKApiConfig.copy$default(this.config, null, id, null, null, null, null, null, null, null, null, null, false, null, 0, null, null, null, null, 0L, null, null, false, null, 8388605, null);
            return this;
        }

        public final Builder setValidationHandler(VKApiValidationHandler vkApiValidationHandler) {
            this.config = VKApiConfig.copy$default(this.config, null, 0, vkApiValidationHandler, null, null, null, null, null, null, null, null, false, null, 0, null, null, null, null, 0L, null, null, false, null, 8388603, null);
            return this;
        }

        public final Builder setDeviceID(final String deviceId) {
            Intrinsics.checkNotNullParameter(deviceId, "deviceId");
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, LazyKt.lazy(new Function0<String>() { // from class: com.vk.api.sdk.VKApiConfig$Builder$setDeviceID$1$1
                /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
                {
                    super(0);
                }

                @Override // kotlin.jvm.functions.Function0
                public final String invoke() {
                    return deviceId;
                }
            }), null, null, null, null, null, null, false, null, 0, null, null, null, null, 0L, null, null, false, null, 8388591, null);
            return this;
        }

        public final Builder setApiVersion(String version) {
            Intrinsics.checkNotNullParameter(version, "version");
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, version, null, null, null, null, null, false, null, 0, null, null, null, null, 0L, null, null, false, null, 8388575, null);
            return this;
        }

        public final Builder setCustomApiEndpoint(final String endpoint) {
            Intrinsics.checkNotNullParameter(endpoint, "endpoint");
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, null, null, null, null, null, false, null, 0, null, null, null, LazyKt.lazy(new Function0<String>() { // from class: com.vk.api.sdk.VKApiConfig$Builder$setCustomApiEndpoint$1$1
                /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
                {
                    super(0);
                }

                @Override // kotlin.jvm.functions.Function0
                public final String invoke() {
                    return endpoint;
                }
            }), 0L, null, null, false, null, 8257535, null);
            return this;
        }

        public final Builder setCustomValueStorage(VKKeyValueStorage storage) {
            Intrinsics.checkNotNullParameter(storage, "storage");
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, null, null, null, null, null, false, null, 0, null, null, storage, null, 0L, null, null, false, null, 8323071, null);
            return this;
        }

        public final Builder setLangProvider(Function0<String> langProvider) {
            Intrinsics.checkNotNullParameter(langProvider, "langProvider");
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, null, null, null, null, null, false, null, 0, null, langProvider, null, null, 0L, null, null, false, null, 8355839, null);
            return this;
        }

        public final Builder setHttpApiHostProvider(Function0<String> hostProvider) {
            Intrinsics.checkNotNullParameter(hostProvider, "hostProvider");
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, null, null, null, null, null, false, null, 0, hostProvider, null, null, null, 0L, null, null, false, null, 8372223, null);
            return this;
        }

        public final Builder setAccessToken(final String accessToken) {
            Intrinsics.checkNotNullParameter(accessToken, "accessToken");
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, null, null, LazyKt.lazy(new Function0<String>() { // from class: com.vk.api.sdk.VKApiConfig$Builder$setAccessToken$1$1
                /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
                {
                    super(0);
                }

                @Override // kotlin.jvm.functions.Function0
                public final String invoke() {
                    return accessToken;
                }
            }), null, null, false, null, 0, null, null, null, null, 0L, null, null, false, null, 8388351, null);
            return this;
        }

        public final Builder setClientSecret(String clientSecret) {
            Intrinsics.checkNotNullParameter(clientSecret, "clientSecret");
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, null, null, null, null, clientSecret, false, null, 0, null, null, null, null, 0L, null, null, false, null, 8387583, null);
            return this;
        }

        public final Builder setOkHttpProvider(VKOkHttpProvider okHttpProvider) {
            Intrinsics.checkNotNullParameter(okHttpProvider, "okHttpProvider");
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, okHttpProvider, null, null, null, null, false, null, 0, null, null, null, null, 0L, null, null, false, null, 8388543, null);
            return this;
        }

        public final Builder setLogFilterCredentials(boolean filter) {
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, null, null, null, null, null, filter, null, 0, null, null, null, null, 0L, null, null, false, null, 8386559, null);
            return this;
        }

        public final Builder setCallsPerSecondLimit(int limit) {
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, null, null, null, null, null, false, null, limit, null, null, null, null, 0L, null, null, false, null, 8380415, null);
            return this;
        }

        public final Builder setDebugCycleCalls(final boolean debugCycleCalls) {
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, null, null, null, null, null, false, LazyKt.lazy(new Function0<Boolean>() { // from class: com.vk.api.sdk.VKApiConfig$Builder$setDebugCycleCalls$1$1
                /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
                {
                    super(0);
                }

                /* JADX WARN: Can't rename method to resolve collision */
                @Override // kotlin.jvm.functions.Function0
                public final Boolean invoke() {
                    return Boolean.valueOf(debugCycleCalls);
                }
            }), 0, null, null, null, null, 0L, null, null, false, null, 8384511, null);
            return this;
        }

        public final Builder setRateLimitBackoff(long rateLimitBackoffTimeoutMs) {
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, null, null, null, null, null, false, null, 0, null, null, null, null, rateLimitBackoffTimeoutMs, null, null, false, null, 8126463, null);
            return this;
        }

        public final Builder setExternalDeviceID(final String externalDeviceId) {
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, null, null, null, null, null, false, null, 0, null, null, null, null, 0L, null, LazyKt.lazy(new Function0<String>() { // from class: com.vk.api.sdk.VKApiConfig$Builder$setExternalDeviceID$1$1
                /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
                {
                    super(0);
                }

                @Override // kotlin.jvm.functions.Function0
                public final String invoke() {
                    return externalDeviceId;
                }
            }), false, null, 7340031, null);
            return this;
        }

        public final Builder enableAnonymousToken(boolean enable) {
            this.config = VKApiConfig.copy$default(this.config, null, 0, null, null, null, null, null, null, null, null, null, false, null, 0, null, null, null, null, 0L, null, null, enable, null, 6291455, null);
            return this;
        }

        /* JADX INFO: renamed from: build, reason: from getter */
        public final VKApiConfig getConfig() {
            return this.config;
        }
    }
}
