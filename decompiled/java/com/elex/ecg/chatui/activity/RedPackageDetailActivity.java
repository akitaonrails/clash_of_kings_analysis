package com.elex.ecg.chatui.activity;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.View;
import android.widget.ImageView;
import android.widget.TextView;
import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.view.dialog.DialogHelper;
import com.elex.ecg.chatui.adapter.RedPackageDetailAdapter;
import com.elex.ecg.chatui.helper.RedPackageUIHelper;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.RedPackageProxyManager;
import com.elex.ecg.chatui.viewmodel.IRedPackageDetailView;
import com.elex.ecg.chatui.viewmodel.IRedPackageFriendView;
import com.elex.ecg.chatui.widget.AvatarView;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.functions.Consumer;
import io.reactivex.schedulers.Schedulers;
import java.util.List;
import skin.support.annotation.Skinable;

/* JADX INFO: loaded from: classes3.dex */
@Skinable
public class RedPackageDetailActivity extends BaseActivity {
    private static final String EXTRA_ANONYMOUS = "red_package_anonymous";
    private static final String EXTRA_ID = "red_package_id";
    private static final String EXTRA_STATUS = "red_package_status";
    private static final String TAG = "RedPackageInfoActivity";
    private RedPackageDetailAdapter mAdapter;
    private AvatarView mAvatarView;
    private IRedPackageDetailView mDetailView;
    private boolean mIsAnonymous;
    private LinearLayoutManager mManager;
    private TextView mNameView;
    private View mReceiveContainerView;
    private TextView mReceiveCountView;
    private ImageView mReceiveIconView;
    private TextView mReceiveStatusView;
    private TextView mReceiverTipView;
    private RecyclerView mRecyclerView;
    private String mRedPackageId;
    private int mRedPackageStatus;
    private TextView mStatusTipView;
    private TextView mTimeView;

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData(Bundle bundle) {
        if (bundle == null) {
            this.mRedPackageId = getIntent().getStringExtra(EXTRA_ID);
            this.mRedPackageStatus = getIntent().getIntExtra(EXTRA_STATUS, 0);
            this.mIsAnonymous = getIntent().getBooleanExtra(EXTRA_ANONYMOUS, false);
        } else {
            this.mRedPackageId = bundle.getString(EXTRA_ID);
            this.mRedPackageStatus = bundle.getInt(EXTRA_STATUS, 0);
            this.mIsAnonymous = getIntent().getBooleanExtra(EXTRA_ANONYMOUS, false);
        }
        if (TextUtils.isEmpty(this.mRedPackageId)) {
            finish();
        }
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void createView() {
        setContentView(R.layout.ecg_chatui_activity_red_package_detail);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initActionbarView() {
        super.initActionbarView();
        this.mActionbar.setTitle(LanguageManager.getLangKey(LanguageKey.KEY_RED_PACKAGE_DETAIL));
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initView() {
        initTitleView();
        initRecyclerView();
        initStatusTipView();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData() {
        SDKLog.d(TAG, "initData");
        this.mDisposable.add(RedPackageProxyManager.getInstance().getSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer<IRedPackageDetailView>() { // from class: com.elex.ecg.chatui.activity.RedPackageDetailActivity.1
            @Override // io.reactivex.functions.Consumer
            public void accept(IRedPackageDetailView iRedPackageDetailView) {
                SDKLog.d(RedPackageDetailActivity.TAG, "accept");
                if (iRedPackageDetailView == null || iRedPackageDetailView.getRedPackageDetail() == null) {
                    return;
                }
                SDKLog.d(RedPackageDetailActivity.TAG, "accept redPackageId:" + iRedPackageDetailView.getRedPackageDetail().getId());
                RedPackageDetailActivity.this.updateRedPackageDetailView(iRedPackageDetailView);
            }
        }));
        this.mDisposable.add(RedPackageProxyManager.getInstance().getStatusSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer<RedPackageProxyManager.RedPackageStatus>() { // from class: com.elex.ecg.chatui.activity.RedPackageDetailActivity.2
            @Override // io.reactivex.functions.Consumer
            public void accept(RedPackageProxyManager.RedPackageStatus redPackageStatus) {
                SDKLog.d(RedPackageDetailActivity.TAG, "accept");
                if (redPackageStatus == null || TextUtils.isEmpty(redPackageStatus.redPackageId)) {
                    return;
                }
                SDKLog.d(RedPackageDetailActivity.TAG, "accept redPackageId:" + redPackageStatus.redPackageId);
                if (RedPackageDetailActivity.this.mRedPackageStatus != redPackageStatus.status) {
                    RedPackageDetailActivity.this.mRedPackageStatus = redPackageStatus.status;
                    RedPackageDetailActivity.this.updateStatusTip();
                }
            }
        }));
    }

    @Override // android.app.Activity
    protected void onStart() {
        super.onStart();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity, android.app.Activity
    protected void onResume() {
        super.onResume();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity, android.app.Activity
    protected void onPause() {
        super.onPause();
        DialogHelper.hideTipDialog();
    }

    @Override // android.app.Activity
    protected void onStop() {
        super.onStop();
    }

    private void initTitleView() {
        this.mTimeView = (TextView) findViewById(R.id.ecg_chatui_chat_red_package_time);
        this.mAvatarView = (AvatarView) findViewById(R.id.ecg_chatui_avater_container);
        this.mNameView = (TextView) findViewById(R.id.ecg_chatui_chat_red_package_name);
        this.mReceiveContainerView = findViewById(R.id.ecg_chatui_chat_red_receive_container);
        this.mReceiveCountView = (TextView) findViewById(R.id.ecg_chatui_chat_red_receive_count);
        this.mReceiveIconView = (ImageView) findViewById(R.id.ecg_chatui_chat_red_receive_icon);
        this.mReceiverTipView = (TextView) findViewById(R.id.ecg_chatui_chat_red_package_receive_tip);
        this.mReceiveStatusView = (TextView) findViewById(R.id.ecg_chatui_chat_red_package_receive_status);
        this.mStatusTipView = (TextView) findViewById(R.id.ecg_chatui_chat_red_package_status_tip);
    }

    private void initRecyclerView() {
        RecyclerView recyclerView = (RecyclerView) findViewById(R.id.ecg_chatui_chat_red_package_detail_list);
        this.mRecyclerView = recyclerView;
        recyclerView.setHasFixedSize(true);
        LinearLayoutManager linearLayoutManager = new LinearLayoutManager(this);
        this.mManager = linearLayoutManager;
        this.mRecyclerView.setLayoutManager(linearLayoutManager);
        RedPackageDetailAdapter redPackageDetailAdapter = new RedPackageDetailAdapter();
        this.mAdapter = redPackageDetailAdapter;
        this.mRecyclerView.setAdapter(redPackageDetailAdapter);
        this.mRecyclerView.setItemAnimator(new DefaultItemAnimator());
        this.mAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.activity.RedPackageDetailActivity.3
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
            public void onItemClick(BaseQuickAdapter baseQuickAdapter, View view, int i) {
                SDKLog.d(RedPackageDetailActivity.TAG, "onItemClick position:" + i);
            }
        });
    }

    private void initStatusTipView() {
        TextView textView = (TextView) findViewById(R.id.ecg_chatui_chat_red_package_status_tip);
        this.mStatusTipView = textView;
        textView.setText(RedPackageUIHelper.getRedPackageTip(this.mRedPackageStatus));
        updateStatusTip();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateRedPackageDetailView(IRedPackageDetailView iRedPackageDetailView) {
        SDKLog.d(TAG, "updateRedPackageDetailView:" + iRedPackageDetailView);
        if (iRedPackageDetailView == this.mDetailView || !iRedPackageDetailView.isValid()) {
            return;
        }
        this.mDetailView = iRedPackageDetailView;
        updateTitleView(iRedPackageDetailView);
        updateRecyclerView(iRedPackageDetailView);
        updateStatusTipView(iRedPackageDetailView);
    }

    private void updateTitleView(IRedPackageDetailView iRedPackageDetailView) {
        IRedPackageFriendView sender = iRedPackageDetailView.getSender();
        if (sender != null) {
            this.mTimeView.setText(sender.getContent());
            if (!SwitchManager.isEnable(Constant.CHAT_ANONYMOUS_RED_PACKAGE) && this.mIsAnonymous) {
                this.mNameView.setText(LanguageManager.getLangKey(LanguageKeys.YOUR_ALLY));
                this.mAvatarView.setAvatarResource(com.elex.chatservice.R.drawable.g032);
            } else {
                this.mNameView.setText(sender.getTitle());
                sender.setAvatar(this.mAvatarView);
            }
        }
        if (iRedPackageDetailView.hasReceive()) {
            this.mReceiveContainerView.setVisibility(0);
            this.mReceiveCountView.setText(iRedPackageDetailView.getReceiveCount());
            this.mReceiveIconView.setImageDrawable(iRedPackageDetailView.getIconDrawable());
            String receiveTip = iRedPackageDetailView.getReceiveTip();
            if (TextUtils.isEmpty(receiveTip)) {
                this.mReceiverTipView.setVisibility(8);
            } else {
                this.mReceiverTipView.setVisibility(0);
                this.mReceiverTipView.setText(receiveTip);
            }
        } else {
            this.mReceiveContainerView.setVisibility(8);
        }
        this.mReceiveStatusView.setText(iRedPackageDetailView.getReceiveStatus());
    }

    private void updateRecyclerView(IRedPackageDetailView iRedPackageDetailView) {
        List<IRedPackageFriendView> receiverList = iRedPackageDetailView.getReceiverList();
        StringBuilder sb = new StringBuilder("size:");
        sb.append(receiverList == null ? 0 : receiverList.size());
        SDKLog.d(TAG, sb.toString());
        this.mAdapter.setNewData(receiverList);
    }

    private void updateStatusTipView(IRedPackageDetailView iRedPackageDetailView) {
        this.mStatusTipView.setText(iRedPackageDetailView.getStatusTip());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateStatusTip() {
        if (3 == this.mRedPackageStatus) {
            RedPackageUIHelper.showStatusTipDialog(this);
        }
    }

    public static void showActivity(Context context, String str, int i, boolean z) {
        try {
            if (!(context instanceof Activity)) {
                SDKLog.d(TAG, "showActivity not support.");
            } else {
                Activity activity = (Activity) context;
                Intent intent = new Intent(activity, (Class<?>) RedPackageDetailActivity.class);
                intent.putExtra(EXTRA_ID, str);
                intent.putExtra(EXTRA_STATUS, i);
                intent.putExtra(EXTRA_ANONYMOUS, z);
                activity.startActivity(intent);
                activity.overridePendingTransition(com.elex.chatservice.R.anim.in_from_right, com.elex.chatservice.R.anim.out_to_left);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "showActivity", e);
        }
    }
}
