package com.elex.ecg.chatui.activity;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.ecg.chatui.data.model.impl.conversation.AllianceSystemConversation;
import com.elex.ecg.chatui.data.model.impl.conversation.CountrySystemConversation;
import com.elex.ecg.chatui.helper.GameAction;
import com.elex.ecg.chatui.manager.ConversationManager;
import com.elex.ecg.chatui.manager.PermissionManager;
import com.elex.ecg.chatui.skin.SkinManager;
import com.elex.ecg.chatui.viewmodel.IConversationListView;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.widget.Actionbar;
import io.reactivex.SingleObserver;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.CompositeDisposable;
import io.reactivex.disposables.Disposable;
import io.reactivex.schedulers.Schedulers;
import pub.devrel.easypermissions.EasyPermissions;
import skin.support.annotation.Skinable;

/* JADX INFO: loaded from: classes3.dex */
@Skinable
public abstract class BaseActivity extends Activity {
    private static final String TAG = "BaseActivity";
    protected Actionbar mActionbar;
    protected CompositeDisposable mDisposable;

    protected abstract void createView();

    protected abstract void initData();

    protected abstract void initData(Bundle bundle);

    protected abstract void initView();

    protected void onChoice(boolean z) {
    }

    protected void onDetail() {
    }

    @Override // android.app.Activity
    protected void onCreate(Bundle bundle) {
        SDKLog.d(TAG, "onCreate");
        SkinManager.checkInit(getApplicationContext());
        super.onCreate(bundle);
        createView();
        getWindow().getDecorView().setLayoutDirection(0);
        init(bundle);
    }

    @Override // android.app.Activity
    protected void onNewIntent(Intent intent) {
        SDKLog.d(TAG, "onNewIntent");
        super.onNewIntent(intent);
        setIntent(intent);
        init(null);
    }

    private void init(Bundle bundle) {
        initData(bundle);
        initActionbarView();
        initView();
    }

    @Override // android.app.Activity
    protected void onResume() {
        SDKLog.d(TAG, "onResume");
        ChatServiceController.setCurrentActivity(this);
        ServiceInterface.pushActivity(this);
        super.onResume();
        initDisposable();
        initData();
    }

    @Override // android.app.Activity
    protected void onPause() {
        super.onPause();
        clearDisposable();
    }

    @Override // android.app.Activity
    public void finish() {
        exitActivity();
        super.finish();
        overridePendingTransition(R.anim.in_from_left, R.anim.out_to_right);
    }

    @Override // android.app.Activity
    protected void onDestroy() {
        exitActivity();
        super.onDestroy();
    }

    private void exitActivity() {
        if (SwitchManager.isDisable(Constant.CHAT_ACTIVITY_EXIT_OPT)) {
            return;
        }
        ServiceInterface.popActivity(this);
        if (ServiceInterface.getNativeActivityCount() == 0) {
            ChatServiceController.isReturningToGame = true;
        } else {
            ChatServiceController.isNativeOpenning = true;
        }
    }

    @Override // android.app.Activity
    public void onRequestPermissionsResult(int i, String[] strArr, int[] iArr) {
        super.onRequestPermissionsResult(i, strArr, iArr);
        EasyPermissions.onRequestPermissionsResult(i, strArr, iArr, PermissionManager.getInstance());
    }

    protected void onBack() {
        finish();
    }

    protected void onClose() {
        GameAction.showGameActivity(this, false);
    }

    protected void onCountryNotice() {
        ConversationManager.getInstance().querySingleCustomConversationList().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IConversationListView>() { // from class: com.elex.ecg.chatui.activity.BaseActivity.1
            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
            }

            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                BaseActivity.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IConversationListView iConversationListView) {
                for (IConversationView iConversationView : iConversationListView.getConversions()) {
                    if (iConversationView.getConversation() instanceof CountrySystemConversation) {
                        ChatActivity.showActivity(this, iConversationView.getConversation());
                    }
                }
            }
        });
    }

    protected void onAllianceNotice() {
        ConversationManager.getInstance().querySingleCustomConversationList().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IConversationListView>() { // from class: com.elex.ecg.chatui.activity.BaseActivity.2
            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
            }

            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                BaseActivity.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IConversationListView iConversationListView) {
                for (IConversationView iConversationView : iConversationListView.getConversions()) {
                    if (iConversationView.getConversation() instanceof AllianceSystemConversation) {
                        ChatActivity.showActivity(this, iConversationView.getConversation());
                    }
                }
            }
        });
    }

    protected void initActionbarView() {
        Actionbar actionbar = (Actionbar) findViewById(com.elex.ecg.chatui.lib.R.id.ecg_chatui_actionbar);
        this.mActionbar = actionbar;
        actionbar.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.activity.BaseActivity.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (view.getId() == com.elex.ecg.chatui.lib.R.id.ecg_chatui_actionbar_detail) {
                    BaseActivity.this.onDetail();
                    return;
                }
                if (view.getId() == com.elex.ecg.chatui.lib.R.id.ecg_chatui_actionbar_back) {
                    BaseActivity.this.onBack();
                    return;
                }
                if (view.getId() == com.elex.ecg.chatui.lib.R.id.ecg_chatui_actionbar_close) {
                    BaseActivity.this.onClose();
                    return;
                }
                if (view.getId() == com.elex.ecg.chatui.lib.R.id.ecg_chatui_actionbar_choice) {
                    BaseActivity baseActivity = BaseActivity.this;
                    baseActivity.onChoice(baseActivity.mActionbar.isChoiceChecked());
                } else if (view.getId() == com.elex.ecg.chatui.lib.R.id.ecg_chatui_actionbar_country_notice) {
                    BaseActivity.this.onCountryNotice();
                } else if (view.getId() == com.elex.ecg.chatui.lib.R.id.ecg_chatui_actionbar_alliance_notice) {
                    BaseActivity.this.onAllianceNotice();
                }
            }
        });
    }

    private void initDisposable() {
        clearDisposable();
        this.mDisposable = new CompositeDisposable();
    }

    protected void setActionbar(CharSequence charSequence) {
        Actionbar actionbar = this.mActionbar;
        if (actionbar != null) {
            actionbar.setTitle(charSequence);
        }
    }

    private void clearDisposable() {
        CompositeDisposable compositeDisposable = this.mDisposable;
        if (compositeDisposable == null || compositeDisposable.isDisposed()) {
            return;
        }
        this.mDisposable.dispose();
    }
}
