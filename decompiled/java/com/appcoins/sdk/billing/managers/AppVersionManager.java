package com.appcoins.sdk.billing.managers;

import android.content.Context;
import com.appcoins.billing.sdk.BuildConfig;
import com.appcoins.sdk.billing.mappers.Version;
import com.appcoins.sdk.billing.repositories.AppVersionRepository;
import com.appcoins.sdk.billing.service.BdsService;
import com.appcoins.sdk.core.logger.Logger;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AppVersionManager.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\"\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J\u000e\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\t\u0018\u00010\bR\u000e\u0010\u0002\u001a\u00020\u0003X\u0082\u0004¢\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0006X\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006\n"}, d2 = {"Lcom/appcoins/sdk/billing/managers/AppVersionManager;", "", "context", "Landroid/content/Context;", "(Landroid/content/Context;)V", "storeDeepLinkRepository", "Lcom/appcoins/sdk/billing/repositories/AppVersionRepository;", "getAppVersions", "", "Lcom/appcoins/sdk/billing/mappers/Version;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class AppVersionManager {
    private final Context context;
    private final AppVersionRepository storeDeepLinkRepository;

    public AppVersionManager(Context context) {
        Intrinsics.checkNotNullParameter(context, "context");
        this.context = context;
        this.storeDeepLinkRepository = new AppVersionRepository(new BdsService(BuildConfig.WS75_BASE_HOST, 3000));
    }

    public final List<Version> getAppVersions() {
        Logger.logInfo("Getting versions of the Application.");
        AppVersionRepository appVersionRepository = this.storeDeepLinkRepository;
        String packageName = this.context.getPackageName();
        Intrinsics.checkNotNullExpressionValue(packageName, "context.packageName");
        return appVersionRepository.getAppVersions(packageName);
    }
}
