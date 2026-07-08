package com.elex.ecg.chatui.developer;

import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.CompoundButton;
import android.widget.EditText;
import android.widget.Switch;
import android.widget.TextView;
import android.widget.Toast;
import com.elex.chatservice.admob.AdMobApi;
import com.elex.chatservice.admob.AdMobManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.net.URLManager;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.ecg.chatui.activity.BaseActivity;
import com.elex.ecg.chatui.lib.R;
import java.util.Arrays;

/* JADX INFO: loaded from: classes3.dex */
public class DeveloperActivity extends BaseActivity {
    private static final String ADMOB_UNIT_ID = "ca-app-pub-5283667753012376/3673006840";
    private static final String TAG = "DeveloperActivity";
    private Button mAdsInitButton;
    private Button mAdsPlayButton;
    private EditText mAdsUnitIdView;
    private TextView mAliSwitchTv;
    private TextView mAllConfigUrlTv;
    private Switch mChatSwitch;
    private TextView mCurrentUrlTv;
    private Button mLogButton;
    private EditText mLogLevel;
    private TextView mWebSocketUrlTv;

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData(Bundle bundle) {
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        if (SwitchManager.isDisable(Constant.CHAT_DEVELOPER_SWITCH_AD)) {
            finish();
        }
        super.onCreate(bundle);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void createView() {
        setContentView(R.layout.ecg_chatui_activity_developer);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initView() {
        this.mActionbar.setTitle("开发者模式");
        this.mAdsInitButton = (Button) findViewById(R.id.ecg_chatui_ads_init);
        this.mAdsUnitIdView = (EditText) findViewById(R.id.ecg_chatui_ads_unit_id);
        this.mAdsPlayButton = (Button) findViewById(R.id.ecg_chatui_ads_play);
        this.mChatSwitch = (Switch) findViewById(R.id.ecg_chatui_new_chat_switch);
        this.mLogLevel = (EditText) findViewById(R.id.ecg_chatui_new_chat_log_level);
        this.mLogButton = (Button) findViewById(R.id.ecg_chatui_new_chat_log_level_button);
        this.mAliSwitchTv = (TextView) findViewById(R.id.ecg_chatui_current_ali_switch);
        this.mCurrentUrlTv = (TextView) findViewById(R.id.ecg_chatui_current_config_url);
        this.mWebSocketUrlTv = (TextView) findViewById(R.id.ecg_chatui_current_websocket_url);
        this.mAllConfigUrlTv = (TextView) findViewById(R.id.ecg_chatui_current_all_url);
        this.mChatSwitch.setChecked(SwitchManager.isEnable(Constant.CHAT_UI_ANDROID_V1));
        this.mChatSwitch.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.ecg.chatui.developer.DeveloperActivity.1
            @Override // android.widget.CompoundButton.OnCheckedChangeListener
            public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                SwitchManager.setNativeSwitch(Constant.CHAT_UI_ANDROID_V1, z);
            }
        });
        this.mLogLevel.setText(SDKLog.getLevel() + "");
        this.mLogButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.developer.DeveloperActivity.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SDKLog.setLevel(DeveloperActivity.this.parseLogLevel());
            }
        });
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData() {
        this.mAdsUnitIdView.setText(ADMOB_UNIT_ID);
        this.mAdsInitButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.developer.DeveloperActivity.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                AdMobManager.getInstance().initAdMob(DeveloperActivity.this.mAdsUnitIdView.getText().toString());
            }
        });
        this.mAdsPlayButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.developer.DeveloperActivity.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (AdMobManager.getInstance().isCanShowAdMob()) {
                    AdMobManager adMobManager = AdMobManager.getInstance();
                    DeveloperActivity developerActivity = DeveloperActivity.this;
                    adMobManager.showAdMob(developerActivity, developerActivity.mAdsUnitIdView.getText().toString(), new AdMobApi.OnPlayListener() { // from class: com.elex.ecg.chatui.developer.DeveloperActivity.4.1
                        @Override // com.elex.chatservice.admob.AdMobApi.OnPlayListener
                        public void onPlayResult(String str, boolean z, int i) {
                            if (z) {
                                Toast.makeText(DeveloperActivity.this, "广告播放成功", 0).show();
                            } else {
                                Toast.makeText(DeveloperActivity.this, "广告播放失败", 0).show();
                            }
                        }
                    });
                    return;
                }
                Toast.makeText(DeveloperActivity.this, "广告播放无法加载", 0).show();
            }
        });
        this.mAliSwitchTv.setText(SwitchManager.isEnable(Constant.ECG_CHAT_GOOGLE_TO_ALI) ? "开启" : "关闭");
        this.mCurrentUrlTv.setText(String.valueOf(URLManager.getInstance().getCurrentUrlIndex()));
        this.mWebSocketUrlTv.setText(WebSocketManager.getInstance().getCurrentServerInfo());
        this.mAllConfigUrlTv.setText(Arrays.toString(URLManager.getInstance().getURLS()));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public int parseLogLevel() {
        try {
            return Integer.parseInt(this.mLogLevel.getText().toString());
        } catch (Exception unused) {
            return 3;
        }
    }
}
