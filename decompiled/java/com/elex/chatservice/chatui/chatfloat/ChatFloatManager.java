package com.elex.chatservice.chatui.chatfloat;

import android.app.Activity;
import android.app.Fragment;
import android.app.FragmentTransaction;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.Message;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.helper.LordShowdownHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.ndk.ECGNativeJniWrapper;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes.dex */
public class ChatFloatManager {
    private static final int DEFAULT_HEIGHT = 276;
    private static final int DEFAULT_WIDTH = 456;
    private static final String TAG = "ChatFloatManager";
    private static final int WHAT_DESTROY_FLOAT = 3;
    private static final int WHAT_HIDE_FLOAT = 2;
    private static final int WHAT_SHOW_FLOAT = 1;
    private Fragment mChatFloatFragment;
    private FrameLayout mChatFloatLayout;
    private volatile boolean mInit;
    private Handler mMainHandler;
    private volatile boolean mNotifyKTLatestMessageEnable;

    private static class Instance {
        public static final ChatFloatManager instance = new ChatFloatManager();

        private Instance() {
        }
    }

    public static ChatFloatManager getInstance() {
        return Instance.instance;
    }

    private ChatFloatManager() {
        this.mMainHandler = new Handler(Looper.getMainLooper()) { // from class: com.elex.chatservice.chatui.chatfloat.ChatFloatManager.1
            @Override // android.os.Handler
            public void handleMessage(Message message) {
                super.handleMessage(message);
                ChatFloatManager.this.handleMessageInner(message);
            }
        };
    }

    public void setNotifyKnightTeamLatestMessage(boolean z) {
        this.mNotifyKTLatestMessageEnable = z;
    }

    public void notifyKnightTeamLatestMessage(ChatChannel chatChannel, MsgItem msgItem) {
        String messageContent;
        if (chatChannel == null || msgItem == null) {
            return;
        }
        try {
            if (this.mNotifyKTLatestMessageEnable) {
                String nameStr = UserManager.getInstance().getNameStr(msgItem.uid);
                if (CommonMessageHelper.isCommonMessage(msgItem) || CommonMessageHelper.isGameShare(msgItem)) {
                    messageContent = CommonMessageHelper.getMessageContent(msgItem);
                } else if (msgItem.isVoiceMessage()) {
                    messageContent = "[" + LanguageManager.getLangByKey(LanguageKeys.TIP_AUDIO) + "]";
                } else {
                    messageContent = msgItem.isLordShowdownMessage() ? LordShowdownHelper.getContent(msgItem) : StringUtils.isNotEmpty(msgItem.translateMsg) ? msgItem.translateMsg : msgItem.msg;
                }
                SDKLog.d(TAG, "notifyKnightTeamLatestMessage channelType:" + chatChannel.channelType + ", channelID:" + chatChannel.channelID + ", userName:" + nameStr + ", content:" + messageContent);
                ECGNativeJniWrapper.notifyKnightTeamLatestMessage(chatChannel.channelType, chatChannel.channelID, nameStr, messageContent);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "notifyKnightTeamLatestMessage err:", e);
        }
    }

    public void showChatFloat(Activity activity) {
        Message messageObtainMessage = this.mMainHandler.obtainMessage(1);
        messageObtainMessage.obj = new Entry(activity);
        this.mMainHandler.sendMessage(messageObtainMessage);
    }

    public void showChatFloat(Activity activity, String str, float f, float f2, float f3, float f4) {
        Message messageObtainMessage = this.mMainHandler.obtainMessage(1);
        messageObtainMessage.obj = new Entry(activity, str, (int) f, (int) f2, (int) f3, (int) f4);
        this.mMainHandler.sendMessage(messageObtainMessage);
    }

    public void hideChatFloat(Activity activity) {
        Message messageObtainMessage = this.mMainHandler.obtainMessage(2);
        messageObtainMessage.obj = activity;
        this.mMainHandler.sendMessage(messageObtainMessage);
    }

    public void destroyChatFloat(Activity activity) {
        Message messageObtainMessage = this.mMainHandler.obtainMessage(3);
        messageObtainMessage.obj = activity;
        this.mMainHandler.sendMessage(messageObtainMessage);
    }

    public boolean isShow() {
        Fragment fragment = this.mChatFloatFragment;
        return (fragment == null || !fragment.isAdded() || this.mChatFloatFragment.isHidden()) ? false : true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void handleMessageInner(Message message) {
        int i = message.what;
        if (i == 1) {
            showChatFloatInner((Entry) message.obj);
        } else if (i == 2) {
            hideChatFloatInner((Activity) message.obj);
        } else {
            if (i != 3) {
                return;
            }
            destroyChatFloatInner((Activity) message.obj);
        }
    }

    private void showChatFloatInner(Entry entry) {
        if (checkActivity(entry.activity)) {
            checkInit(entry);
            showChatFloatFragment(entry);
        }
    }

    private void showChatFloatFragment(Entry entry) {
        try {
            this.mChatFloatFragment = newInstance(entry.teamId);
            FragmentTransaction fragmentTransactionBeginTransaction = entry.activity.getFragmentManager().beginTransaction();
            fragmentTransactionBeginTransaction.add(R.id.chat_float_layout, this.mChatFloatFragment);
            fragmentTransactionBeginTransaction.show(this.mChatFloatFragment);
            fragmentTransactionBeginTransaction.commit();
        } catch (Exception e) {
            SDKLog.e(TAG, "showChatFloatFragment err:", e);
        }
    }

    private Fragment newInstance(String str) {
        try {
            Fragment fragment = (Fragment) Class.forName("com.elex.ecg.chatui.fragment.ChatFloatFragment").newInstance();
            Bundle bundle = new Bundle();
            bundle.putString("conversation_id", str);
            bundle.putInt("conversation_type", 9);
            fragment.setArguments(bundle);
            return fragment;
        } catch (Exception e) {
            SDKLog.e(TAG, "newInstance err:", e);
            return null;
        }
    }

    private void hideChatFloatInner(Activity activity) {
        try {
            if (checkActivity(activity)) {
                Fragment fragment = this.mChatFloatFragment;
                if (fragment != null && fragment.isAdded()) {
                    FragmentTransaction fragmentTransactionBeginTransaction = activity.getFragmentManager().beginTransaction();
                    fragmentTransactionBeginTransaction.remove(this.mChatFloatFragment);
                    fragmentTransactionBeginTransaction.commit();
                    return;
                }
                SDKLog.d(TAG, "ChatFloatFragment is null or not add");
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "hideChatFloatInner err:", e);
        }
    }

    private void destroyChatFloatInner(Activity activity) {
        try {
            if (checkActivity(activity)) {
                this.mInit = false;
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "destroyChatFloatInner err:", e);
        }
    }

    private void removeFloatView() {
        FrameLayout frameLayout = this.mChatFloatLayout;
        if (frameLayout != null) {
            ViewGroup viewGroup = (ViewGroup) frameLayout.getParent();
            if (viewGroup != null) {
                viewGroup.removeView(this.mChatFloatLayout);
            }
            this.mChatFloatLayout = null;
        }
    }

    private void checkInit(Entry entry) {
        if (!this.mInit) {
            addFloatView(entry);
            this.mInit = true;
        } else {
            resizeFloatView(entry);
        }
    }

    private void addFloatView(Entry entry) {
        removeFloatView();
        FrameLayout frameLayout = (FrameLayout) entry.activity.findViewById(android.R.id.content);
        FrameLayout frameLayout2 = new FrameLayout(entry.activity);
        frameLayout2.setBackgroundColor(0);
        frameLayout.addView(frameLayout2, new FrameLayout.LayoutParams(-1, -1));
        this.mChatFloatLayout = new FrameLayout(entry.activity);
        FrameLayout.LayoutParams layoutParams = new FrameLayout.LayoutParams(entry.width, entry.height);
        layoutParams.gravity = 8388659;
        layoutParams.leftMargin = entry.x;
        layoutParams.topMargin = entry.y;
        this.mChatFloatLayout.setLayoutParams(layoutParams);
        this.mChatFloatLayout.setId(R.id.chat_float_layout);
        frameLayout2.addView(this.mChatFloatLayout);
    }

    private void resizeFloatView(Entry entry) {
        FrameLayout.LayoutParams layoutParams = (FrameLayout.LayoutParams) this.mChatFloatLayout.getLayoutParams();
        layoutParams.gravity = 8388659;
        layoutParams.width = entry.width;
        layoutParams.height = entry.height;
        layoutParams.leftMargin = entry.x;
        layoutParams.topMargin = entry.y;
        this.mChatFloatLayout.setLayoutParams(layoutParams);
    }

    private boolean checkActivity(Activity activity) {
        if (activity != null && !activity.isFinishing()) {
            return true;
        }
        SDKLog.e(TAG, "Activity is null or finish!");
        return false;
    }

    static class Entry {
        final Activity activity;
        final int height;
        final String teamId;
        final int width;
        final int x;
        final int y;

        Entry(Activity activity) {
            this(activity, "", 0, 0, ChatFloatManager.DEFAULT_WIDTH, ChatFloatManager.DEFAULT_HEIGHT);
        }

        Entry(Activity activity, String str, int i, int i2, int i3, int i4) {
            this.activity = activity;
            this.teamId = str;
            this.x = i;
            this.y = i2;
            this.width = i3;
            this.height = i4;
        }
    }
}
