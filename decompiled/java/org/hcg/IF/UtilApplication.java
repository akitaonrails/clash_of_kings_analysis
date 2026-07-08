package org.hcg.IF;

import android.app.Application;
import android.os.Looper;
import android.util.Log;
import com.clash.of.utils.BiUtils;
import com.clash.of.utils.ModuleName;
import com.elex.amsdk.AMHelper;
import io.branch.referral.Branch;
import java.util.concurrent.Executors;
import org.cocos2dx.ext.CppCallJava;
import org.cocos2dx.ext.GameSwitchManager;

/* JADX INFO: loaded from: classes7.dex */
public class UtilApplication {
    private static final String AM_SDK_API_KEY = "4f8d26df-bbf5-420f-a078-ccf2a76b88a5";
    private static final String TAG = "COK UtilApplication";
    public static String parseAppId = "mOzkRMxp0CwRal3O1rOXH9VJK4pIgJApzcY3Vmsj";
    public static String parseAppKey = "vyXy2kQHrwmCv0sLCxIRFDwpZSZk2qyTirjKgmwh";

    public static void onCreate(Application application) {
        onCreate(application, false);
        GameSwitchManager.init(application);
        if (BiUtils.isModuleLoaded(ModuleName.APPMETRICA)) {
            AMHelper.getInstance().initAMSdk(application, AM_SDK_API_KEY);
        }
    }

    public static void initPrivacySdk(Application application) {
        Branch.getAutoInstance(application);
    }

    public static void onCreate(final Application application, boolean z) {
        Log.d(TAG, "UtilApplication onCreate");
        application.registerActivityLifecycleCallbacks(new COKLifecycleCallbacks());
        if (!z) {
            initPrivacySdk(application);
        }
        CppCallJava.sendAdjustStatistic("eu6k9x", "", "");
        Executors.defaultThreadFactory().newThread(new Runnable() { // from class: org.hcg.IF.UtilApplication$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                UtilApplication.lambda$onCreate$0(application);
            }
        }).start();
    }

    static /* synthetic */ void lambda$onCreate$0(Application application) {
        Looper.prepare();
        LanguageAdaptation.onApplicationCreate(application);
        Looper.loop();
    }
}
