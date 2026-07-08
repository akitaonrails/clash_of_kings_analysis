package org.hcg.IF;

import android.app.AlertDialog;
import android.content.BroadcastReceiver;
import android.content.ClipboardManager;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.drawable.ColorDrawable;
import android.net.ConnectivityManager;
import android.net.NetworkInfo;
import android.net.Uri;
import android.os.Binder;
import android.os.Build;
import android.os.Bundle;
import android.os.Environment;
import android.os.Handler;
import android.os.Message;
import android.os.Process;
import android.provider.MediaStore;
import android.provider.Settings;
import android.text.TextUtils;
import android.util.Log;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.webkit.WebView;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;
import androidx.activity.result.ActivityResult;
import androidx.activity.result.ActivityResultCallback;
import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.core.app.ActivityCompat;
import androidx.core.app.NotificationManagerCompat;
import androidx.core.content.FileProvider;
import androidx.lifecycle.Observer;
import com.amazon.identity.auth.device.api.workflow.RequestContext;
import com.bi.demo.BiManager;
import com.clash.of.screenshot.ScreenShotListenManager;
import com.clash.of.share.ShareManager;
import com.clash.of.webview.WebViewHelper;
import com.clash.of.weixin.WeixinUtil;
import com.elex.chatservice.admob.AdMobManager;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.chatui.video.VideoManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LiveDataBus;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.util.BitmapUtil;
import com.elex.chatservice.util.FileVideoUtils;
import com.elex.chatservice.util.IAnalyticTracker;
import com.elex.chatservice.util.IJniCallHelper;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.PermissionManager;
import com.elex.chatservice.util.SharePreferenceUtil;
import com.elex.chatservice.util.VideoPlayer;
import com.facebook.CallbackManager;
import com.facebook.appevents.AppEventsLogger;
import com.facebook.applinks.AppLinkData;
import com.facebook.bolts.AppLinks;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.hcg.cok.StorageAdapter;
import com.sina.weibo.sdk.common.UiError;
import com.sina.weibo.sdk.share.WbShareCallback;
import com.soundcloud.android.crop.Crop;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import io.branch.referral.Branch;
import io.branch.referral.BranchError;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.lang.Thread;
import java.util.Arrays;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Objects;
import java.util.Timer;
import java.util.TimerTask;
import kotlin.text.Typography;
import net.aihelp.chatservice.ElvaChatServiceHelper;
import org.apache.commons.lang3.StringUtils;
import org.cocos2dx.ext.CppCallJava;
import org.cocos2dx.ext.Device;
import org.cocos2dx.ext.GameSwitchConstants;
import org.cocos2dx.ext.GameSwitchManager;
import org.cocos2dx.ext.Native;
import org.cocos2dx.ext.Tracker;
import org.cocos2dx.ext.Udid;
import org.cocos2dx.lib.Cocos2dxActivity;
import org.cocos2dx.lib.Cocos2dxHandler;
import org.cocos2dx.lib.Cocos2dxHelper;
import org.hcg.IF.chatservicereflect.ChatServiceJniHandle;
import org.hcg.IF.crash.CrashReportManager;
import org.hcg.IF.permission.PermissionRequestListener;
import org.hcg.IF.permission.PermissionSupervisor;
import org.hcg.notifies.AmazonNotificationManager;
import org.hcg.notifies.LocalNotificationManager;
import org.hcg.notifies.NetworkChangeReceiver;
import org.hcg.stac.empire.core.util.DebugLog;
import org.hcg.stac.empire.publish.IPublishChannel;
import org.hcg.stac.empire.sns.FBUtil;
import org.hcg.util.AOEUtil;
import org.hcg.util.DeviceUtil;
import org.hcg.util.GameContext;
import org.hcg.util.ScreenUtil;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes7.dex */
public class IF extends Cocos2dxActivity implements IAnalyticTracker, IJniCallHelper, WbShareCallback {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    public static String ANDROID_ID = null;
    public static final String IMAGE_UNSPECIFIED = "image/*";
    private static final int PLAY_SERVICES_RESOLUTION_REQUEST = 9000;
    private static final String POST_NOTIFICATION = "android.permission.POST_NOTIFICATIONS";
    public static int REQUEST_CANCEL = 3;
    public static int REQUEST_ERROR = 2;
    public static int REQUEST_SUCESS = 1;
    private static final int STORAGE_PERMISSIONS_REQUEST_CODE = 4;
    protected static final String TAG = "COK_IF";
    private static final int TENCENT_SURVEY_REQUEST_CODE = 9201;
    public static int TYPE_FB = 1;
    public static int TYPE_WEIBO = 3;
    public static int TYPE_WEIXIN = 2;
    public static int TYPE_WEIXIN_CIRCLE = 4;
    private static int gameUid;
    private static int index;
    private static IF instance;
    public static boolean isPrivacyAgreed;
    public static boolean isSharing;
    private static final List<String> needDelayInitChannels;
    private RequestContext amazonRc;
    protected AppEventsLogger appEventsLogger;
    protected CallbackManager callbackManager;
    private final ActivityResultLauncher<Intent> choosePhotoLauncher;
    public boolean facebookEnabled;
    public boolean googleplayEnabled;
    private boolean isResume;
    private LinearLayout.LayoutParams linearParams;
    private final Branch.BranchReferralInitListener listener;
    private WebViewHelper mHelper;
    protected LinearLayout mWebLayout;
    public Payment m_payment;
    ScreenShotListenManager manager;
    private ActivityResultLauncher<String> permissionLauncher;
    ActivityResultCallback<ActivityResult> photoZoomCallback;
    ActivityResultLauncher<Intent> photoZoomLauncher;
    ActivityResultCallback<ActivityResult> pickPhotoCallback;
    private final ActivityResultLauncher<Intent> pickPhotoLauncher;
    private BroadcastReceiver receiver;
    private final ActivityResultLauncher<Intent> requestCropLauncher;
    ActivityResultCallback<ActivityResult> requestCropPhotoCallback;
    ActivityResultCallback<ActivityResult> takePhotoCallback;
    ActivityResultLauncher<Intent> takePhotoLauncher;
    ActivityResultCallback<ActivityResult> videoPickCallback;
    ActivityResultLauncher<Intent> videoPickLauncher;
    protected WebView mWebView = null;
    public ClipboardManager clipboard = null;
    private final int REQUEST_VIDEO_ASK_MULTIPLE_PERMISSIONS = 99;
    ActivityResultContracts.StartActivityForResult contractsForChosePhoto = new ActivityResultContracts.StartActivityForResult();
    ActivityResultCallback<ActivityResult> choosePhotoCallback = new ActivityResultCallback() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda14
        @Override // androidx.activity.result.ActivityResultCallback
        public final void onActivityResult(Object obj) {
            this.f$0.m2543lambda$new$0$orghcgIFIF((ActivityResult) obj);
        }
    };

    public static void ensureGameLibLoad() {
    }

    private native void nativeGameStart();

    public static void savePhoneDevice() {
    }

    public void doGoogleSignIn() {
    }

    public void doGoogleSignOut() {
    }

    public void doSaveCrashPID() {
    }

    public IPublishChannel getPublishImpl() {
        return null;
    }

    public boolean isGooglePlayServicesAvailable() {
        return false;
    }

    public boolean isGoogleSignedIn() {
        return false;
    }

    public void openAchievements() {
    }

    public void openLeaderBoards() {
    }

    protected void recordCmd(String str) {
    }

    public void saveCrashlyticsLog(String str) {
    }

    public void saveKeyValue(String str, String str2) {
    }

    public void saveLastcmd(String str) {
    }

    public void submitScore(int i) {
    }

    public void unlockAchievements(String str) {
    }

    public IF() {
        ActivityResultCallback<ActivityResult> activityResultCallback = new ActivityResultCallback() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda15
            @Override // androidx.activity.result.ActivityResultCallback
            public final void onActivityResult(Object obj) {
                this.f$0.m2544lambda$new$1$orghcgIFIF((ActivityResult) obj);
            }
        };
        this.requestCropPhotoCallback = activityResultCallback;
        this.requestCropLauncher = registerForActivityResult(this.contractsForChosePhoto, activityResultCallback);
        this.pickPhotoCallback = new ActivityResultCallback() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda16
            @Override // androidx.activity.result.ActivityResultCallback
            public final void onActivityResult(Object obj) {
                this.f$0.m2547lambda$new$2$orghcgIFIF((ActivityResult) obj);
            }
        };
        this.choosePhotoLauncher = registerForActivityResult(this.contractsForChosePhoto, this.choosePhotoCallback);
        this.pickPhotoLauncher = registerForActivityResult(this.contractsForChosePhoto, this.pickPhotoCallback);
        ActivityResultCallback<ActivityResult> activityResultCallback2 = new ActivityResultCallback() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda17
            @Override // androidx.activity.result.ActivityResultCallback
            public final void onActivityResult(Object obj) {
                this.f$0.m2548lambda$new$3$orghcgIFIF((ActivityResult) obj);
            }
        };
        this.takePhotoCallback = activityResultCallback2;
        this.takePhotoLauncher = registerForActivityResult(this.contractsForChosePhoto, activityResultCallback2);
        this.facebookEnabled = true;
        this.googleplayEnabled = true;
        this.listener = new Branch.BranchReferralInitListener() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda18
            @Override // io.branch.referral.Branch.BranchReferralInitListener
            public final void onInitFinished(JSONObject jSONObject, BranchError branchError) {
                IF.lambda$new$9(jSONObject, branchError);
            }
        };
        ActivityResultCallback<ActivityResult> activityResultCallback3 = new ActivityResultCallback() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda19
            @Override // androidx.activity.result.ActivityResultCallback
            public final void onActivityResult(Object obj) {
                this.f$0.m2545lambda$new$14$orghcgIFIF((ActivityResult) obj);
            }
        };
        this.videoPickCallback = activityResultCallback3;
        this.videoPickLauncher = registerForActivityResult(this.contractsForChosePhoto, activityResultCallback3);
        ActivityResultCallback<ActivityResult> activityResultCallback4 = new ActivityResultCallback() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda20
            @Override // androidx.activity.result.ActivityResultCallback
            public final void onActivityResult(Object obj) {
                this.f$0.m2546lambda$new$15$orghcgIFIF((ActivityResult) obj);
            }
        };
        this.photoZoomCallback = activityResultCallback4;
        this.photoZoomLauncher = registerForActivityResult(this.contractsForChosePhoto, activityResultCallback4);
    }

    public AppEventsLogger getAppEventsLogger() {
        return this.appEventsLogger;
    }

    public void setAppEventsLogger(AppEventsLogger appEventsLogger) {
        this.appEventsLogger = appEventsLogger;
    }

    public CallbackManager getCallbackManager() {
        return this.callbackManager;
    }

    public void setCallbackManager(CallbackManager callbackManager) {
        this.callbackManager = callbackManager;
    }

    public RequestContext getAmazonRc() {
        return this.amazonRc;
    }

    /* JADX INFO: renamed from: lambda$new$0$org-hcg-IF-IF, reason: not valid java name */
    /* synthetic */ void m2543lambda$new$0$orghcgIFIF(ActivityResult activityResult) {
        Intent data;
        if (activityResult.getResultCode() != -1 || (data = activityResult.getData()) == null) {
            return;
        }
        Uri data2 = data.getData();
        Log.d("choosePhotoCallback", "Uri: " + data2);
        if (data2 != null) {
            startPhotoZoom(data2);
        }
    }

    /* JADX INFO: renamed from: lambda$new$1$org-hcg-IF-IF, reason: not valid java name */
    /* synthetic */ void m2544lambda$new$1$orghcgIFIF(ActivityResult activityResult) {
        if (activityResult.getResultCode() == -1) {
            Intent data = activityResult.getData();
            if (data == null) {
                return;
            }
            try {
                saveImg(Crop.getOutput(data));
                return;
            } catch (IOException e) {
                e.printStackTrace();
                return;
            }
        }
        Crop.showImagePickerError(this);
    }

    /* JADX INFO: renamed from: lambda$new$2$org-hcg-IF-IF, reason: not valid java name */
    /* synthetic */ void m2547lambda$new$2$orghcgIFIF(ActivityResult activityResult) {
        if (activityResult.getResultCode() == -1) {
            Intent data = activityResult.getData();
            if (data != null) {
                Crop.of(data.getData(), Uri.fromFile(new File(getCacheDir(), "cropped.jpg"))).asSquare().start(this.requestCropLauncher, this);
                return;
            }
            return;
        }
        Crop.showImagePickerError(this);
    }

    /* JADX INFO: renamed from: lambda$new$3$org-hcg-IF-IF, reason: not valid java name */
    /* synthetic */ void m2548lambda$new$3$orghcgIFIF(ActivityResult activityResult) {
        if (activityResult.getResultCode() == -1) {
            File file = new File(StorageAdapter.getExternalStorageDirectory() + "/image/image.jpg");
            if (SwitchUtils.cropBugFixDisable) {
                startPhotoZoom(Uri.fromFile(file));
            } else {
                Crop.of(Uri.fromFile(file), Uri.fromFile(new File(getCacheDir(), "cropped"))).asSquare().start(this.requestCropLauncher, this);
            }
        }
    }

    static {
        Log.e(TAG, "Load game.so library start");
        System.loadLibrary("game");
        Log.e(TAG, "Load game.so library end");
        ANDROID_ID = "";
        needDelayInitChannels = Arrays.asList("cn_u8", IPublishChannel.PUBLISH_360, "cn_am", IPublishChannel.PUBLISH_BAIDU, "cn_dangle", "cn_ewan", "cn_ewanqf", "cn_htc", "cn_huawei", "cn_k57", "cn_kupai", "cn_lenovo", IPublishChannel.PUBLISH_MI, IPublishChannel.PUBLISH_MIHY, "cn_mz", "cn_nearme", IPublishChannel.PUBLISH_UC, "cn_vivo", "cn_x7sy", IPublishChannel.PUBLISH_TENCENT, "cn_honor");
        isPrivacyAgreed = false;
        gameUid = -1;
        index = -1;
    }

    public static IF getInstance() {
        return instance;
    }

    private static void setDefaultUncaughtExceptionHandler() {
        try {
            Thread.setDefaultUncaughtExceptionHandler(new Thread.UncaughtExceptionHandler() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda10
                @Override // java.lang.Thread.UncaughtExceptionHandler
                public final void uncaughtException(Thread thread, Throwable th) {
                    IF.lambda$setDefaultUncaughtExceptionHandler$4(thread, th);
                }
            });
        } catch (SecurityException unused) {
            System.out.println("Could not set the Default Uncaught Exception Handler");
        }
    }

    static /* synthetic */ void lambda$setDefaultUncaughtExceptionHandler$4(Thread thread, Throwable th) {
        if (th instanceof Exception) {
            LogUtil.printException((Exception) th);
        }
    }

    public static boolean isInstalled(String str) {
        PackageInfo packageInfo;
        if (!isPrivacyAgreed) {
            return false;
        }
        try {
            packageInfo = getInstance().getPackageManager().getPackageInfo(str, 0);
        } catch (PackageManager.NameNotFoundException e) {
            e.printStackTrace();
            packageInfo = null;
        }
        return packageInfo != null;
    }

    public static boolean isWifi() {
        NetworkInfo activeNetworkInfo = ((ConnectivityManager) getInstance().getSystemService("connectivity")).getActiveNetworkInfo();
        return activeNetworkInfo != null && activeNetworkInfo.getType() == 1;
    }

    public static void CheckOK(String str) {
        System.out.println("zym cn1" + str);
        if (isInstalled(str)) {
            System.out.println("zym cn1 lanch");
            getInstance().startActivity(getInstance().getPackageManager().getLaunchIntentForPackage(str));
            System.exit(0);
            return;
        }
        CheckRes();
    }

    public static void CheckRes() {
        getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda2
            @Override // java.lang.Runnable
            public final void run() {
                IF.lambda$CheckRes$5();
            }
        });
    }

    static /* synthetic */ void lambda$CheckRes$5() {
        if (isWifi()) {
            try {
                System.out.println("zym   isWifi");
                new CheckManager(getInstance()).checkUpdate();
                System.out.println("zym   isWifi end");
            } catch (Exception e) {
                System.out.println("zym   isWifi errrrrr");
                e.printStackTrace();
            }
        }
    }

    public void showToast(String str) {
        Message messageObtain = Message.obtain();
        messageObtain.obj = str;
        messageObtain.what = Cocos2dxHandler.HANDLER_SHOW_TOAST;
        handleMessage(messageObtain);
    }

    public void registerPushService() {
        AmazonNotificationManager.doRegisterPushService();
    }

    public String getGoogleLoginInfo() {
        return "";
    }

    public void changeAccount() {
        Native.nativeClearGuideData();
        Intent launchIntentForPackage = getBaseContext().getPackageManager().getLaunchIntentForPackage(getBaseContext().getPackageName());
        launchIntentForPackage.addFlags(67108864);
        finish();
        startActivity(launchIntentForPackage);
        System.exit(0);
    }

    public void changeAccount(boolean z) {
        Native.nativeClearGuideData();
        if (z) {
            Intent launchIntentForPackage = getBaseContext().getPackageManager().getLaunchIntentForPackage(getBaseContext().getPackageName());
            launchIntentForPackage.addFlags(67108864);
            finish();
            startActivity(launchIntentForPackage);
            System.exit(0);
        }
    }

    public void resetGameForChangeAccount(String str) {
        Native.nativeResetGame(str);
    }

    @Override // org.cocos2dx.lib.Cocos2dxActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        Log.i(TAG, "IF onCreate(B)");
        this.permissionLauncher = registerForActivityResult(new ActivityResultContracts.RequestPermission(), new ActivityResultCallback<Boolean>() { // from class: org.hcg.IF.IF.1
            @Override // androidx.activity.result.ActivityResultCallback
            public void onActivityResult(Boolean bool) {
            }
        });
        UIManager.init(this);
        VideoManager.getInstance().getSplashManager().playSplashVideo(this);
        CppCallJava.sendAdjustStatistic("w17dm4", "", "");
        instance = this;
        org.cocos2dx.ext.Jni.init(this);
        super.onCreate(bundle);
        if (needDelayInitChannels.contains(GameContext.getGamePublisher().getPublishChannel())) {
            LiveDataBus.get().with("onPrivacyAgreed", Boolean.class).observe(this, new Observer() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda3
                @Override // androidx.lifecycle.Observer
                public final void onChanged(Object obj) {
                    this.f$0.m2549lambda$onCreate$6$orghcgIFIF((Boolean) obj);
                }
            });
        } else {
            isPrivacyAgreed = true;
            initSDKs();
        }
        VideoManager.getInstance().getSplashManager().notifyGameSplashVideoStart();
        Cocos2dxHelper.setStringForKey("elex_doctor_boom", getString(R.string.elex_doctor_boom));
        setDefaultUncaughtExceptionHandler();
        Native.nativeSetPlatformUID("");
        Native.requestGameSwitch("bi_adjust_open,use_zhichi_help");
        ShareManager.init(this);
        AdMobManager.getInstance().init(this);
        GameContext.getGamePublisher().initlize();
        Tracker tracker = new Tracker();
        try {
            this.clipboard = (ClipboardManager) getSystemService("clipboard");
        } catch (Exception e) {
            tracker.reportException(e);
        }
        LogUtil.tracker = this;
        ConfigManager.calcScale(this);
        ConfigManager.getInstance().publishChannel = getPublishChannelName();
        JniController.jniHelper = this;
        try {
            PackageInfo packageInfo = getPackageManager().getPackageInfo(getPackageName(), 0);
            String str = packageInfo.versionName;
            int i = packageInfo.versionCode;
            String str2 = packageInfo.packageName;
            Native.nativeAPKpackageName(str2);
            Log.d("fb", "fb packageNames=" + str2);
        } catch (PackageManager.NameNotFoundException e2) {
            e2.printStackTrace();
        }
        Log.d("fb", "fb new appLink record start");
        Bundle bundleExtra = getIntent().getBundleExtra(AppLinks.KEY_NAME_APPLINK_DATA);
        Uri data = getIntent().getData();
        String string = data != null ? data.toString() : "";
        Log.d("fb", "fb Uri promotionDeekLink=" + string);
        if (string.contains("cok") && string.contains("promotion") && string.contains("id")) {
            Native.nativeAPPLink(string);
        } else if (bundleExtra != null) {
            String string2 = bundleExtra.getString("target_url");
            Log.d("fb", "fb targetURLString" + string2);
            Log.d("fb", "fb targetURL" + Uri.parse(string2));
            Log.d("fb", "fb targetURL key=" + getUrlParam(string2, "feed_key"));
            Log.d("fb", "fb targetURL request_ids=" + getUrlParam(string2, "request_ids"));
            Native.nativeAPPLink(string2);
            Log.d("fb", "fb targetURL request_ids end");
        } else {
            Log.d("fb", "fb appLink appLinkData NULL");
        }
        if (string.contains("validateChat")) {
            ChatServiceController.isValidateChat = true;
        }
        if (!checkSDCardAvailable()) {
            FBUtil.appEventSdCardUnAvable(Environment.getExternalStorageState());
        }
        if (org.cocos2dx.ext.Jni.isDebugMode) {
            new Timer().schedule(new TimerTask() { // from class: org.hcg.IF.IF.2
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    Log.i("memory", AOEUtil.getDeviceAvaialbeMemorySize(IF.getInstance()) + "/" + AOEUtil.getDeviceTotalMemory(IF.getInstance()));
                }
            }, 0L, 10000L);
        }
        getApkCode();
        if (Udid.useNewUuid()) {
            Native.nativeSetConfig("getDataFromCloud", "1");
            Udid.getDataFromCloud();
        }
        if (FBUtil.isSupportFacebook()) {
            try {
                Log.d("fb", "fb defferred deep link begin");
                AppLinkData.fetchDeferredAppLinkData(this, new AppLinkData.CompletionHandler() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda4
                    @Override // com.facebook.applinks.AppLinkData.CompletionHandler
                    public final void onDeferredAppLinkDataFetched(AppLinkData appLinkData) {
                        IF.lambda$onCreate$7(appLinkData);
                    }
                });
                Log.d("fb", "fb defferred deep link end");
            } catch (Exception e3) {
                Log.e("Fb", "fb defferred deep link Exception:" + e3.getMessage());
            }
        }
        String[] strArrSplit = getCallerProcessName(this).split("\\.");
        String str3 = "google-services-" + strArrSplit[strArrSplit.length - 1] + ".json";
        Log.d("COK_FCM", "jsonName: " + str3);
        getPublishImpl().initFCM(this, str3);
        PermissionSupervisor.getInstance().setMainActivity(this);
        if (isSupportAmazon()) {
            RequestContext requestContextCreate = RequestContext.create(getContext());
            this.amazonRc = requestContextCreate;
            requestContextCreate.registerListener(new AmazonAuthorizeListener());
        }
    }

    /* JADX INFO: renamed from: lambda$onCreate$6$org-hcg-IF-IF, reason: not valid java name */
    /* synthetic */ void m2549lambda$onCreate$6$orghcgIFIF(Boolean bool) {
        if (bool.booleanValue()) {
            initSDKs();
        }
    }

    static /* synthetic */ void lambda$onCreate$7(AppLinkData appLinkData) {
        String string = "";
        if (appLinkData == null) {
            Log.d("fb", "fb no appLinkData");
        } else {
            Uri targetUri = appLinkData.getTargetUri();
            if (targetUri != null) {
                string = targetUri.toString();
            }
        }
        Log.d("fb", "fb defferred deep DeepLink=" + string);
        if (string.contains("cok") && string.contains("promotion") && string.contains("id")) {
            Native.nativeAPPLink(string);
        }
    }

    public static boolean isSupportAmazon() {
        return GameContext.getGamePublisher().isSupportAmazon();
    }

    public void initSDKs() {
        MailManager.tracker = this;
        Native.nativeSetParseRegisterId(GameContext.getGamePublisher().getParseNotifyToken());
        dealAndroidId();
        asyncOperationCallBack();
        ChatServiceController.init(this, false);
        ChatUIManager.getInstance().init(this);
        CrashReportManager.init(getApplicationContext());
        ScreenShotListenManager screenShotListenManagerNewInstance = ScreenShotListenManager.newInstance(this);
        this.manager = screenShotListenManagerNewInstance;
        screenShotListenManagerNewInstance.setListener(new ScreenShotListenManager.OnScreenShotListener() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda0
            @Override // com.clash.of.screenshot.ScreenShotListenManager.OnScreenShotListener
            public final void onShot(String str) {
                IF.lambda$initSDKs$8(str);
            }
        });
        this.receiver = new NetworkChangeReceiver();
        IntentFilter intentFilter = new IntentFilter();
        intentFilter.addAction("android.net.conn.CONNECTIVITY_CHANGE");
        registerReceiver(this.receiver, intentFilter);
    }

    static /* synthetic */ void lambda$initSDKs$8(String str) {
        Log.d(DebugLog.GAME_TAG, "OnScreenShotListener.onShot");
        Native.notifyScrenntShot(str);
    }

    static /* synthetic */ void lambda$new$9(JSONObject jSONObject, BranchError branchError) {
        if (jSONObject != null) {
            SDKLog.d(TAG, "Branch onInitFinished: " + jSONObject);
        }
        if (branchError != null) {
            SDKLog.d(TAG, branchError.getMessage());
            return;
        }
        if (jSONObject == null) {
            return;
        }
        Iterator<String> itKeys = jSONObject.keys();
        while (itKeys.hasNext()) {
            String string = itKeys.next().toString();
            if (!"".equals(string)) {
                try {
                    Native.nativeSetBranchValue(string, jSONObject.getString(string));
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        }
    }

    private void asyncOperationCallBack() {
        Branch.getAutoInstance(this);
        Branch.sessionBuilder(this).withCallback(this.listener).withData(getIntent().getData()).init();
    }

    public synchronized void dealAndroidId() {
        if (TextUtils.isEmpty(ANDROID_ID)) {
            String sharePreferenceString = SharePreferenceUtil.getSharePreferenceString(getApplicationContext(), "cok_android_id", "");
            ANDROID_ID = sharePreferenceString;
            if (TextUtils.isEmpty(sharePreferenceString)) {
                ANDROID_ID = Settings.Secure.getString(getContentResolver(), "android_id");
                SharePreferenceUtil.setPreferenceString(getApplicationContext(), "cok_android_id", ANDROID_ID);
            }
        }
    }

    private String getCallerProcessName(Context context) {
        String nameForUid = context.getPackageManager().getNameForUid(Binder.getCallingUid());
        return nameForUid != null ? nameForUid : "";
    }

    private static String getUrlParam(String str, String str2) {
        if (StringUtils.isBlank(str) || StringUtils.isBlank(str2)) {
            return "";
        }
        String[] strArrSplit = StringUtils.split(str, '?');
        if (strArrSplit.length <= 1) {
            return "";
        }
        for (String str3 : StringUtils.split(strArrSplit[1], Typography.amp)) {
            String[] strArrSplit2 = StringUtils.split(str3, '=');
            if (str2.equals(strArrSplit2[0])) {
                return strArrSplit2[1];
            }
        }
        return "";
    }

    @Override // androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onStart() {
        super.onStart();
        Log.i(TAG, "onStart");
    }

    @Override // androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onStop() {
        super.onStop();
        Log.i(TAG, "onStop");
        ScreenShotListenManager screenShotListenManager = this.manager;
        if (screenShotListenManager != null) {
            screenShotListenManager.stopListen();
        }
    }

    public void finishGame() {
        finish();
    }

    @Override // org.cocos2dx.lib.Cocos2dxActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onResume() {
        super.onResume();
        Log.i(TAG, "onResume");
        ElvaChatServiceHelper.setSobotEnabled(GameSwitchManager.isEnable(GameSwitchConstants.SOBOT_ENABLE));
        BiManager.getInstance().onResumeBi(this);
        isSharing = false;
        this.isResume = true;
        ScreenShotListenManager screenShotListenManager = this.manager;
        if (screenShotListenManager != null) {
            screenShotListenManager.startListen();
        }
        VideoPlayer.onResume();
        AdMobManager.getInstance().onResume();
        VideoManager.getInstance().onResume();
        if (isSupportAmazon()) {
            this.amazonRc.onResume();
        }
    }

    @Override // org.cocos2dx.lib.Cocos2dxActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onPause() {
        super.onPause();
        Log.i(TAG, "onPause");
        BiManager.getInstance().onPauseBi(getContext());
        this.isResume = false;
        VideoPlayer.onPause();
        AdMobManager.getInstance().onPause();
        VideoManager.getInstance().onPause();
    }

    @Override // org.cocos2dx.lib.Cocos2dxActivity, androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        Log.i(TAG, "IF onDestroy()");
        ShareManager.destroy();
        BroadcastReceiver broadcastReceiver = this.receiver;
        if (broadcastReceiver != null) {
            unregisterReceiver(broadcastReceiver);
        }
        super.onDestroy();
        Process.killProcess(Process.myPid());
        AdMobManager.getInstance().onDestroy();
    }

    public void displayWebView(final int i, final int i2, final int i3, final int i4) {
        runOnUiThread(new Runnable() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda9
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m2542lambda$displayWebView$10$orghcgIFIF(i, i2, i3, i4);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$displayWebView$10$org-hcg-IF-IF, reason: not valid java name */
    /* synthetic */ void m2542lambda$displayWebView$10$orghcgIFIF(int i, int i2, int i3, int i4) {
        removeWebView();
        this.mWebView = new WebView(getInstance());
        resetWebviewLayout();
        this.mWebView.removeJavascriptInterface("searchBoxJavaBridge_");
        this.mWebView.removeJavascriptInterface("accessibility");
        this.mWebView.removeJavascriptInterface("accessibilityTraversal");
        this.mWebLayout.addView(this.mWebView);
        this.mWebView.requestFocus();
        this.mWebView.setBackgroundColor(0);
        if (SwitchManager.isEnable(Constant.WEBVIEW_LOCAL_CACHE)) {
            this.mWebView.getSettings().setCacheMode(-1);
        } else {
            this.mWebView.getSettings().setCacheMode(2);
        }
        this.mWebView.getSettings().setMixedContentMode(1);
        this.mWebView.getSettings().setJavaScriptEnabled(true);
        this.mWebView.setBackgroundColor(-1711276033);
        LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) this.mWebView.getLayoutParams();
        layoutParams.leftMargin = i;
        layoutParams.topMargin = i2;
        layoutParams.width = i3;
        layoutParams.height = i4;
        this.mWebView.setLayoutParams(layoutParams);
        this.mWebView.setWebViewClient(new WebViewHelper.JsWebViewClient(getWebViewHelper()));
        this.mWebView.setWebChromeClient(new WebViewHelper.JsWebChromeClient(getWebViewHelper()));
    }

    public void updateURL(final String str) {
        runOnUiThread(new Runnable() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda13
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m2554lambda$updateURL$11$orghcgIFIF(str);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$updateURL$11$org-hcg-IF-IF, reason: not valid java name */
    /* synthetic */ void m2554lambda$updateURL$11$orghcgIFIF(String str) {
        if (this.mWebView != null) {
            WebViewAdapter.checkAndChange(getInstance(), this.mWebView, str);
            this.mWebView.loadUrl(str);
        }
    }

    @Override // androidx.activity.ComponentActivity, android.app.Activity
    public void onBackPressed() {
        WebView webView = this.mWebView;
        if (webView == null || !webView.isShown()) {
            return;
        }
        removeWebView();
    }

    public void removeWebView() {
        Log.d(TAG, "removeWebView.");
        if (WebViewAdapter.removeAmazonTempWebView() || WebViewAdapter.preventRemoveAmazonRealWebView(this.mWebView) || this.mWebView == null) {
            return;
        }
        runOnUiThread(new Runnable() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda5
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m2551lambda$removeWebView$12$orghcgIFIF();
            }
        });
        runOnGLThread(new Runnable() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda6
            @Override // java.lang.Runnable
            public final void run() {
                IF.lambda$removeWebView$13();
            }
        });
    }

    /* JADX INFO: renamed from: lambda$removeWebView$12$org-hcg-IF-IF, reason: not valid java name */
    /* synthetic */ void m2551lambda$removeWebView$12$orghcgIFIF() {
        WebView webView = this.mWebView;
        if (webView != null) {
            LinearLayout linearLayout = this.mWebLayout;
            if (linearLayout != null) {
                linearLayout.removeView(webView);
            }
            this.mWebView.destroy();
            this.mWebView = null;
            LinearLayout linearLayout2 = this.mWebLayout;
            if (linearLayout2 != null) {
                ((ViewGroup) linearLayout2.getParent()).removeView(this.mWebLayout);
                this.mWebLayout = null;
            }
        }
    }

    static /* synthetic */ void lambda$removeWebView$13() {
        Native.nativeRemoveWaitInterface();
        Native.nativeAndroidPaymentFail();
        Native.nativePostNotification("WebActivityView.close");
    }

    @Override // org.cocos2dx.lib.Cocos2dxActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        Bundle extras;
        if (i == TENCENT_SURVEY_REQUEST_CODE) {
            String string = "";
            if (intent != null) {
                try {
                    extras = intent.getExtras();
                } catch (Exception unused) {
                    return;
                }
            } else {
                extras = null;
            }
            if (extras != null) {
                string = extras.getString("actiontype");
            }
            if (!TextUtils.isEmpty(string) && "tencentSurvey".equals(string) && extras != null && i2 == 0) {
                Native.notifyGameTengXunWenJuanCommitStatus(extras.getString("appid", "10001"), Native.nativeGetUID(), extras.getString("surveyid"), 0);
                return;
            }
        }
        if (ShareManager.handlerActivityResult(this, i, i2, intent) || getWebViewHelper().handlerActivityResult(i, i2, intent)) {
            return;
        }
        super.onActivityResult(i, i2, intent);
        CallbackManager callbackManager = this.callbackManager;
        if (callbackManager != null) {
            callbackManager.onActivityResult(i, i2, intent);
        }
    }

    public void showPicturePicker1(int i, int i2) {
        if (checkCameraHardware()) {
            gameUid = i;
            index = i2;
            if (!PermissionSupervisor.getInstance().checkLordPortraitPermissions(getInstance(), new PermissionRequestListener() { // from class: org.hcg.IF.IF.3
                @Override // org.hcg.IF.permission.PermissionRequestListener
                public void onRequestDenied() {
                }

                @Override // org.hcg.IF.permission.PermissionRequestListener
                public void onRequestDeniedAndNeverAskAgain() {
                }

                @Override // org.hcg.IF.permission.PermissionRequestListener
                public void onRequestSucess() {
                    Intent intent = new Intent("android.media.action.IMAGE_CAPTURE");
                    File file = new File(StorageAdapter.getExternalStorageDirectory(), "/image/image.jpg");
                    intent.putExtra("output", FileProvider.getUriForFile(Cocos2dxActivity.getContext(), IF.this.getPackageName() + ".fileprovider", file));
                    IF.this.takePhotoLauncher.launch(intent);
                }
            })) {
                Log.d("LORD PORTRAIT", "permission denied!");
                return;
            } else {
                Log.d("LORD PORTRAIT", "permission permitted!");
                return;
            }
        }
        showPicturePicker2(i, i2);
    }

    public void showPicturePicker2(int i, int i2) {
        if (!SwitchUtils.cropBugFixDisable) {
            showPicturePickerNew(i, i2);
            return;
        }
        gameUid = i;
        index = i2;
        Intent intent = new Intent("android.intent.action.GET_CONTENT");
        intent.setType(IMAGE_UNSPECIFIED);
        this.choosePhotoLauncher.launch(intent);
    }

    public void showPicturePickerNew(int i, int i2) {
        gameUid = i;
        index = i2;
        Crop.pickImage(this.pickPhotoLauncher);
    }

    public void showVideoPicker(int i, int i2) {
        gameUid = i;
        index = i2;
        Intent intent = new Intent("android.intent.action.PICK", MediaStore.Video.Media.EXTERNAL_CONTENT_URI);
        intent.setType("video/*");
        this.videoPickLauncher.launch(intent);
    }

    /* JADX INFO: renamed from: lambda$new$14$org-hcg-IF-IF, reason: not valid java name */
    /* synthetic */ void m2545lambda$new$14$orghcgIFIF(ActivityResult activityResult) {
        Intent data;
        if (activityResult.getResultCode() != -1 || (data = activityResult.getData()) == null) {
            return;
        }
        Log.d(LogUtil.TAG_XM, "select success: ");
        saveVideo(data);
    }

    /* JADX INFO: renamed from: lambda$new$15$org-hcg-IF-IF, reason: not valid java name */
    /* synthetic */ void m2546lambda$new$15$orghcgIFIF(ActivityResult activityResult) {
        Intent data;
        if (activityResult.getResultCode() != -1 || (data = activityResult.getData()) == null) {
            return;
        }
        saveImg(data);
    }

    public void startPhotoZoom(Uri uri) {
        System.out.println(uri);
        Intent intent = new Intent("com.android.camera.action.CROP");
        intent.setDataAndType(uri, IMAGE_UNSPECIFIED);
        intent.putExtra("crop", "true");
        intent.putExtra("aspectX", 1);
        intent.putExtra("aspectY", 1);
        intent.putExtra("outputX", 90);
        intent.putExtra("outputY", 90);
        intent.putExtra("return-data", true);
        Log.d("startPhotoZoom", "startPhotoZoom" + uri);
        try {
            this.photoZoomLauncher.launch(intent);
        } catch (Throwable unused) {
        }
    }

    public void saveImg(Intent intent) {
        if (intent.getExtras() != null) {
            Bitmap bitmap = (Bitmap) intent.getParcelableExtra("data");
            bitmap.compress(Bitmap.CompressFormat.JPEG, 75, new ByteArrayOutputStream());
            final String strSavePhotoToSDCard = savePhotoToSDCard(bitmap, StorageAdapter.getExternalStorageDirectory().getAbsolutePath(), gameUid + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + index);
            if (new File(strSavePhotoToSDCard).exists()) {
                getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda1
                    @Override // java.lang.Runnable
                    public final void run() {
                        FBUtil.nativeSendHeadImgUrl(strSavePhotoToSDCard);
                    }
                });
            }
        }
    }

    private void saveImg(Uri uri) throws IOException {
        final String strSavePhotoToSDCard = savePhotoToSDCard(BitmapUtil.rotateBitmapByDegree(BitmapUtil.getBitmapFormUri(this, uri), BitmapUtil.getBitmapDegree(BitmapUtil.getFileFromMediaUri(this, uri).getAbsolutePath())), StorageAdapter.getExternalStorageDirectory().getAbsolutePath(), gameUid + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + index);
        if (new File(strSavePhotoToSDCard).exists()) {
            getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda8
                @Override // java.lang.Runnable
                public final void run() {
                    FBUtil.nativeSendHeadImgUrl(strSavePhotoToSDCard);
                }
            });
        }
    }

    public void saveVideo(Intent intent) {
        Uri data = intent.getData();
        if (data == null) {
            return;
        }
        String path = FileVideoUtils.getPath(this, data);
        if (Objects.equals(path, "") || path == null) {
            Log.d(TAG, "saveVideo" + path);
        }
    }

    private boolean checkCameraHardware() {
        return getApplicationContext().getPackageManager().hasSystemFeature("android.hardware.camera.any");
    }

    public String savePhotoToSDCard(Bitmap bitmap, String str, String str2) {
        if (!checkSDCardAvailable()) {
            return "";
        }
        File file = new File(str);
        if (!file.exists()) {
            file.mkdirs();
        }
        File file2 = new File(str, str2 + ".jpg");
        String absolutePath = file2.getAbsolutePath();
        try {
            FileOutputStream fileOutputStream = new FileOutputStream(file2);
            if (bitmap != null) {
                try {
                    if (bitmap.compress(Bitmap.CompressFormat.JPEG, 100, fileOutputStream)) {
                        fileOutputStream.flush();
                    }
                } finally {
                }
            }
            fileOutputStream.close();
            return absolutePath;
        } catch (FileNotFoundException e) {
            file2.delete();
            e.printStackTrace();
            return absolutePath;
        } catch (IOException e2) {
            file2.delete();
            e2.printStackTrace();
            return absolutePath;
        }
    }

    public boolean checkSDCardAvailable() {
        return Environment.getExternalStorageState().equals("mounted");
    }

    public static boolean isExternalStoragePermissionsAvaiable() {
        return ActivityCompat.checkSelfPermission(instance, "android.permission.WRITE_EXTERNAL_STORAGE") == 0;
    }

    public static int getNetWorkType() {
        return DeviceUtil.getNetWorkType(instance);
    }

    @Override // com.elex.chatservice.util.IAnalyticTracker
    public void trackException(String str, String str2, String str3, String str4) {
        if (SwitchUtils.fbTrackEnable) {
            try {
                FBUtil.appEventException(str, str2, str3, str4);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    @Override // com.elex.chatservice.util.IAnalyticTracker
    public void trackMessage(String str, String... strArr) {
        if (SwitchUtils.fbTrackEnable) {
            try {
                FBUtil.appEventMessage(str, strArr);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    @Override // com.elex.chatservice.util.IAnalyticTracker
    public void trackValue(String str, Object... objArr) {
        if (SwitchUtils.fbTrackEnable) {
            try {
                FBUtil.appEventValue(str, objArr);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    @Override // com.elex.chatservice.util.IAnalyticTracker
    public void transportMail(String str, int i) {
        System.out.println("IF transportMail showMailType:" + i);
        Net.transportMailInfo(str, i);
    }

    @Override // com.elex.chatservice.util.IAnalyticTracker
    public void transportMailArray(String str) {
        System.out.println("IF transportMailArray:" + str);
        Net.transportMailArray(str);
    }

    @Override // com.elex.chatservice.util.IJniCallHelper
    public <T> T excuteJNIMethod(String str, Object[] objArr) {
        return (T) ChatServiceJniHandle.excuteJNIMethod(str, objArr);
    }

    @Override // com.elex.chatservice.util.IJniCallHelper
    public void excuteJNIVoidMethod(String str, Object[] objArr) {
        ChatServiceJniHandle.excuteJNIVoidMethod(str, objArr);
    }

    public void saveCrashPID() {
        doSaveCrashPID();
    }

    public void getApkCode() {
        Message messageObtain = Message.obtain();
        messageObtain.what = Cocos2dxHandler.HADNLER_GET_APKCODE;
        handleMessage(messageObtain);
    }

    public String getBatteryState() {
        Intent intentRegisterReceiver = instance.registerReceiver(null, new IntentFilter("android.intent.action.BATTERY_CHANGED"));
        int intExtra = intentRegisterReceiver.getIntExtra("status", -1);
        boolean z = intExtra == 2 || intExtra == 5;
        int intExtra2 = intentRegisterReceiver.getIntExtra("plugged", -1);
        boolean z2 = intExtra2 == 2;
        boolean z3 = intExtra2 == 1;
        int intExtra3 = intentRegisterReceiver.getIntExtra(FirebaseAnalytics.Param.LEVEL, -1);
        int intExtra4 = intentRegisterReceiver.getIntExtra("scale", -1);
        return "status:" + intExtra + "|isCharging:" + z + "|usbCharge:" + z2 + "|acCharge:" + z3 + "|level:" + intExtra3 + "|scale:" + intExtra4 + "|batteryPct:" + (intExtra3 / intExtra4);
    }

    @Override // androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onNewIntent(Intent intent) {
        String string;
        super.onNewIntent(intent);
        setIntent(intent);
        if (intent != null && intent.getExtras() != null && (intent.getExtras().getString(LocalNotificationManager.PUSH_CLICK_DATA) != null || intent.getExtras().containsKey(LocalNotificationManager.PUSH_CLICK_DATA_TYPE))) {
            LocalNotificationManager.wasNotificationSelected = true;
            LocalNotificationManager.selectedNotificationCode = intent.getStringExtra(LocalNotificationManager.NOTIFICATION_CODE_KEY);
            LocalNotificationManager.selectedNotificationData = intent.getByteArrayExtra(LocalNotificationManager.ACTION_DATA_KEY);
            LocalNotificationManager localNotificationManager = new LocalNotificationManager(getContext());
            if (intent.getExtras().getString(LocalNotificationManager.PUSH_CLICK_DATA) != null) {
                localNotificationManager.setPushClickData(intent.getExtras().getString(LocalNotificationManager.PUSH_CLICK_DATA));
            }
            if (intent.getExtras().containsKey(LocalNotificationManager.PUSH_CLICK_DATA_TYPE)) {
                localNotificationManager.setPushClickDataType(intent.getExtras().getInt(LocalNotificationManager.PUSH_CLICK_DATA_TYPE));
            }
        }
        ShareManager.onNewIntent(this, intent);
        Uri data = intent.getData();
        if (data == null) {
            string = "";
        } else {
            string = data.toString();
        }
        Log.d("fb", "fb onNewIntent Uri promotionDeekLink=" + string);
        if (string.contains("cok") && string.contains("promotion") && string.contains("id")) {
            Native.nativeAPPLinkSendImmediate(string);
        }
        Branch.sessionBuilder(this).withCallback(this.listener).reInit();
    }

    public static void initDatabase(boolean z, boolean z2) {
        DBManager.initDatabase(z, z2);
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    public void onRequestPermissionsResult(int i, String[] strArr, int[] iArr) {
        PermissionManager.getInstance().onRequestPermissionsResult(i, strArr, iArr);
        PermissionSupervisor.getInstance().onRequestPermissionsResult(i, strArr, iArr);
    }

    @Override // com.elex.chatservice.util.IAnalyticTracker
    public String getPublishChannelName() {
        return getInstance().getPublishImpl().getPublishChannel();
    }

    @Override // com.elex.chatservice.util.IAnalyticTracker
    public String getGameDeviceId() {
        return Device.getUid();
    }

    @Override // com.elex.chatservice.util.IAnalyticTracker
    public void exitToApp() {
        Intent intent = new Intent();
        intent.putExtra("return", "validateChat");
        setResult(-1, intent);
        finish();
    }

    @Override // android.app.Activity
    protected void onRestart() {
        super.onRestart();
        Log.i(TAG, "onRestart");
        if (isSharing) {
            isSharing = false;
            new Handler().postDelayed(new Runnable() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda11
                @Override // java.lang.Runnable
                public final void run() {
                    this.f$0.m2550lambda$onRestart$18$orghcgIFIF();
                }
            }, 1000L);
        }
    }

    /* JADX INFO: renamed from: lambda$onRestart$18$org-hcg-IF-IF, reason: not valid java name */
    /* synthetic */ void m2550lambda$onRestart$18$orghcgIFIF() {
        if (this.isResume) {
            return;
        }
        Log.i("IF", "分享成功，留在微信");
        JniController.getInstance().excuteJNIVoidMethod("notifyShareResult", new Object[]{Integer.valueOf(REQUEST_SUCESS), Integer.valueOf(WeixinUtil.WEIXIN_TYPE)});
    }

    public WebViewHelper getWebViewHelper() {
        if (this.mHelper == null) {
            this.mHelper = new WebViewHelper(this);
        }
        return this.mHelper;
    }

    public void resetWebviewLayout() {
        if (this.mWebLayout == null) {
            LinearLayout linearLayout = new LinearLayout(this);
            this.mWebLayout = linearLayout;
            addContentView(linearLayout, new LinearLayout.LayoutParams(-1, -1));
        }
    }

    public void initBi(HashMap<String, Object> map) {
        if (!map.containsKey("androidId")) {
            TextUtils.isEmpty(ANDROID_ID);
        }
        if (needDelayInitChannels.contains(GameContext.getGamePublisher().getPublishChannel())) {
            map.put("dataMode", "COMPLIANCE");
            map.put("biUrl", "https://bi-us-app.elexapp.com/client/loadingcn");
        }
        BiManager.getInstance().initBi(this, map);
    }

    public void initAiHelp(boolean z) {
        ElvaChatServiceHelper.init(z, this);
    }

    public void updateGameBiInfo(HashMap<String, String> map) {
        BiManager.getInstance().updateGameBiInfo(this, map);
    }

    public void requestNotificationPermission() {
        if (getApplicationInfo().targetSdkVersion >= 33) {
            if (Build.VERSION.SDK_INT >= 33) {
                if (ActivityCompat.shouldShowRequestPermissionRationale(this, POST_NOTIFICATION)) {
                    showNotificationRequest(true);
                    return;
                } else {
                    if (ActivityCompat.checkSelfPermission(this, POST_NOTIFICATION) != 0) {
                        showNotificationRequest(false);
                        return;
                    }
                    return;
                }
            }
            if (NotificationManagerCompat.from(getContext()).areNotificationsEnabled()) {
                return;
            }
            enableNotification(this);
        }
    }

    private void showNotificationRequest(final boolean z) {
        runOnUiThread(new Runnable() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda12
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m2553lambda$showNotificationRequest$20$orghcgIFIF(z);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$showNotificationRequest$20$org-hcg-IF-IF, reason: not valid java name */
    /* synthetic */ void m2553lambda$showNotificationRequest$20$orghcgIFIF(final boolean z) {
        final AlertDialog alertDialogCreate = new AlertDialog.Builder(getInstance()).create();
        if (alertDialogCreate == null) {
            return;
        }
        alertDialogCreate.show();
        Window window = alertDialogCreate.getWindow();
        window.setContentView(com.elex.chatservice.R.layout.cs__confirm_dialog);
        window.setBackgroundDrawable(new ColorDrawable());
        window.setLayout(-1, -1);
        alertDialogCreate.setCancelable(true);
        alertDialogCreate.setCanceledOnTouchOutside(true);
        TextView textView = (TextView) window.findViewById(com.elex.chatservice.R.id.alertTextView);
        Button button = (Button) window.findViewById(com.elex.chatservice.R.id.exitBtn0);
        ((Button) window.findViewById(com.elex.chatservice.R.id.exitBtn1)).setVisibility(8);
        textView.setText(LanguageManager.getLangByKey(LanguageKeys.KEY_REQUEST_NOTIFICATION_PERMISSION));
        button.setText(LanguageManager.getLangByKey(LanguageKeys.PERMISSION_BTN_REQUEST_NOW));
        button.setOnClickListener(new View.OnClickListener() { // from class: org.hcg.IF.IF$$ExternalSyntheticLambda7
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m2552lambda$showNotificationRequest$19$orghcgIFIF(alertDialogCreate, z, view);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$showNotificationRequest$19$org-hcg-IF-IF, reason: not valid java name */
    /* synthetic */ void m2552lambda$showNotificationRequest$19$orghcgIFIF(AlertDialog alertDialog, boolean z, View view) {
        if (alertDialog != null) {
            alertDialog.cancel();
        }
        if (z) {
            enableNotification(getInstance());
            return;
        }
        ActivityResultLauncher<String> activityResultLauncher = this.permissionLauncher;
        if (activityResultLauncher != null) {
            activityResultLauncher.launch(POST_NOTIFICATION);
        }
    }

    public static void enableNotification(Context context) {
        try {
            Intent intent = new Intent();
            intent.setAction("android.settings.APP_NOTIFICATION_SETTINGS");
            intent.putExtra("android.provider.extra.APP_PACKAGE", context.getPackageName());
            intent.putExtra("android.provider.extra.CHANNEL_ID", context.getApplicationInfo().uid);
            intent.putExtra("app_package", context.getPackageName());
            intent.putExtra("app_uid", context.getApplicationInfo().uid);
            context.startActivity(intent);
        } catch (Exception e) {
            e.printStackTrace();
            Intent intent2 = new Intent();
            intent2.setAction("android.settings.APPLICATION_DETAILS_SETTINGS");
            intent2.setData(Uri.fromParts("package", context.getPackageName(), null));
            context.startActivity(intent2);
        }
    }

    public void sendBiEvent(String str, HashMap<String, String> map) {
        BiManager.getInstance().sendBiEvent(this, str, map);
    }

    @Override // com.sina.weibo.sdk.share.WbShareCallback
    public void onComplete() {
        ShareManager.onWbShareSuccess();
    }

    @Override // com.sina.weibo.sdk.share.WbShareCallback
    public void onError(UiError uiError) {
        ShareManager.onWbShareFail();
    }

    @Override // com.sina.weibo.sdk.share.WbShareCallback
    public void onCancel() {
        ShareManager.onWbShareCancel();
    }

    public int getSafetyTopHeight() {
        return ScreenUtil.getNotchOrStatusBarHeight(this);
    }
}
