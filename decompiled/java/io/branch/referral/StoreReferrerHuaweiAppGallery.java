package io.branch.referral;

import android.content.Context;
import com.huawei.hms.ads.installreferrer.api.InstallReferrerClient;
import com.huawei.hms.ads.installreferrer.api.InstallReferrerStateListener;
import com.huawei.hms.ads.installreferrer.api.ReferrerDetails;
import java.util.Timer;
import java.util.TimerTask;

/* JADX INFO: loaded from: classes6.dex */
public class StoreReferrerHuaweiAppGallery extends AppStoreReferrer {
    private static IHuaweiInstallReferrerEvents callback_ = null;
    static long clickTimestamp = Long.MIN_VALUE;
    static boolean erroredOut = false;
    static boolean hasBeenUsed = false;
    static long installBeginTimestamp = Long.MIN_VALUE;
    static String rawReferrer;

    interface IHuaweiInstallReferrerEvents {
        void onHuaweiInstallReferrerEventsFinished();
    }

    public static void fetch(final Context context, IHuaweiInstallReferrerEvents iHuaweiInstallReferrerEvents) {
        callback_ = iHuaweiInstallReferrerEvents;
        hasBeenUsed = true;
        try {
            final InstallReferrerClient installReferrerClientBuild = InstallReferrerClient.newBuilder(context).build();
            installReferrerClientBuild.startConnection(new InstallReferrerStateListener() { // from class: io.branch.referral.StoreReferrerHuaweiAppGallery.1
                public void onInstallReferrerSetupFinished(int i) {
                    PrefHelper.Debug("Huawei AppGallery onInstallReferrerSetupFinished, responseCode = " + i);
                    if (i != -1) {
                        if (i == 0) {
                            try {
                                ReferrerDetails installReferrer = installReferrerClientBuild.getInstallReferrer();
                                StoreReferrerHuaweiAppGallery.rawReferrer = installReferrer.getInstallReferrer();
                                StoreReferrerHuaweiAppGallery.clickTimestamp = installReferrer.getReferrerClickTimestampSeconds();
                                StoreReferrerHuaweiAppGallery.installBeginTimestamp = installReferrer.getInstallBeginTimestampSeconds();
                                installReferrerClientBuild.endConnection();
                                StoreReferrerHuaweiAppGallery.onReferrerClientFinished(context, StoreReferrerHuaweiAppGallery.rawReferrer, StoreReferrerHuaweiAppGallery.clickTimestamp, StoreReferrerHuaweiAppGallery.installBeginTimestamp, installReferrerClientBuild.getClass().getName());
                                return;
                            } catch (Exception e) {
                                PrefHelper.Debug(e.getMessage());
                                StoreReferrerHuaweiAppGallery.onReferrerClientError();
                                return;
                            }
                        }
                        if (i != 1 && i != 2 && i != 3) {
                            return;
                        }
                    }
                    StoreReferrerHuaweiAppGallery.onReferrerClientError();
                }

                public void onInstallReferrerServiceDisconnected() {
                    PrefHelper.Debug("Huawei AppGallery onInstallReferrerServiceDisconnected");
                }
            });
            new Timer().schedule(new TimerTask() { // from class: io.branch.referral.StoreReferrerHuaweiAppGallery.2
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    PrefHelper.Debug("Huawei Store Referrer fetch lock released by timer");
                    StoreReferrerHuaweiAppGallery.reportInstallReferrer();
                }
            }, 1500L);
        } catch (Exception e) {
            PrefHelper.Debug(e.getMessage());
            e.printStackTrace();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void onReferrerClientError() {
        erroredOut = true;
        reportInstallReferrer();
    }

    public static void reportInstallReferrer() {
        IHuaweiInstallReferrerEvents iHuaweiInstallReferrerEvents = callback_;
        if (iHuaweiInstallReferrerEvents != null) {
            iHuaweiInstallReferrerEvents.onHuaweiInstallReferrerEventsFinished();
            callback_ = null;
        }
    }

    protected static void onReferrerClientFinished(Context context, String str, long j, long j2, String str2) {
        PrefHelper.Debug(str2 + " onReferrerClientFinished() Referrer: " + str + " Click Timestamp: " + j + " Install Timestamp: " + j2);
        reportInstallReferrer();
    }
}
