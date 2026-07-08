package com.elex.chatservice.view;

import android.app.Activity;
import android.os.Bundle;
import android.text.method.ScrollingMovementMethod;
import android.util.Log;
import android.view.View;
import android.view.inputmethod.InputMethodManager;
import android.widget.Button;
import android.widget.EditText;
import android.widget.RadioGroup;
import android.widget.TextView;
import com.elex.chatservice.R;
import java.util.Random;

/* JADX INFO: loaded from: classes3.dex */
public class MsgActivity extends Activity {
    private static final int ACTION_CLICK_SENDER = 100;
    private static final int ACTION_CLICK_SENDER_ROOM = 101;
    private static final int ACTION_CLICk_SENDER_GROUP = 102;
    public static final int BODY_TYPE_AUDIO = 2;
    public static final int BODY_TYPE_CUSTOM = 0;
    public static final int BODY_TYPE_TEXT = 1;
    public static final int CHANNEL_GROUP = 3;
    public static final int CHANNEL_ROOM = 2;
    public static final int CHANNEL_USER = 1;
    public static final String CORE_PROCESS_NAME = "com.mi.msg";
    public static final int appId = 100000000;
    public static final String b2Token7 = "9Yig8vishKukzmals9QCqy7VCMJw3xMbRvmWGB5KmVU=";
    public static final String b2Token8 = "ZmvAzDjNsF+OfPlAMdzBmydfLiFg/lO0hvGrtWQgLFs=";
    public static final String gGid = "androidTestGroup";
    public static final String gRid = "androidTestRoom";
    public static final String gUid7 = "android_test_guid7";
    public static final String gUid8 = "android_test_guid8";
    public static final String pId = "1";
    public static final String pubKey = "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDH6Tvnsh5NM6WBzRqkHS5pyijmQ/W5LaL41CS7UGFNZlsl7/dke9Rt8tErcjzydbQ+fbXMD8dw36yIV64Q7CSkWr/qmy69/wBuijWWX4evFe557y5xm8GjhAPu4Yjz8TidqbI2H2EzSEjFltmSx2gpxEts//ifjLcMKhR43HSIKwIDAQAB";
    private String TAG = "MsgActivity";
    private int TIME_OUT;
    private String currentUser;
    View.OnClickListener mAudioListener;
    private EditText mEditText;
    private long mLocalLength;
    private String mLocalPath;
    private View.OnClickListener mOnclickListener;
    private Button mPlay;
    private TextView mPushTextView;
    private Button mRecord;
    private Button mSendAudio;
    private Button mSendGroupButton;
    private Button mSendRoomButton;
    private Button mSenderButton;
    private Button mStopRecord;
    private long mUrlLength;
    private String mUrlPath;
    private int msgId;
    Random rand;
    int randNum;
    private String targetUser;

    public MsgActivity() {
        Random random = new Random();
        this.rand = random;
        int iNextInt = random.nextInt(3);
        this.randNum = iNextInt;
        this.msgId = iNextInt * 10000;
        this.TIME_OUT = 3000;
        this.mAudioListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.MsgActivity.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (view.getId() == R.id.record_audio || view.getId() == R.id.stop_record || view.getId() == R.id.play) {
                    return;
                }
                view.getId();
                int i = R.id.send_audio;
            }
        };
        this.mOnclickListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.MsgActivity.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (view != null) {
                    switch (Integer.valueOf(String.valueOf(view.getTag())).intValue()) {
                        case 100:
                            EditText unused = MsgActivity.this.mEditText;
                            break;
                        case 101:
                            EditText unused2 = MsgActivity.this.mEditText;
                            break;
                        case 102:
                            EditText unused3 = MsgActivity.this.mEditText;
                            break;
                    }
                }
            }
        };
    }

    @Override // android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.activity_msg);
        this.mEditText = (EditText) findViewById(R.id.enter_noti);
        this.mSenderButton = (Button) findViewById(R.id.send);
        TextView textView = (TextView) findViewById(R.id.pushTextView);
        this.mPushTextView = textView;
        textView.setMovementMethod(ScrollingMovementMethod.getInstance());
        this.mSenderButton.setOnClickListener(this.mOnclickListener);
        this.mSenderButton.setTag(100);
        this.mSendRoomButton = (Button) findViewById(R.id.send_room);
        this.mSendGroupButton = (Button) findViewById(R.id.send_group);
        this.mSendRoomButton.setOnClickListener(this.mOnclickListener);
        this.mSendGroupButton.setOnClickListener(this.mOnclickListener);
        this.mSendRoomButton.setTag(101);
        this.mSendGroupButton.setTag(102);
        this.currentUser = gUid7;
        ((TextView) findViewById(R.id.msg_current_user)).setText("当前用户: " + this.currentUser);
        initAudioComp();
        this.mEditText.clearFocus();
        ((InputMethodManager) getSystemService("input_method")).hideSoftInputFromWindow(this.mEditText.getWindowToken(), 0);
        RadioGroup radioGroup = (RadioGroup) findViewById(R.id.choose_user_group);
        this.targetUser = getTargetUser(radioGroup.getCheckedRadioButtonId());
        Log.d(this.TAG, "targetUser is " + this.targetUser);
        radioGroup.setOnCheckedChangeListener(new RadioGroup.OnCheckedChangeListener() { // from class: com.elex.chatservice.view.MsgActivity.3
            @Override // android.widget.RadioGroup.OnCheckedChangeListener
            public void onCheckedChanged(RadioGroup radioGroup2, int i) {
                MsgActivity msgActivity = MsgActivity.this;
                msgActivity.targetUser = msgActivity.getTargetUser(i);
                Log.d(MsgActivity.this.TAG, "onCheckedChanged targetUser is " + MsgActivity.this.targetUser);
            }
        });
    }

    @Override // android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
    }

    private void initAudioComp() {
        Button button = (Button) findViewById(R.id.send_audio);
        this.mSendAudio = button;
        button.setOnClickListener(this.mAudioListener);
        Button button2 = (Button) findViewById(R.id.record_audio);
        this.mRecord = button2;
        button2.setOnClickListener(this.mAudioListener);
        Button button3 = (Button) findViewById(R.id.stop_record);
        this.mStopRecord = button3;
        button3.setOnClickListener(this.mAudioListener);
        Button button4 = (Button) findViewById(R.id.play);
        this.mPlay = button4;
        button4.setOnClickListener(this.mAudioListener);
    }

    private void updateTvShow(final String str) {
        runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.MsgActivity.4
            @Override // java.lang.Runnable
            public void run() {
                MsgActivity.this.mPushTextView.append(str + "\n");
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public String getTargetUser(int i) {
        return gUid7;
    }
}
