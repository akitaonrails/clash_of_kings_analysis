package io.branch.referral;

import android.content.Context;
import java.lang.reflect.InvocationHandler;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.util.Timer;
import java.util.TimerTask;

/* JADX INFO: loaded from: classes6.dex */
public class StoreReferrerXiaomiGetApps extends AppStoreReferrer {
    private static IXiaomiInstallReferrerEvents callback_ = null;
    static boolean erroredOut = false;
    static boolean hasBeenUsed = false;
    static Long clickTimestamp = Long.MIN_VALUE;
    static Long installBeginTimestamp = Long.MIN_VALUE;
    static String rawReferrer = null;

    interface IXiaomiInstallReferrerEvents {
        void onXiaomiInstallReferrerEventsFinished();
    }

    public static void fetch(final Context context, IXiaomiInstallReferrerEvents iXiaomiInstallReferrerEvents) {
        hasBeenUsed = true;
        callback_ = iXiaomiInstallReferrerEvents;
        try {
            final Class<?> cls = Class.forName("com.miui.referrer.api.GetAppsReferrerClient");
            Class<?> cls2 = Class.forName("com.miui.referrer.api.GetAppsReferrerClient$Builder");
            final Object objInvoke = cls2.getMethod("build", null).invoke(cls2.getConstructor(Context.class).newInstance(context), null);
            Class<?> cls3 = Class.forName("com.miui.referrer.api.GetAppsReferrerStateListener");
            cls.getMethod("startConnection", cls3).invoke(objInvoke, (Proxy) Proxy.newProxyInstance(cls3.getClassLoader(), new Class[]{cls3}, new InvocationHandler() { // from class: io.branch.referral.StoreReferrerXiaomiGetApps.1
                @Override // java.lang.reflect.InvocationHandler
                public Object invoke(Object obj, Method method, Object[] objArr) throws Exception {
                    if (method.getName().equals("onGetAppsReferrerSetupFinished")) {
                        Integer num = (Integer) objArr[0];
                        PrefHelper.Debug("Xiaomi GetApps onGetAppsReferrerSetupFinished, responseCode = " + num);
                        if (num.intValue() != Class.forName("com.miui.referrer.annotation.GetAppsReferrerResponse$Companion").getField("OK").getInt(null)) {
                            StoreReferrerXiaomiGetApps.onReferrerClientError();
                        } else {
                            Method method2 = cls.getMethod("getInstallReferrer", null);
                            Class<?> cls4 = Class.forName("com.miui.referrer.api.GetAppsReferrerDetails");
                            Method method3 = cls4.getMethod("getInstallReferrer", null);
                            Method method4 = cls4.getMethod("getReferrerClickTimestampSeconds", null);
                            Method method5 = cls4.getMethod("getInstallBeginTimestampSeconds", null);
                            Object objInvoke2 = method2.invoke(objInvoke, null);
                            StoreReferrerXiaomiGetApps.rawReferrer = (String) method3.invoke(objInvoke2, null);
                            StoreReferrerXiaomiGetApps.clickTimestamp = (Long) method4.invoke(objInvoke2, null);
                            StoreReferrerXiaomiGetApps.installBeginTimestamp = (Long) method5.invoke(objInvoke2, null);
                            if (StoreReferrerXiaomiGetApps.clickTimestamp == null) {
                                StoreReferrerXiaomiGetApps.clickTimestamp = Long.MIN_VALUE;
                            }
                            if (StoreReferrerXiaomiGetApps.installBeginTimestamp == null) {
                                StoreReferrerXiaomiGetApps.installBeginTimestamp = Long.MIN_VALUE;
                            }
                            cls.getMethod("endConnection", null).invoke(objInvoke, null);
                            StoreReferrerXiaomiGetApps.onReferrerClientFinished(context, StoreReferrerXiaomiGetApps.rawReferrer, StoreReferrerXiaomiGetApps.clickTimestamp.longValue(), StoreReferrerXiaomiGetApps.installBeginTimestamp.longValue(), cls.getName());
                        }
                    } else if (method.getName().equals("onGetAppsServiceDisconnected")) {
                        PrefHelper.Debug("Xiaomi GetApps onGetAppsServiceDisconnected");
                    }
                    return null;
                }
            }));
        } catch (Exception e) {
            PrefHelper.Debug(e.getMessage());
            e.printStackTrace();
            onReferrerClientError();
        }
        new Timer().schedule(new TimerTask() { // from class: io.branch.referral.StoreReferrerXiaomiGetApps.2
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                PrefHelper.Debug("Xiaomi Store Referrer fetch lock released by timer");
                StoreReferrerXiaomiGetApps.reportInstallReferrer();
            }
        }, 1500L);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void onReferrerClientError() {
        erroredOut = true;
        reportInstallReferrer();
    }

    public static void reportInstallReferrer() {
        IXiaomiInstallReferrerEvents iXiaomiInstallReferrerEvents = callback_;
        if (iXiaomiInstallReferrerEvents != null) {
            iXiaomiInstallReferrerEvents.onXiaomiInstallReferrerEventsFinished();
            callback_ = null;
        }
    }

    protected static void onReferrerClientFinished(Context context, String str, long j, long j2, String str2) {
        PrefHelper.Debug(str2 + " onReferrerClientFinished() Referrer: " + str + " Click Timestamp: " + j + " Install Timestamp: " + j2);
        reportInstallReferrer();
    }
}
