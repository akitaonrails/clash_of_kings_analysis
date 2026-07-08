package net.aihelp.init;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.text.TextUtils;
import android.util.Log;
import com.amazonaws.services.s3.model.InstructionFileId;
import java.lang.ref.WeakReference;
import net.aihelp.common.Const;
import net.aihelp.common.IntentValues;
import net.aihelp.common.SpKeys;
import net.aihelp.config.AIHelpContext;
import net.aihelp.config.ConversationConfig;
import net.aihelp.config.FaqConfig;
import net.aihelp.config.OperationConfig;
import net.aihelp.config.UserConfig;
import net.aihelp.config.enums.PublishCountryOrRegion;
import net.aihelp.config.enums.PushPlatform;
import net.aihelp.core.net.http.config.HttpConfig;
import net.aihelp.core.net.monitor.NetworkMonitorManager;
import net.aihelp.core.net.mqtt.config.MqttConfig;
import net.aihelp.core.util.concurrent.ApiExecutorFactory;
import net.aihelp.core.util.crash.AIHelpCrashHandler;
import net.aihelp.data.localize.LocalizeHelper;
import net.aihelp.data.logic.InitPresenter;
import net.aihelp.exception.AIHelpInitException;
import net.aihelp.ui.helper.ElvaBotHelper;
import net.aihelp.ui.helper.StatisticHelper;
import net.aihelp.ui.listener.OnAIHelpInitializedCallback;
import net.aihelp.ui.listener.OnAIHelpSessionCloseCallback;
import net.aihelp.ui.listener.OnAIHelpSessionOpenCallback;
import net.aihelp.ui.listener.OnMessageCountArrivedCallback;
import net.aihelp.ui.listener.OnNetworkCheckResultCallback;
import net.aihelp.ui.listener.OnOperationUnreadChangedCallback;
import net.aihelp.ui.listener.OnSpecificFormSubmittedCallback;
import net.aihelp.ui.listener.OnSpecificUrlClickedCallback;
import net.aihelp.utils.AppInfoUtil;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.SchemaUtil;
import net.aihelp.utils.SpUtil;
import net.aihelp.utils.TLog;
import net.aihelp.utils.ToastUtil;

/* JADX INFO: loaded from: classes6.dex */
class AIHelpCore {
    private OnAIHelpInitializedCallback initListener;
    private WeakReference<Activity> mActivity;
    private Context mAppContext;
    private InitPresenter mInitPresenter;

    public void init(final Context context, String str, String str2, String str3, final String str4) throws AIHelpInitException {
        try {
            final String strTrim = !TextUtils.isEmpty(str) ? str.trim() : str;
            final String strTrim2 = !TextUtils.isEmpty(str2) ? str2.trim() : str2;
            final String strGenerateAppIdFromAppKey = generateAppIdFromAppKey(str, str2, str3);
            SchemaUtil.validateInitializeCredentials(context, strTrim, strTrim2, strGenerateAppIdFromAppKey);
            ApiExecutorFactory.getHandlerExecutor().runOnUiThread(new Runnable() { // from class: net.aihelp.init.AIHelpCore.1
                @Override // java.lang.Runnable
                public void run() {
                    if (context instanceof Activity) {
                        AIHelpCore.this.mActivity = new WeakReference((Activity) context);
                    }
                    AIHelpCore.this.mAppContext = context.getApplicationContext();
                    AIHelpContext.getInstance().setContext(AIHelpCore.this.mAppContext);
                    AIHelpCrashHandler.INSTANCE.init(AIHelpCore.this.mAppContext);
                    AIHelpCore aIHelpCore = AIHelpCore.this;
                    aIHelpCore.mInitPresenter = new InitPresenter(aIHelpCore.mAppContext, strTrim, strTrim2, strGenerateAppIdFromAppKey, str4);
                    if (SpUtil.getInstance().getBoolean(SpKeys.TOGGLE_LOG)) {
                        TLog.initLog(true);
                    }
                    NetworkMonitorManager.getInstance().init(AIHelpCore.this.mAppContext);
                    AIHelpCore.this.mInitPresenter.loadUpListeners(AIHelpCore.this.initListener);
                    AIHelpCore.this.mInitPresenter.doInitForAIHelp();
                }
            });
        } catch (AIHelpInitException e) {
            throw e;
        } catch (Exception e2) {
            e2.printStackTrace();
        }
    }

    private String generateAppIdFromAppKey(String str, String str2, String str3) {
        if (TextUtils.isEmpty(str3) && !TextUtils.isEmpty(str) && !TextUtils.isEmpty(str2)) {
            String strReplace = str2.replace("https://", "").replace("http://", "");
            String strMd5 = HttpConfig.md5(str.toLowerCase() + "AIHelpSDKToAndroidAppId");
            return strReplace.toLowerCase().substring(0, strReplace.indexOf(InstructionFileId.DOT)) + "_platform_" + strMd5;
        }
        return str3.trim();
    }

    void updateSDKLanguage(String str) {
        try {
            if (isInitStillInProgress()) {
                return;
            }
            this.mInitPresenter.updateSDKLanguage(str);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void showConversation(ConversationConfig conversationConfig) {
        try {
            if (!isInitStillInProgress() && !MqttConfig.getInstance().isConnected()) {
                this.mInitPresenter.updateConversationFields(conversationConfig);
                Intent showSupportIntent = IntentValues.getShowSupportIntent(this.mAppContext, conversationConfig);
                WeakReference<Activity> weakReference = this.mActivity;
                if (weakReference != null && weakReference.get() != null) {
                    this.mActivity.get().startActivity(showSupportIntent);
                } else {
                    this.mAppContext.startActivity(IntentValues.wrapForApplicationContext(showSupportIntent));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void showAllFAQSections(FaqConfig faqConfig) {
        try {
            if (isInitStillInProgress()) {
                return;
            }
            StatisticHelper.whenAllFAQSectionsVisible(false);
            this.mInitPresenter.updateConversationFields(faqConfig.getConversationConfig());
            Intent showFAQIntent = IntentValues.getShowFAQIntent(this.mAppContext, faqConfig);
            WeakReference<Activity> weakReference = this.mActivity;
            if (weakReference != null && weakReference.get() != null) {
                this.mActivity.get().startActivity(showFAQIntent);
            } else {
                this.mAppContext.startActivity(IntentValues.wrapForApplicationContext(showFAQIntent));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void showFAQSection(String str, FaqConfig faqConfig) {
        try {
            if (isInitStillInProgress()) {
                return;
            }
            this.mInitPresenter.updateConversationFields(faqConfig.getConversationConfig());
            Intent showFAQSectionIntent = IntentValues.getShowFAQSectionIntent(this.mAppContext, str, faqConfig);
            WeakReference<Activity> weakReference = this.mActivity;
            if (weakReference != null && weakReference.get() != null) {
                this.mActivity.get().startActivity(showFAQSectionIntent);
            } else {
                this.mAppContext.startActivity(IntentValues.wrapForApplicationContext(showFAQSectionIntent));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void showSingleFAQ(String str, FaqConfig faqConfig) {
        try {
            if (isInitStillInProgress()) {
                return;
            }
            this.mInitPresenter.updateConversationFields(faqConfig.getConversationConfig());
            Intent showSingleFAQIntent = IntentValues.getShowSingleFAQIntent(this.mAppContext, str, faqConfig);
            WeakReference<Activity> weakReference = this.mActivity;
            if (weakReference != null && weakReference.get() != null) {
                this.mActivity.get().startActivity(showSingleFAQIntent);
            } else {
                this.mAppContext.startActivity(IntentValues.wrapForApplicationContext(showSingleFAQIntent));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void showOperation(OperationConfig operationConfig) {
        try {
            if (!isInitStillInProgress() && !MqttConfig.getInstance().isConnected()) {
                this.mInitPresenter.updateConversationFields(operationConfig.getConversationConfig());
                Intent showOperateIntent = IntentValues.getShowOperateIntent(this.mAppContext, operationConfig);
                WeakReference<Activity> weakReference = this.mActivity;
                if (weakReference != null && weakReference.get() != null) {
                    this.mActivity.get().startActivity(showOperateIntent);
                } else {
                    this.mAppContext.startActivity(IntentValues.wrapForApplicationContext(showOperateIntent));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void showUrl(String str) {
        try {
            if (this.mAppContext != null && !TextUtils.isEmpty(str)) {
                Intent urlIntent = IntentValues.getUrlIntent(this.mAppContext, str);
                WeakReference<Activity> weakReference = this.mActivity;
                if (weakReference != null && weakReference.get() != null) {
                    this.mActivity.get().startActivity(urlIntent);
                } else {
                    this.mAppContext.startActivity(IntentValues.wrapForApplicationContext(urlIntent));
                }
            } else {
                TLog.e("AIHelp", "AIHelpSupport showUrl illegal argument");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void updateUserInfo(UserConfig userConfig) {
        try {
            if (isPresenterStillNull()) {
                return;
            }
            this.mInitPresenter.updateUserProfile(userConfig);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void setUploadLogPath(String str) {
        try {
            if (isPresenterStillNull()) {
                return;
            }
            this.mInitPresenter.setUploadLogPath(str);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void setNetworkCheckHostAddress(String str, OnNetworkCheckResultCallback onNetworkCheckResultCallback) {
        try {
            if (isPresenterStillNull()) {
                return;
            }
            this.mInitPresenter.setNetworkCheckHostAddress(str, onNetworkCheckResultCallback);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void setPushTokenAndPlatform(String str, PushPlatform pushPlatform) {
        try {
            if (!isPresenterStillNull() && pushPlatform != null) {
                this.mInitPresenter.postCrmPushTokenInfo(str, pushPlatform.getValue());
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void additionalSupportFor(PublishCountryOrRegion publishCountryOrRegion) {
        Const.countryOrRegion = publishCountryOrRegion;
    }

    void startUnreadMessageCountPolling(OnMessageCountArrivedCallback onMessageCountArrivedCallback) {
        try {
            if (isPresenterStillNull()) {
                return;
            }
            this.mInitPresenter.startUnreadMessagePolling(onMessageCountArrivedCallback);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void setOnSpecificFormSubmittedCallback(OnSpecificFormSubmittedCallback onSpecificFormSubmittedCallback) {
        try {
            if (isPresenterStillNull()) {
                return;
            }
            this.mInitPresenter.setOnSpecificFormSubmittedCallback(onSpecificFormSubmittedCallback);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void setOnAIHelpSessionOpenCallback(OnAIHelpSessionOpenCallback onAIHelpSessionOpenCallback) {
        try {
            if (isPresenterStillNull()) {
                return;
            }
            this.mInitPresenter.setOnAIHelpSessionOpenCallback(onAIHelpSessionOpenCallback);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void setOnAIHelpSessionCloseCallback(OnAIHelpSessionCloseCallback onAIHelpSessionCloseCallback) {
        try {
            if (isPresenterStillNull()) {
                return;
            }
            this.mInitPresenter.setOnAIHelpSessionCloseCallback(onAIHelpSessionCloseCallback);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void setOnAIHelpInitializedCallback(OnAIHelpInitializedCallback onAIHelpInitializedCallback) {
        try {
            InitPresenter initPresenter = this.mInitPresenter;
            if (initPresenter == null) {
                this.initListener = onAIHelpInitializedCallback;
            } else {
                initPresenter.loadUpListeners(onAIHelpInitializedCallback);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void setOnOperationUnreadChangedCallback(OnOperationUnreadChangedCallback onOperationUnreadChangedCallback) {
        try {
            if (isPresenterStillNull()) {
                return;
            }
            this.mInitPresenter.setOnOperationUnreadChangedCallback(onOperationUnreadChangedCallback);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void setOnSpecificUrlClickedCallback(OnSpecificUrlClickedCallback onSpecificUrlClickedCallback) {
        try {
            if (isPresenterStillNull()) {
                return;
            }
            this.mInitPresenter.setOnSpecificUrlClickedCallback(onSpecificUrlClickedCallback);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    void enableLogging(boolean z) {
        TLog.initLog(z);
    }

    void uninstall() {
        ElvaBotHelper.uninstall();
        LocalizeHelper.resetLocalizeData();
    }

    private boolean isInitStillInProgress() {
        if (!AIHelpContext.successfullyInit.get()) {
            Log.e("AIHelp", "AIHelp is during initialization process at this time, the API you called is not available, please try again later.");
            return true;
        }
        if (AppInfoUtil.isNetworkAvailable(this.mAppContext)) {
            return false;
        }
        ToastUtil.INSTANCE.makeRawToast(this.mAppContext, ResResolver.getString("aihelp_network_no_connect"), false);
        return true;
    }

    private boolean isPresenterStillNull() {
        try {
            if (this.mInitPresenter != null) {
                return false;
            }
            Log.e("AIHelp", "Please ensure AIHelpSupport#init is called at the very first place before you call any other API.");
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public static AIHelpCore getInstance() {
        return Holder.INSTANCE;
    }

    private AIHelpCore() {
    }

    private static class Holder {
        private static final AIHelpCore INSTANCE = new AIHelpCore();

        private Holder() {
        }
    }
}
