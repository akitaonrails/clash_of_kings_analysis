package com.elex.ecg.chatui.activity;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.graphics.drawable.ColorDrawable;
import android.os.Bundle;
import android.text.Editable;
import android.text.TextUtils;
import android.text.TextWatcher;
import android.view.View;
import android.widget.AdapterView;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.ListPopupWindow;
import android.widget.TextView;
import com.elex.chatservice.chatui.dialog.CustomDialog;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.RedPackageManager;
import com.elex.chatservice.chatui.mamager.model.RedPackagePayItem;
import com.elex.chatservice.chatui.mamager.model.RedPackagePayItemResult;
import com.elex.chatservice.dot.RedPackageDot;
import com.elex.ecg.chatui.adapter.RedPackagePayItemAdapter;
import com.elex.ecg.chatui.helper.GameAction;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class RedPackageInfoActivity extends BaseActivity {
    private static final String ID = "conversation_id";
    private static final String TAG = "RedPackageInfoActivity";
    private static final String TYPE = "conversation_type";
    private String mConversationId;
    private int mConversationType;
    private EditText mCountContent;
    private TextView mCountTip;
    private TextView mCountTitle;
    private TextView mCurrentCountContent;
    private TextView mCurrentCountTitle;
    private int mCurrentPosition = 0;
    private CustomDialog mDialog;
    private ListPopupWindow mItemPopup;
    private EditText mMessageContent;
    private TextView mMessageConversationTip;
    private TextView mMessageTip;
    private TextView mMessageTitle;
    private TextView mPayContentView;
    private List<RedPackagePayItem> mPayItems;
    private ImageView mPaySwitchView;
    private TextView mPayTipContentView;
    private FrameLayout mPayView;

    private static int getRedPackageType(int i) {
        if (1 == i) {
            return 0;
        }
        return 2 == i ? 1 : -1;
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData(Bundle bundle) {
        if (bundle == null) {
            this.mConversationId = getIntent().getStringExtra("conversation_id");
            this.mConversationType = getIntent().getIntExtra("conversation_type", 0);
        } else {
            this.mConversationId = bundle.getString("conversation_id");
            this.mConversationType = bundle.getInt("conversation_type");
        }
        if (TextUtils.isEmpty(this.mConversationId)) {
            finish();
        }
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void createView() {
        setContentView(R.layout.ecg_chatui_activity_red_package_info);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initActionbarView() {
        super.initActionbarView();
        this.mActionbar.setTitle(LanguageManager.getLangKey(LanguageKey.KEY_SEND_RED_PACKAGE));
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initView() {
        initCountView();
        initMessageView();
        initPayView();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData() {
        RedPackageManager.getInstance().getRedEnvelopePayData(new RedPackageManager.OnRedPackagePayDataListener() { // from class: com.elex.ecg.chatui.activity.RedPackageInfoActivity.1
            @Override // com.elex.chatservice.chatui.mamager.RedPackageManager.OnRedPackagePayDataListener
            public void onQueryResult(List<RedPackagePayItem> list, int i) {
                RedPackageInfoActivity.this.mPayItems = list;
                RedPackageInfoActivity.this.updatePayView(i, false);
            }
        });
    }

    @Override // android.app.Activity
    protected void onStart() {
        super.onStart();
        RedPackageManager.getInstance().addRedPackagePayListener(new RedPackageManager.OnRedPackagePayListener() { // from class: com.elex.ecg.chatui.activity.RedPackageInfoActivity.2
            @Override // com.elex.chatservice.chatui.mamager.RedPackageManager.OnRedPackagePayListener
            public void onPayResult(RedPackagePayItemResult redPackagePayItemResult) {
                RedPackageInfoActivity.this.onPayResultOnUI(redPackagePayItemResult);
            }
        });
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity, android.app.Activity
    protected void onResume() {
        super.onResume();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity, android.app.Activity
    protected void onPause() {
        super.onPause();
        hideItemWindow();
        hideDialog();
    }

    @Override // android.app.Activity
    protected void onStop() {
        super.onStop();
        RedPackageManager.getInstance().removeRedPackagePayListener();
    }

    private void initCountView() {
        this.mCountTitle = (TextView) findViewById(R.id.red_package_count_title);
        this.mCountContent = (EditText) findViewById(R.id.red_package_count_content);
        this.mCountTip = (TextView) findViewById(R.id.red_package_count_tip);
        this.mCountTitle.setText(LanguageManager.getLangKey(LanguageKey.KEY_RED_PACKAGE_COUNT));
        this.mCountContent.setHint(LanguageManager.getLangKey(LanguageKey.KEY_RED_PACKAGE_COUNT_TIP, RedPackageManager.getInstance().getMinCount() + "", RedPackageManager.getInstance().getMaxCount() + ""));
        int previousInputCount = RedPackageManager.getInstance().getPreviousInputCount(this);
        if (RedPackageManager.getInstance().checkRedPackageSize(previousInputCount)) {
            String str = previousInputCount + "";
            this.mCountContent.setText(str);
            this.mCountContent.setSelection(str.length());
        }
        this.mCountContent.addTextChangedListener(new TextWatcher() { // from class: com.elex.ecg.chatui.activity.RedPackageInfoActivity.3
            @Override // android.text.TextWatcher
            public void beforeTextChanged(CharSequence charSequence, int i, int i2, int i3) {
            }

            @Override // android.text.TextWatcher
            public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
            }

            @Override // android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                int redPackageSize = RedPackageInfoActivity.this.getRedPackageSize();
                if (RedPackageManager.getInstance().checkRedPackageSize(redPackageSize)) {
                    RedPackageManager.getInstance().setInputCount(RedPackageInfoActivity.this, redPackageSize);
                }
            }
        });
        this.mCountTip.setText(LanguageManager.getLangKey(LanguageKey.KEY_RED_PACKAGE_COUNT_RANDOM));
    }

    private void initMessageView() {
        String langKey;
        this.mMessageTitle = (TextView) findViewById(R.id.red_package_message_title);
        this.mMessageContent = (EditText) findViewById(R.id.red_package_message_content);
        this.mMessageConversationTip = (TextView) findViewById(R.id.red_package_message_conversation_tip);
        this.mMessageTip = (TextView) findViewById(R.id.red_package_message_tip);
        this.mMessageTitle.setText(LanguageManager.getLangKey("160252"));
        this.mMessageContent.setHint(LanguageManager.getLangKey(LanguageKey.KEY_RED_PACKAGE_MESSAGE_HINT));
        TextView textView = this.mMessageConversationTip;
        StringBuilder sb = new StringBuilder();
        sb.append(LanguageManager.getLangKey(LanguageKey.KEY_RED_PACKAGE_MESSAGE_CURRENT_CONVERSATION));
        if (1 == this.mConversationType) {
            langKey = LanguageManager.getLangKey(LanguageKey.KEY_RED_PACKAGE_MESSAGE_CURRENT_COUNTRY);
        } else {
            langKey = LanguageManager.getLangKey(LanguageKey.KEY_RED_PACKAGE_MESSAGE_CURRENT_ALLIANCE);
        }
        sb.append(langKey);
        textView.setText(sb.toString());
        this.mMessageTip.setText(LanguageManager.getLangKey(LanguageKey.KEY_RED_PACKAGE_MESSAGE_TIP, RedPackageManager.getInstance().getExpireTime() + ""));
    }

    private void initPayView() {
        this.mCurrentCountTitle = (TextView) findViewById(R.id.red_package_current_count_title);
        this.mCurrentCountContent = (TextView) findViewById(R.id.red_package_current_count_content);
        this.mPayTipContentView = (TextView) findViewById(R.id.red_package_pay_button_tip_content);
        this.mPayView = (FrameLayout) findViewById(R.id.red_package_pay_button_container);
        this.mPayContentView = (TextView) findViewById(R.id.red_package_pay_button_content);
        this.mPaySwitchView = (ImageView) findViewById(R.id.red_package_pay_switch);
        this.mCurrentCountTitle.setText(LanguageManager.getLangKey(LanguageKey.KEY_RED_PACKAGE_CURRENT_COUNT));
        this.mPayView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.activity.RedPackageInfoActivity.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                RedPackageInfoActivity.this.payRedPackage();
            }
        });
        this.mPaySwitchView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.activity.RedPackageInfoActivity.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                RedPackageInfoActivity.this.showItemWindow();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updatePayView(int i, boolean z) {
        List<RedPackagePayItem> list = this.mPayItems;
        if (list == null || list.isEmpty() || i < 0 || i >= this.mPayItems.size()) {
            return;
        }
        this.mCurrentPosition = i;
        RedPackagePayItem redPackagePayItem = this.mPayItems.get(i);
        if (z) {
            RedPackageDot.selectRedEnvelopeGift(redPackagePayItem);
        }
        this.mCurrentCountContent.setText(redPackagePayItem.getPacketGold() + "");
        this.mPayTipContentView.setText(redPackagePayItem.getGoldDollar() + "");
        this.mPayContentView.setText(redPackagePayItem.getPrice());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showItemWindow() {
        if (this.mItemPopup == null) {
            ListPopupWindow listPopupWindow = new ListPopupWindow(this);
            this.mItemPopup = listPopupWindow;
            listPopupWindow.setAnchorView(this.mPaySwitchView);
            this.mItemPopup.setBackgroundDrawable(new ColorDrawable());
            this.mItemPopup.setAdapter(new RedPackagePayItemAdapter(this, this.mPayItems));
            this.mItemPopup.setOnItemClickListener(new AdapterView.OnItemClickListener() { // from class: com.elex.ecg.chatui.activity.RedPackageInfoActivity.6
                @Override // android.widget.AdapterView.OnItemClickListener
                public void onItemClick(AdapterView<?> adapterView, View view, int i, long j) {
                    RedPackageInfoActivity.this.updatePayView(i, true);
                    RedPackageInfoActivity.this.hideItemWindow();
                }
            });
        }
        this.mItemPopup.show();
        RedPackageDot.clickRedEnvelopeGift();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void hideItemWindow() {
        ListPopupWindow listPopupWindow = this.mItemPopup;
        if (listPopupWindow != null) {
            listPopupWindow.dismiss();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void payRedPackage() {
        int redPackageSize = getRedPackageSize();
        if (RedPackageManager.getInstance().checkRedPackageSize(redPackageSize)) {
            String strTrim = this.mMessageContent.getText() != null ? this.mMessageContent.getText().toString().trim() : null;
            boolean zCallPayment = RedPackageManager.getInstance().callPayment(getChoicePayItem(), getRedPackageType(this.mConversationType), redPackageSize, TextUtils.isEmpty(strTrim) ? "" : strTrim);
            SDKLog.d(TAG, "callPayment result:" + zCallPayment);
            if (zCallPayment) {
                GameAction.showGameActivity(this, false);
                return;
            }
            return;
        }
        showDialog(LanguageManager.getLangKey(LanguageKey.KEY_RED_PACKAGE_INPUT_COUNT_TIP), LanguageManager.getLangKey(LanguageKey.KEY_RED_PACKAGE_COUNT_TIP, RedPackageManager.getInstance().getMinCount() + "", RedPackageManager.getInstance().getMaxCount() + ""), false, false);
        this.mCountContent.setText((CharSequence) null);
    }

    private RedPackagePayItem getChoicePayItem() {
        try {
            int i = this.mCurrentPosition;
            if (i >= 0 && i < this.mPayItems.size()) {
                return this.mPayItems.get(this.mCurrentPosition);
            }
            return this.mPayItems.get(0);
        } catch (Exception unused) {
            return null;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public int getRedPackageSize() {
        if (this.mCountContent.getText() == null) {
            return 0;
        }
        try {
            return Integer.parseInt(this.mCountContent.getText().toString());
        } catch (Exception unused) {
            return 0;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onPayResultOnUI(RedPackagePayItemResult redPackagePayItemResult) {
        String errorMsg;
        boolean z = redPackagePayItemResult != null && redPackagePayItemResult.getStatus() == 0;
        if (z) {
            errorMsg = LanguageManager.getLangKey(LanguageKey.KEY_E100076);
        } else {
            errorMsg = redPackagePayItemResult.getErrorMsg();
        }
        showDialog(errorMsg, null, true, z);
    }

    private void showDialog(String str, String str2, final boolean z, final boolean z2) {
        if (isFinishing()) {
            return;
        }
        if (this.mDialog == null) {
            CustomDialog customDialog = new CustomDialog(this);
            this.mDialog = customDialog;
            customDialog.setCancelable(false);
        }
        this.mDialog.show();
        this.mDialog.setTitle(str, str2);
        this.mDialog.setLeftButton(false);
        this.mDialog.setRightButton(LanguageManager.getLangKey("confirm"), true, new View.OnClickListener() { // from class: com.elex.ecg.chatui.activity.RedPackageInfoActivity.7
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SDKLog.d(RedPackageInfoActivity.TAG, "right click");
                if (z && z2) {
                    RedPackageInfoActivity.this.finish();
                }
            }
        });
    }

    private void hideDialog() {
        CustomDialog customDialog;
        if (isFinishing() || (customDialog = this.mDialog) == null) {
            return;
        }
        customDialog.dismiss();
    }

    public static void showActivity(Context context, String str, int i) {
        try {
            SDKLog.d(TAG, "showActivity conversationId:" + str + ", conversationType:" + i);
            if (context instanceof Activity) {
                Activity activity = (Activity) context;
                Intent intent = new Intent(activity, (Class<?>) RedPackageInfoActivity.class);
                intent.putExtra("conversation_id", str);
                intent.putExtra("conversation_type", i);
                activity.startActivity(intent);
                activity.overridePendingTransition(com.elex.chatservice.R.anim.in_from_right, com.elex.chatservice.R.anim.out_to_left);
            } else {
                SDKLog.d(TAG, "showActivity not support.");
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "showActivity", e);
        }
    }
}
