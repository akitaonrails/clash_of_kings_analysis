package com.vk.api.sdk;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.facebook.share.internal.ShareConstants;
import com.vk.api.sdk.auth.VKAccessToken;
import com.vk.api.sdk.auth.VKAuthCallback;
import com.vk.api.sdk.auth.VKAuthManager;
import com.vk.api.sdk.auth.VKScope;
import com.vk.api.sdk.exceptions.VKApiException;
import com.vk.api.sdk.exceptions.VKApiExecutionException;
import com.vk.api.sdk.internal.ApiCommand;
import com.vk.api.sdk.requests.VKBooleanRequest;
import com.vk.api.sdk.utils.DefaultUserAgent;
import com.vk.api.sdk.utils.VKUrlResolver;
import com.vk.api.sdk.utils.VKUtils;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Iterator;
import kotlin.Lazy;
import kotlin.LazyKt;
import kotlin.Metadata;
import kotlin.collections.SetsKt;
import kotlin.jvm.JvmStatic;
import kotlin.jvm.functions.Function0;
import kotlin.jvm.internal.Intrinsics;
import net.sf.json.xml.JSONTypes;

/* JADX INFO: compiled from: VK.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0090\u0001\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0010\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0007\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u001e\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u000b\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J\u0010\u0010\u001e\u001a\u00020\u001f2\u0006\u0010 \u001a\u00020\u0016H\u0007J\u0010\u0010!\u001a\u00020\u001f2\u0006\u0010\"\u001a\u00020#H\u0007J.\u0010$\u001a\u00020\u001f\"\u0004\b\u0000\u0010%2\f\u0010&\u001a\b\u0012\u0004\u0012\u0002H%0'2\u0010\b\u0002\u0010(\u001a\n\u0012\u0004\u0012\u0002H%\u0018\u00010)H\u0007J!\u0010*\u001a\u0002H%\"\u0004\b\u0000\u0010%2\f\u0010+\u001a\b\u0012\u0004\u0012\u0002H%0'H\u0007¢\u0006\u0002\u0010,J\b\u0010-\u001a\u00020\u0004H\u0007J\u0010\u0010.\u001a\u00020\u00112\u0006\u0010\"\u001a\u00020#H\u0007J\u0010\u0010/\u001a\u00020\u00112\u0006\u0010\"\u001a\u00020#H\u0002J\r\u00100\u001a\u000201H\u0000¢\u0006\u0002\b2J\b\u00103\u001a\u00020\u0011H\u0007J\r\u00104\u001a\u00020\u001fH\u0000¢\u0006\u0002\b5J\u0010\u00106\u001a\u00020\u001f2\u0006\u0010\"\u001a\u00020#H\u0007J\b\u00107\u001a\u000208H\u0007J \u00109\u001a\u00020\u001f2\u0006\u0010:\u001a\u00020;2\u000e\b\u0002\u0010<\u001a\b\u0012\u0004\u0012\u00020>0=H\u0007J\b\u0010?\u001a\u00020\u001fH\u0007J4\u0010@\u001a\u0002082\u0006\u0010A\u001a\u00020\u00112\u0006\u0010B\u001a\u00020\u00112\b\u0010C\u001a\u0004\u0018\u00010D2\u0006\u0010(\u001a\u00020E2\b\b\u0002\u0010F\u001a\u000208H\u0007J\u0010\u0010G\u001a\u00020\u001f2\u0006\u0010 \u001a\u00020\u0016H\u0007J*\u0010H\u001a\u00020\u001f2\u0006\u0010\"\u001a\u00020#2\u0006\u0010I\u001a\u00020\u00112\u0006\u0010J\u001a\u00020\u00042\b\u0010K\u001a\u0004\u0018\u00010\u0004H\u0007J\u0010\u0010L\u001a\u00020\u001f2\u0006\u0010\u0012\u001a\u00020\u0013H\u0007J4\u0010M\u001a\u00020\u001f2\u0006\u0010\"\u001a\u00020#2\u0006\u0010I\u001a\u00020\u00112\u0006\u0010J\u001a\u00020\u00042\b\u0010K\u001a\u0004\u0018\u00010\u00042\b\b\u0002\u0010N\u001a\u000208H\u0007J\b\u0010O\u001a\u00020\u001fH\u0002R\u000e\u0010\u0003\u001a\u00020\u0004X\u0082T¢\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0004X\u0082T¢\u0006\u0002\n\u0000R\u000e\u0010\u0006\u001a\u00020\u0004X\u0082T¢\u0006\u0002\n\u0000R\u000e\u0010\u0007\u001a\u00020\u0004X\u0082T¢\u0006\u0002\n\u0000R\u001a\u0010\b\u001a\u00020\tX\u0080.¢\u0006\u000e\n\u0000\u001a\u0004\b\n\u0010\u000b\"\u0004\b\f\u0010\rR\u000e\u0010\u000e\u001a\u00020\u000fX\u0082.¢\u0006\u0002\n\u0000R\u000e\u0010\u0010\u001a\u00020\u0011X\u0082\u000e¢\u0006\u0002\n\u0000R\u0012\u0010\u0012\u001a\u00020\u00138\u0002@\u0002X\u0083.¢\u0006\u0002\n\u0000R\u001e\u0010\u0014\u001a\u0012\u0012\u0004\u0012\u00020\u00160\u0015j\b\u0012\u0004\u0012\u00020\u0016`\u0017X\u0082\u0004¢\u0006\u0002\n\u0000R\u001b\u0010\u0018\u001a\u00020\u00198FX\u0086\u0084\u0002¢\u0006\f\n\u0004\b\u001c\u0010\u001d\u001a\u0004\b\u001a\u0010\u001b¨\u0006P"}, d2 = {"Lcom/vk/api/sdk/VK;", "", "()V", "SDK_APP_ID", "", "SDK_UA_PREFIX", "SDK_VERSION", "SDK_VERSION_CODE", "apiManager", "Lcom/vk/api/sdk/VKApiManager;", "getApiManager$vkcore_release", "()Lcom/vk/api/sdk/VKApiManager;", "setApiManager$vkcore_release", "(Lcom/vk/api/sdk/VKApiManager;)V", "authManager", "Lcom/vk/api/sdk/auth/VKAuthManager;", "cachedResourceAppId", "", "config", "Lcom/vk/api/sdk/VKApiConfig;", "tokenExpiredHandlers", "Ljava/util/ArrayList;", "Lcom/vk/api/sdk/VKTokenExpiredHandler;", "Lkotlin/collections/ArrayList;", "urlResolver", "Lcom/vk/api/sdk/utils/VKUrlResolver;", "getUrlResolver", "()Lcom/vk/api/sdk/utils/VKUrlResolver;", "urlResolver$delegate", "Lkotlin/Lazy;", "addTokenExpiredHandler", "", "handler", "clearAccessToken", "context", "Landroid/content/Context;", "execute", "T", ShareConstants.WEB_DIALOG_RESULT_PARAM_REQUEST_ID, "Lcom/vk/api/sdk/internal/ApiCommand;", "callback", "Lcom/vk/api/sdk/VKApiCallback;", "executeSync", "cmd", "(Lcom/vk/api/sdk/internal/ApiCommand;)Ljava/lang/Object;", "getApiVersion", "getAppId", "getAppIdFromResources", "getSDKUserAgent", "Lcom/vk/api/sdk/utils/DefaultUserAgent;", "getSDKUserAgent$vkcore_release", "getUserId", "handleTokenExpired", "handleTokenExpired$vkcore_release", "initialize", "isLoggedIn", "", "login", "activity", "Landroid/app/Activity;", "scopes", "", "Lcom/vk/api/sdk/auth/VKScope;", "logout", "onActivityResult", "requestCode", "resultCode", "data", "Landroid/content/Intent;", "Lcom/vk/api/sdk/auth/VKAuthCallback;", "showErrorToast", "removeTokenExpiredHandler", "saveAccessToken", "userId", SDKConstants.PARAM_ACCESS_TOKEN, "secret", "setConfig", "setCredentials", "saveAccessTokenToStorage", "trackVisitor", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class VK {
    private static final String SDK_APP_ID = "com_vk_sdk_AppId";
    private static final String SDK_UA_PREFIX = "VKAndroidSDK";
    private static final String SDK_VERSION = "VKSdkVersion";
    private static final String SDK_VERSION_CODE = "VKSdkVersionCode";
    public static VKApiManager apiManager;
    private static VKAuthManager authManager;
    private static int cachedResourceAppId;
    private static VKApiConfig config;
    public static final VK INSTANCE = new VK();
    private static final ArrayList<VKTokenExpiredHandler> tokenExpiredHandlers = new ArrayList<>();

    /* JADX INFO: renamed from: urlResolver$delegate, reason: from kotlin metadata */
    private static final Lazy urlResolver = LazyKt.lazy(new Function0<VKUrlResolver>() { // from class: com.vk.api.sdk.VK$urlResolver$2
        /* JADX WARN: Can't rename method to resolve collision */
        @Override // kotlin.jvm.functions.Function0
        public final VKUrlResolver invoke() {
            return new VKUrlResolver();
        }
    });

    @JvmStatic
    public static final void login(Activity activity) {
        Intrinsics.checkNotNullParameter(activity, "activity");
        login$default(activity, null, 2, null);
    }

    @JvmStatic
    public static final boolean onActivityResult(int i, int i2, Intent intent, VKAuthCallback callback) {
        Intrinsics.checkNotNullParameter(callback, "callback");
        return onActivityResult$default(i, i2, intent, callback, false, 16, null);
    }

    private VK() {
    }

    public final VKApiManager getApiManager$vkcore_release() {
        VKApiManager vKApiManager = apiManager;
        if (vKApiManager != null) {
            return vKApiManager;
        }
        Intrinsics.throwUninitializedPropertyAccessException("apiManager");
        return null;
    }

    public final void setApiManager$vkcore_release(VKApiManager vKApiManager) {
        Intrinsics.checkNotNullParameter(vKApiManager, "<set-?>");
        apiManager = vKApiManager;
    }

    public final VKUrlResolver getUrlResolver() {
        return (VKUrlResolver) urlResolver.getValue();
    }

    @JvmStatic
    public static final void setConfig(VKApiConfig config2) {
        Intrinsics.checkNotNullParameter(config2, "config");
        VK vk = INSTANCE;
        config = config2;
        vk.setApiManager$vkcore_release(new VKApiManager(config2));
        authManager = new VKAuthManager(config2.getKeyValueStorage());
        vk.getApiManager$vkcore_release().setCredentials(VKApiCredentials.INSTANCE.lazyFrom(new Function0<VKAccessToken>() { // from class: com.vk.api.sdk.VK.setConfig.1
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // kotlin.jvm.functions.Function0
            public final VKAccessToken invoke() {
                VKAuthManager vKAuthManager = VK.authManager;
                if (vKAuthManager == null) {
                    Intrinsics.throwUninitializedPropertyAccessException("authManager");
                    vKAuthManager = null;
                }
                return vKAuthManager.getCurrentToken();
            }
        }));
    }

    public static /* synthetic */ void login$default(Activity activity, Collection collection, int i, Object obj) {
        if ((i & 2) != 0) {
            collection = SetsKt.emptySet();
        }
        login(activity, collection);
    }

    @JvmStatic
    public static final void login(Activity activity, Collection<? extends VKScope> scopes) {
        Intrinsics.checkNotNullParameter(activity, "activity");
        Intrinsics.checkNotNullParameter(scopes, "scopes");
        VKAuthManager vKAuthManager = authManager;
        if (vKAuthManager == null) {
            Intrinsics.throwUninitializedPropertyAccessException("authManager");
            vKAuthManager = null;
        }
        vKAuthManager.login(activity, scopes);
    }

    public static /* synthetic */ void setCredentials$default(Context context, int i, String str, String str2, boolean z, int i2, Object obj) {
        if ((i2 & 16) != 0) {
            z = true;
        }
        setCredentials(context, i, str, str2, z);
    }

    @JvmStatic
    public static final void setCredentials(Context context, int userId, String accessToken, String secret, boolean saveAccessTokenToStorage) {
        Intrinsics.checkNotNullParameter(context, "context");
        Intrinsics.checkNotNullParameter(accessToken, "accessToken");
        if (saveAccessTokenToStorage) {
            VKAccessToken vKAccessToken = new VKAccessToken(userId, accessToken, secret);
            VKApiConfig vKApiConfig = config;
            if (vKApiConfig == null) {
                Intrinsics.throwUninitializedPropertyAccessException("config");
                vKApiConfig = null;
            }
            vKAccessToken.save(vKApiConfig.getKeyValueStorage());
        }
        INSTANCE.getApiManager$vkcore_release().setCredentials(accessToken, secret);
    }

    @JvmStatic
    public static final void saveAccessToken(Context context, int userId, String accessToken, String secret) {
        Intrinsics.checkNotNullParameter(context, "context");
        Intrinsics.checkNotNullParameter(accessToken, "accessToken");
        setCredentials(context, userId, accessToken, secret, true);
    }

    @JvmStatic
    public static final void logout() {
        VKAuthManager vKAuthManager = authManager;
        VKApiConfig vKApiConfig = null;
        if (vKAuthManager == null) {
            Intrinsics.throwUninitializedPropertyAccessException("authManager");
            vKAuthManager = null;
        }
        vKAuthManager.clearAccessToken();
        VKUtils vKUtils = VKUtils.INSTANCE;
        VKApiConfig vKApiConfig2 = config;
        if (vKApiConfig2 == null) {
            Intrinsics.throwUninitializedPropertyAccessException("config");
        } else {
            vKApiConfig = vKApiConfig2;
        }
        vKUtils.clearAllCookies(vKApiConfig.getContext());
    }

    @JvmStatic
    public static final boolean isLoggedIn() {
        VKAuthManager vKAuthManager = authManager;
        if (vKAuthManager == null) {
            Intrinsics.throwUninitializedPropertyAccessException("authManager");
            vKAuthManager = null;
        }
        return vKAuthManager.isLoggedIn();
    }

    @JvmStatic
    public static final int getUserId() {
        VKAuthManager vKAuthManager = authManager;
        if (vKAuthManager == null) {
            Intrinsics.throwUninitializedPropertyAccessException("authManager");
            vKAuthManager = null;
        }
        VKAccessToken currentToken = vKAuthManager.getCurrentToken();
        if (currentToken != null) {
            return currentToken.getUserId();
        }
        return 0;
    }

    @JvmStatic
    public static final String getApiVersion() {
        VKApiConfig vKApiConfig = config;
        if (vKApiConfig == null) {
            Intrinsics.throwUninitializedPropertyAccessException("config");
            vKApiConfig = null;
        }
        return vKApiConfig.getVersion();
    }

    public static /* synthetic */ boolean onActivityResult$default(int i, int i2, Intent intent, VKAuthCallback vKAuthCallback, boolean z, int i3, Object obj) {
        if ((i3 & 16) != 0) {
            z = true;
        }
        return onActivityResult(i, i2, intent, vKAuthCallback, z);
    }

    @JvmStatic
    public static final boolean onActivityResult(int requestCode, int resultCode, Intent data, VKAuthCallback callback, boolean showErrorToast) {
        VKAuthManager vKAuthManager;
        Intrinsics.checkNotNullParameter(callback, "callback");
        VKAuthManager vKAuthManager2 = authManager;
        VKApiConfig vKApiConfig = null;
        if (vKAuthManager2 == null) {
            Intrinsics.throwUninitializedPropertyAccessException("authManager");
            vKAuthManager = null;
        } else {
            vKAuthManager = vKAuthManager2;
        }
        VKApiConfig vKApiConfig2 = config;
        if (vKApiConfig2 == null) {
            Intrinsics.throwUninitializedPropertyAccessException("config");
        } else {
            vKApiConfig = vKApiConfig2;
        }
        boolean zOnActivityResult = vKAuthManager.onActivityResult(vKApiConfig.getContext(), requestCode, resultCode, data, callback, showErrorToast);
        if (zOnActivityResult) {
            VK vk = INSTANCE;
            if (isLoggedIn()) {
                vk.trackVisitor();
            }
        }
        return zOnActivityResult;
    }

    @JvmStatic
    public static final void addTokenExpiredHandler(VKTokenExpiredHandler handler) {
        Intrinsics.checkNotNullParameter(handler, "handler");
        tokenExpiredHandlers.add(handler);
    }

    @JvmStatic
    public static final void removeTokenExpiredHandler(VKTokenExpiredHandler handler) {
        Intrinsics.checkNotNullParameter(handler, "handler");
        tokenExpiredHandlers.remove(handler);
    }

    public final void handleTokenExpired$vkcore_release() {
        VKAuthManager vKAuthManager = authManager;
        if (vKAuthManager == null) {
            Intrinsics.throwUninitializedPropertyAccessException("authManager");
            vKAuthManager = null;
        }
        vKAuthManager.clearAccessToken();
        Iterator<T> it = tokenExpiredHandlers.iterator();
        while (it.hasNext()) {
            ((VKTokenExpiredHandler) it.next()).onTokenExpired();
        }
    }

    @JvmStatic
    public static final <T> T executeSync(ApiCommand<T> cmd) throws InterruptedException, VKApiException, IOException {
        Intrinsics.checkNotNullParameter(cmd, "cmd");
        return cmd.execute(INSTANCE.getApiManager$vkcore_release());
    }

    public static /* synthetic */ void execute$default(ApiCommand apiCommand, VKApiCallback vKApiCallback, int i, Object obj) {
        if ((i & 2) != 0) {
            vKApiCallback = null;
        }
        execute(apiCommand, vKApiCallback);
    }

    @JvmStatic
    public static final <T> void execute(final ApiCommand<T> request, final VKApiCallback<? super T> callback) {
        Intrinsics.checkNotNullParameter(request, "request");
        VKScheduler.INSTANCE.getNetworkExecutor().submit(new Runnable() { // from class: com.vk.api.sdk.VK$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                VK.execute$lambda$3(request, callback);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final void execute$lambda$3(ApiCommand request, final VKApiCallback vKApiCallback) {
        Intrinsics.checkNotNullParameter(request, "$request");
        try {
            final Object objExecuteSync = executeSync(request);
            VKScheduler.runOnMainThread$default(new Runnable() { // from class: com.vk.api.sdk.VK$$ExternalSyntheticLambda1
                @Override // java.lang.Runnable
                public final void run() {
                    VK.execute$lambda$3$lambda$1(vKApiCallback, objExecuteSync);
                }
            }, 0L, 2, null);
        } catch (Exception e) {
            VKScheduler.runOnMainThread$default(new Runnable() { // from class: com.vk.api.sdk.VK$$ExternalSyntheticLambda2
                @Override // java.lang.Runnable
                public final void run() {
                    VK.execute$lambda$3$lambda$2(e, vKApiCallback);
                }
            }, 0L, 2, null);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final void execute$lambda$3$lambda$1(VKApiCallback vKApiCallback, Object obj) {
        if (vKApiCallback != null) {
            vKApiCallback.success(obj);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final void execute$lambda$3$lambda$2(Exception e, VKApiCallback vKApiCallback) {
        Intrinsics.checkNotNullParameter(e, "$e");
        if ((e instanceof VKApiExecutionException) && ((VKApiExecutionException) e).isInvalidCredentialsError()) {
            INSTANCE.handleTokenExpired$vkcore_release();
        }
        if (vKApiCallback != null) {
            vKApiCallback.fail(e);
        }
    }

    @JvmStatic
    public static final void initialize(Context context) {
        Intrinsics.checkNotNullParameter(context, "context");
        VK vk = INSTANCE;
        Function0 function0 = null;
        setConfig(new VKApiConfig(context, vk.getAppIdFromResources(context), new VKDefaultValidationHandler(context), null, null, null, null, null, null, null, null, false, null, 0, function0, function0, null, null, 0L, null, null, false, null, 8388600, null));
        if (isLoggedIn()) {
            vk.trackVisitor();
        }
    }

    @JvmStatic
    public static final int getAppId(Context context) {
        Intrinsics.checkNotNullParameter(context, "context");
        try {
            return INSTANCE.getApiManager$vkcore_release().getConfig().getAppId();
        } catch (Exception unused) {
            return INSTANCE.getAppIdFromResources(context);
        }
    }

    @JvmStatic
    public static final void clearAccessToken(Context context) {
        Intrinsics.checkNotNullParameter(context, "context");
        VKAuthManager vKAuthManager = authManager;
        if (vKAuthManager != null) {
            if (vKAuthManager == null) {
                Intrinsics.throwUninitializedPropertyAccessException("authManager");
                vKAuthManager = null;
            }
            vKAuthManager.clearAccessToken();
        }
    }

    public final DefaultUserAgent getSDKUserAgent$vkcore_release() throws PackageManager.NameNotFoundException {
        VKApiConfig vKApiConfig = config;
        if (vKApiConfig == null) {
            throw new RuntimeException("please call VK.initialize first!");
        }
        VKApiConfig vKApiConfig2 = null;
        if (vKApiConfig == null) {
            Intrinsics.throwUninitializedPropertyAccessException("config");
            vKApiConfig = null;
        }
        PackageManager packageManager = vKApiConfig.getContext().getPackageManager();
        VKApiConfig vKApiConfig3 = config;
        if (vKApiConfig3 == null) {
            Intrinsics.throwUninitializedPropertyAccessException("config");
            vKApiConfig3 = null;
        }
        ApplicationInfo applicationInfo = packageManager.getApplicationInfo(vKApiConfig3.getContext().getPackageName(), 128);
        Intrinsics.checkNotNullExpressionValue(applicationInfo, "config.context.packageMa…ageManager.GET_META_DATA)");
        String strValueOf = String.valueOf(applicationInfo.metaData.get(SDK_VERSION));
        String strValueOf2 = String.valueOf(applicationInfo.metaData.get(SDK_VERSION_CODE));
        VKUtils vKUtils = VKUtils.INSTANCE;
        VKApiConfig vKApiConfig4 = config;
        if (vKApiConfig4 == null) {
            Intrinsics.throwUninitializedPropertyAccessException("config");
        } else {
            vKApiConfig2 = vKApiConfig4;
        }
        return new DefaultUserAgent(SDK_UA_PREFIX, strValueOf, strValueOf2, vKUtils.getPhysicalDisplaySize(vKApiConfig2.getContext()));
    }

    private final void trackVisitor() {
        execute$default(new VKBooleanRequest("stats.trackVisitor"), null, 2, null);
    }

    private final int getAppIdFromResources(Context context) {
        int integer;
        int i = cachedResourceAppId;
        if (i != 0) {
            return i;
        }
        try {
            integer = context.getResources().getInteger(context.getResources().getIdentifier(SDK_APP_ID, JSONTypes.INTEGER, context.getPackageName()));
        } catch (Exception unused) {
            integer = 0;
        }
        if (integer == 0) {
            throw new RuntimeException("<integer name=\"com_vk_sdk_AppId\">your_app_id</integer> is not found in your resources.xml");
        }
        cachedResourceAppId = integer;
        return integer;
    }
}
