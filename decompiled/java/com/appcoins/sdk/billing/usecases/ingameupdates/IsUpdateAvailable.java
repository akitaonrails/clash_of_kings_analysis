package com.appcoins.sdk.billing.usecases.ingameupdates;

import android.content.Context;
import android.os.Build;
import com.appcoins.sdk.billing.managers.AppVersionManager;
import com.appcoins.sdk.billing.mappers.Version;
import com.appcoins.sdk.billing.usecases.GetAppInstalledVersion;
import com.appcoins.sdk.billing.usecases.UseCase;
import com.appcoins.sdk.core.logger.Logger;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: IsUpdateAvailable.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0000\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J\u001f\u0010\u0003\u001a\u0004\u0018\u00010\u00042\u000e\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0007\u0018\u00010\u0006H\u0002¢\u0006\u0002\u0010\bJ\u0011\u0010\t\u001a\u00020\n2\u0006\u0010\u000b\u001a\u00020\fH\u0086\u0002¨\u0006\r"}, d2 = {"Lcom/appcoins/sdk/billing/usecases/ingameupdates/IsUpdateAvailable;", "Lcom/appcoins/sdk/billing/usecases/UseCase;", "()V", "getLatestAppVersionForCurrentSDK", "", "versions", "", "Lcom/appcoins/sdk/billing/mappers/Version;", "(Ljava/util/List;)Ljava/lang/Integer;", "invoke", "", "context", "Landroid/content/Context;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class IsUpdateAvailable extends UseCase {
    public static final IsUpdateAvailable INSTANCE = new IsUpdateAvailable();

    private IsUpdateAvailable() {
    }

    public final boolean invoke(Context context) {
        Intrinsics.checkNotNullParameter(context, "context");
        super.invokeUseCase();
        int iInvoke = GetAppInstalledVersion.INSTANCE.invoke(context.getPackageName(), context);
        Integer latestAppVersionForCurrentSDK = getLatestAppVersionForCurrentSDK(new AppVersionManager(context).getAppVersions());
        if (latestAppVersionForCurrentSDK == null) {
            return false;
        }
        try {
            latestAppVersionForCurrentSDK.intValue();
            return iInvoke < latestAppVersionForCurrentSDK.intValue();
        } catch (Exception e) {
            Logger.logError(Intrinsics.stringPlus("Failed to verify if update available: ", e));
            return false;
        }
    }

    private final Integer getLatestAppVersionForCurrentSDK(List<Version> versions) {
        Object next;
        if (versions == null) {
            return null;
        }
        ArrayList arrayList = new ArrayList();
        for (Object obj : versions) {
            if (((Version) obj).getMinSdk() <= Build.VERSION.SDK_INT) {
                arrayList.add(obj);
            }
        }
        Iterator it = arrayList.iterator();
        if (it.hasNext()) {
            next = it.next();
            if (it.hasNext()) {
                int versionCode = ((Version) next).getVersionCode();
                do {
                    Object next2 = it.next();
                    int versionCode2 = ((Version) next2).getVersionCode();
                    if (versionCode < versionCode2) {
                        next = next2;
                        versionCode = versionCode2;
                    }
                } while (it.hasNext());
            }
        } else {
            next = null;
        }
        Version version = (Version) next;
        if (version == null) {
            return null;
        }
        return Integer.valueOf(version.getVersionCode());
    }
}
