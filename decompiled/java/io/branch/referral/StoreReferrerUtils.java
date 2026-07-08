package io.branch.referral;

import android.content.Context;
import android.text.TextUtils;
import io.branch.referral.Defines;

/* JADX INFO: loaded from: classes6.dex */
public class StoreReferrerUtils {
    public static String getLatestValidReferrerStore() {
        String key;
        Long lValueOf = 0L;
        long jLongValue = StoreReferrerGooglePlayStore.installBeginTimestamp.longValue();
        lValueOf.getClass();
        if (jLongValue <= 0) {
            key = "";
        } else {
            lValueOf = StoreReferrerGooglePlayStore.installBeginTimestamp;
            key = Defines.Jsonkey.Google_Play_Store.getKey();
        }
        if (StoreReferrerHuaweiAppGallery.installBeginTimestamp > lValueOf.longValue()) {
            lValueOf = Long.valueOf(StoreReferrerHuaweiAppGallery.installBeginTimestamp);
            key = Defines.Jsonkey.Huawei_App_Gallery.getKey();
        }
        if (StoreReferrerSamsungGalaxyStore.installBeginTimestamp.longValue() > lValueOf.longValue()) {
            lValueOf = StoreReferrerSamsungGalaxyStore.installBeginTimestamp;
            key = Defines.Jsonkey.Samsung_Galaxy_Store.getKey();
        }
        if (StoreReferrerXiaomiGetApps.installBeginTimestamp.longValue() > lValueOf.longValue()) {
            key = Defines.Jsonkey.Xiaomi_Get_Apps.getKey();
        }
        if (!key.isEmpty()) {
            return key;
        }
        if (!TextUtils.isEmpty(StoreReferrerGooglePlayStore.rawReferrer)) {
            key = Defines.Jsonkey.Google_Play_Store.getKey();
        }
        if (!TextUtils.isEmpty(StoreReferrerHuaweiAppGallery.rawReferrer)) {
            key = Defines.Jsonkey.Huawei_App_Gallery.getKey();
        }
        if (!TextUtils.isEmpty(StoreReferrerSamsungGalaxyStore.rawReferrer)) {
            key = Defines.Jsonkey.Samsung_Galaxy_Store.getKey();
        }
        return !TextUtils.isEmpty(StoreReferrerXiaomiGetApps.rawReferrer) ? Defines.Jsonkey.Xiaomi_Get_Apps.getKey() : key;
    }

    public static void writeLatestInstallReferrer(Context context, String str) {
        if (str.equals(Defines.Jsonkey.Google_Play_Store.getKey())) {
            AppStoreReferrer.processReferrerInfo(context, StoreReferrerGooglePlayStore.rawReferrer, StoreReferrerGooglePlayStore.clickTimestamp.longValue(), StoreReferrerGooglePlayStore.installBeginTimestamp.longValue(), str);
        }
        if (str.equals(Defines.Jsonkey.Huawei_App_Gallery.getKey())) {
            AppStoreReferrer.processReferrerInfo(context, StoreReferrerHuaweiAppGallery.rawReferrer, StoreReferrerHuaweiAppGallery.clickTimestamp, StoreReferrerHuaweiAppGallery.installBeginTimestamp, str);
        }
        if (str.equals(Defines.Jsonkey.Samsung_Galaxy_Store.getKey())) {
            AppStoreReferrer.processReferrerInfo(context, StoreReferrerSamsungGalaxyStore.rawReferrer, StoreReferrerSamsungGalaxyStore.clickTimestamp.longValue(), StoreReferrerSamsungGalaxyStore.installBeginTimestamp.longValue(), str);
        }
        if (str.equals(Defines.Jsonkey.Xiaomi_Get_Apps.getKey())) {
            AppStoreReferrer.processReferrerInfo(context, StoreReferrerXiaomiGetApps.rawReferrer, StoreReferrerXiaomiGetApps.clickTimestamp.longValue(), StoreReferrerXiaomiGetApps.installBeginTimestamp.longValue(), str);
        }
    }
}
