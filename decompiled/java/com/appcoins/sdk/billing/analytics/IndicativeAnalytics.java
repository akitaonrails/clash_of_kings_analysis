package com.appcoins.sdk.billing.analytics;

import com.appcoins.sdk.billing.helpers.DeviceInformation;
import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.appcoins.sdk.core.logger.Logger;
import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import java.io.Serializable;
import java.util.HashMap;
import java.util.Map;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: IndicativeAnalytics.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u00006\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0005\n\u0002\u0010%\n\u0002\u0010\u0000\n\u0002\b\u0006\n\u0002\u0010\u0002\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J\u0006\u0010\u0010\u001a\u00020\u0004J'\u0010\u0011\u001a\u00020\u00122\b\u0010\u0013\u001a\u0004\u0018\u00010\u00042\b\u0010\u0014\u001a\u0004\u0018\u00010\u00152\u0006\u0010\u0016\u001a\u00020\u0017¢\u0006\u0002\u0010\u0018J\u000e\u0010\u0019\u001a\u00020\u00122\u0006\u0010\u0003\u001a\u00020\u0004R\u001a\u0010\u0003\u001a\u00020\u0004X\u0086\u000e¢\u0006\u000e\n\u0000\u001a\u0004\b\u0005\u0010\u0006\"\u0004\b\u0007\u0010\bR&\u0010\t\u001a\u000e\u0012\u0004\u0012\u00020\u0004\u0012\u0004\u0012\u00020\u000b0\nX\u0086\u000e¢\u0006\u000e\n\u0000\u001a\u0004\b\f\u0010\r\"\u0004\b\u000e\u0010\u000f¨\u0006\u001a"}, d2 = {"Lcom/appcoins/sdk/billing/analytics/IndicativeAnalytics;", "Ljava/io/Serializable;", "()V", "instanceId", "", "getInstanceId", "()Ljava/lang/String;", "setInstanceId", "(Ljava/lang/String;)V", "superProperties", "", "", "getSuperProperties", "()Ljava/util/Map;", "setSuperProperties", "(Ljava/util/Map;)V", "getLoggableSuperProperties", "setIndicativeSuperProperties", "", PurchaseData.PACKAGE_NAME, "versionCode", "", "deviceInformation", "Lcom/appcoins/sdk/billing/helpers/DeviceInformation;", "(Ljava/lang/String;Ljava/lang/Integer;Lcom/appcoins/sdk/billing/helpers/DeviceInformation;)V", "updateInstanceId", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class IndicativeAnalytics implements Serializable {
    public static final IndicativeAnalytics INSTANCE = new IndicativeAnalytics();
    private static String instanceId = "";
    private static Map<String, Object> superProperties = new HashMap();

    private IndicativeAnalytics() {
    }

    public final String getInstanceId() {
        return instanceId;
    }

    public final void setInstanceId(String str) {
        Intrinsics.checkNotNullParameter(str, "<set-?>");
        instanceId = str;
    }

    public final Map<String, Object> getSuperProperties() {
        return superProperties;
    }

    public final void setSuperProperties(Map<String, Object> map) {
        Intrinsics.checkNotNullParameter(map, "<set-?>");
        superProperties = map;
    }

    public final void setIndicativeSuperProperties(String packageName, Integer versionCode, DeviceInformation deviceInformation) {
        Intrinsics.checkNotNullParameter(deviceInformation, "deviceInformation");
        Map<String, Object> map = superProperties;
        if (packageName == null) {
            packageName = "";
        }
        map.put(AnalyticsSuperLabels.GAME_PACKAGE_NAME, packageName);
        Map<String, Object> map2 = superProperties;
        Object obj = versionCode;
        if (versionCode == null) {
            obj = "";
        }
        map2.put(AnalyticsSuperLabels.SDK_VERSION_CODE, obj);
        superProperties.put(AnalyticsSuperLabels.SDK_PACKAGE, "android-billing");
        superProperties.put(AnalyticsSuperLabels.INSTANCE_ID, instanceId);
        superProperties.put(AnalyticsSuperLabels.OS_VERSION, deviceInformation.getOsVersion());
        superProperties.put(AnalyticsSuperLabels.BRAND, deviceInformation.getBrand());
        superProperties.put(AnalyticsSuperLabels.MODEL, deviceInformation.getModel());
        superProperties.put(AnalyticsSuperLabels.LANGUAGE, deviceInformation.getLanguage());
        superProperties.put(AnalyticsSuperLabels.IS_EMULATOR, Boolean.valueOf(deviceInformation.getIsProbablyEmulator()));
    }

    public final void updateInstanceId(String instanceId2) {
        Intrinsics.checkNotNullParameter(instanceId2, "instanceId");
        Logger.logInfo("Update IndicativeID for User.");
        Logger.logDebug(Intrinsics.stringPlus("New Id: ", instanceId2));
        instanceId = instanceId2;
        superProperties.put(AnalyticsSuperLabels.INSTANCE_ID, instanceId2);
    }

    public final String getLoggableSuperProperties() {
        return "{probably_emulator=" + superProperties.get(AnalyticsSuperLabels.IS_EMULATOR) + ", device_model=" + superProperties.get(AnalyticsSuperLabels.MODEL) + ", device_brand=" + superProperties.get(AnalyticsSuperLabels.BRAND) + ", os_version=" + superProperties.get(AnalyticsSuperLabels.OS_VERSION) + ", package_name=" + superProperties.get(AnalyticsSuperLabels.GAME_PACKAGE_NAME) + ", version_code=" + superProperties.get(AnalyticsSuperLabels.SDK_VERSION_CODE) + ", sdk_package=" + superProperties.get(AnalyticsSuperLabels.SDK_PACKAGE) + ", language=" + superProperties.get(AnalyticsSuperLabels.LANGUAGE) + DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE;
    }
}
