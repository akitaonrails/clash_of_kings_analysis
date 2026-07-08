package com.elex.chatservice.view;

import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.widget.EditText;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ChatRoomNameModifyActivity extends MyActionBarActivity {
    private boolean adjustSizeCompleted = false;
    private TextView btn_change_name;
    private EditText name_edit;

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    public void onCreate(Bundle bundle) {
        ChatServiceController.toggleFullScreen(false, true, this);
        super.onCreate(bundle);
        LayoutInflater layoutInflater = (LayoutInflater) getSystemService("layout_inflater");
        if (ConfigManager.getInstance().needRTL()) {
            layoutInflater.inflate(R.layout.chat_room_change_name_activity_ar, (ViewGroup) this.fragmentLayout, true);
        } else {
            layoutInflater.inflate(R.layout.chat_room_change_name_activity, (ViewGroup) this.fragmentLayout, true);
        }
        this.titleLabel.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_MODIFY_CHATROOM_NAME));
        showRightBtn(null);
        EditText editText = (EditText) findViewById(R.id.name_edit);
        this.name_edit = editText;
        editText.setText("");
        this.name_edit.requestFocus();
        this.name_edit.addTextChangedListener(new TextWatcher() { // from class: com.elex.chatservice.view.ChatRoomNameModifyActivity.1
            @Override // android.text.TextWatcher
            public void beforeTextChanged(CharSequence charSequence, int i, int i2, int i3) {
            }

            @Override // android.text.TextWatcher
            public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
            }

            @Override // android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                ChatRoomNameModifyActivity.this.refreshBtnEnable();
            }
        });
        TextView textView = (TextView) findViewById(R.id.btn_change_name);
        this.btn_change_name = textView;
        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_MODIFY_CHATROOM_NAME));
        this.btn_change_name.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatRoomNameModifyActivity.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (ECGUtils.customWebSocketEnable()) {
                    WebSocketManager.getInstance().roomGroupModifyName(UserManager.getInstance().getCurrentMail().opponentUid, ChatRoomNameModifyActivity.this.name_edit.getText().toString());
                } else {
                    JniController.getInstance().excuteJNIVoidMethod("modifyChatRoomName", new Object[]{UserManager.getInstance().getCurrentMail().opponentUid, ChatRoomNameModifyActivity.this.name_edit.getText().toString()});
                }
                ChatRoomNameModifyActivity.this.exitActivity();
            }
        });
        this.fragmentLayout.getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.ChatRoomNameModifyActivity.3
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                ChatRoomNameModifyActivity.this.adjustHeight();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshBtnEnable() {
        if (StringUtils.isNotEmpty(this.name_edit.getText().toString())) {
            setSendBtnEnable(this.btn_change_name, true);
        } else {
            setSendBtnEnable(this.btn_change_name, false);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void adjustHeight() {
        if (ConfigManager.getInstance().scaleFontandUI && !this.adjustSizeCompleted) {
            int iDip2px = (int) (((double) ScaleUtil.dip2px(this, 40.0f)) * ConfigManager.scaleRatio * getScreenCorrectionFactor());
            RelativeLayout.LayoutParams layoutParams = (RelativeLayout.LayoutParams) this.btn_change_name.getLayoutParams();
            layoutParams.height = iDip2px;
            this.btn_change_name.setLayoutParams(layoutParams);
            RelativeLayout.LayoutParams layoutParams2 = (RelativeLayout.LayoutParams) this.name_edit.getLayoutParams();
            layoutParams2.height = iDip2px;
            this.name_edit.setLayoutParams(layoutParams2);
            ScaleUtil.adjustTextSize(this.btn_change_name, ConfigManager.scaleRatio);
            this.name_edit.setTextSize(0, (int) (((double) this.name_edit.getTextSize()) * ConfigManager.scaleRatio));
            this.adjustSizeCompleted = true;
        }
    }
}
