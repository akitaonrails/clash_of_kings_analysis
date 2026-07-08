package com.elex.ecg.chatui.manager;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.view.MsgListActivity;
import com.elex.ecg.chatui.activity.BlockConversationActivity;
import com.elex.ecg.chatui.activity.ChatActivity;
import com.elex.ecg.chatui.activity.ChatFriendActivity;
import com.elex.ecg.chatui.activity.ChatMainActivity;
import com.elex.ecg.chatui.activity.GroupListActivity;
import com.elex.ecg.chatui.activity.ModConversationActivity;

/* JADX INFO: loaded from: classes3.dex */
public class ChatActivityManager {
    private static final int FLAG_FROM_BLOCK_LIST = 3;
    private static final int FLAG_FROM_CHAT_MAIN = 0;
    private static final int FLAG_FROM_EMAIL_LIST = 1;
    private static final int FLAG_FROM_FRIEND_LIST = 4;
    private static final int FLAG_FROM_GROUP_LIST = 5;
    private static final int FLAG_FROM_MOD_LIST = 2;
    private static final String TAG = "ChatActivityManager";

    public static void showChatActivity(Context context, String str, int i) {
        showChatActivity(context, str, i, isFromGame(context), getFlagFrom(context));
    }

    public static void showChatActivity(Context context, String str, int i, int i2) {
        showChatActivity(context, str, i, isFromGame(context), i2);
    }

    public static void showChatActivity(Context context, String str, int i, boolean z, int i2) {
        try {
            if (!(context instanceof Activity)) {
                SDKLog.d(TAG, "showChatActivity not support.");
            } else {
                Activity activity = (Activity) context;
                Intent intent = new Intent(activity, (Class<?>) ChatActivity.class);
                intent.addFlags(131072);
                intent.putExtra("conversation_id", str);
                intent.putExtra("conversation_type", i);
                intent.putExtra(ChatActivity.FLAG_GAME, z);
                intent.putExtra(ChatActivity.FLAG_FROM, i2);
                activity.startActivity(intent);
                activity.overridePendingTransition(R.anim.in_from_right, R.anim.out_to_left);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "showChatActivity", e);
        }
    }

    public static void onChatActivityBack(Activity activity, int i, String str, int i2, boolean z) {
        SDKLog.e(TAG, "onChatActivityBack conversationType:" + i + ", conversationId:" + str + ", flagFrom:" + i2 + ", flagFame:" + z);
        if (activity == null || activity.isFinishing() || !z) {
            return;
        }
        if (i2 == 0 || i == 0) {
            ChatMainActivity.showActivity(activity, 999);
            return;
        }
        if (1 == i2) {
            return;
        }
        if (2 == i2) {
            ModConversationActivity.showActivity(activity);
            return;
        }
        if (3 == i2) {
            BlockConversationActivity.showActivity(activity);
        } else if (4 == i2) {
            ChatFriendActivity.showActivity(activity);
        } else if (5 == i2) {
            GroupListActivity.showActivity(activity);
        }
    }

    private static boolean isFromGame(Context context) {
        try {
            return context == UIManager.getGameActivity();
        } catch (Exception unused) {
            return false;
        }
    }

    private static int getFlagFrom(Context context) {
        if (context instanceof ChatMainActivity) {
            return 0;
        }
        if (context instanceof MsgListActivity) {
            return 1;
        }
        if (context instanceof ModConversationActivity) {
            return 2;
        }
        if (context instanceof BlockConversationActivity) {
            return 3;
        }
        if (context instanceof ChatFriendActivity) {
            return 4;
        }
        return context instanceof GroupListActivity ? 5 : 0;
    }
}
