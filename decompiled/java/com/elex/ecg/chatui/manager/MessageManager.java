package com.elex.ecg.chatui.manager;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.Dialog;
import android.content.DialogInterface;
import android.graphics.drawable.ColorDrawable;
import android.text.TextUtils;
import android.util.Log;
import android.view.MotionEvent;
import android.view.View;
import android.view.Window;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.TextView;
import android.widget.Toast;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONException;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.listener.MessageWrapper;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.DriftingBottleContent;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.ChannelUtils;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.MessageUtils;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class MessageManager {
    private static final String TAG = "MessageManager";
    public long mPreviousSendTime;

    public interface OnMessageDialogClickListener {
        void onCancelClick(Dialog dialog);

        void onDialogDismiss(DialogInterface dialogInterface);

        void onDialogShowed(DialogInterface dialogInterface);

        void onOkClick(Dialog dialog);
    }

    private static class Instance {
        public static final MessageManager instance = new MessageManager();

        private Instance() {
        }
    }

    public static MessageManager getInstance() {
        return Instance.instance;
    }

    private MessageManager() {
    }

    public boolean isSendEnable() {
        return SwitchManager.isEnable(Constant.CHAT_SEND_ENABLE) && !ChatServiceController.isChatRestrictForLevel();
    }

    public String getSendHint() {
        if (isSendEnable()) {
            return "";
        }
        if (SwitchManager.isDisable(Constant.CHAT_SEND_ENABLE)) {
            return LanguageManager.getLangByKey(LanguageKeys.SERVER_CLOSE);
        }
        return LanguageManager.getLangByKey(LanguageKeys.CHAT_RESTRICT_TIP, "" + ChatServiceController.getChatRestrictLevel());
    }

    public void sendEmoji(ChatChannel chatChannel, Emoji emoji) {
        sendMessage(chatChannel, emoji.getUnicode(), 303, false, false);
    }

    public void sendMessage(ChatChannel chatChannel, String str) {
        sendMessage(chatChannel, str, 0, false, false);
    }

    public void sendMessageWithAt(ChatChannel chatChannel, String str, List<InputAtContent> list) {
        sendMessageWithAt(chatChannel, str, 0, false, false, list);
    }

    public void sendHornMessage(ChatChannel chatChannel, String str, boolean z) {
        sendMessage(chatChannel, str, 6, true, z);
    }

    public void sendHornMessageWithAt(ChatChannel chatChannel, String str, List<InputAtContent> list, boolean z) {
        sendMessageWithAt(chatChannel, str, 6, true, z, list);
    }

    private void sendMessage(ChatChannel chatChannel, String str, int i, boolean z, boolean z2) {
        sendMessage(chatChannel, str, i, z, z2, null);
    }

    private void sendMessageWithAt(ChatChannel chatChannel, String str, int i, boolean z, boolean z2, List<InputAtContent> list) {
        sendMessage(chatChannel, str, i, z, z2, list);
    }

    private void sendMessage(ChatChannel chatChannel, String str, int i, boolean z, boolean z2, List<InputAtContent> list) {
        String jSONString;
        MsgItem msgItem;
        try {
            try {
                if (!check(chatChannel)) {
                    throw new IllegalArgumentException("Check send message failed!!!");
                }
                List<InputAtContent> atList = getAtList(str, list);
                int currentTime = TimeManager.getInstance().getCurrentTime();
                int i2 = chatChannel.channelType;
                String currentUserId = UserManager.getInstance().getCurrentUserId();
                MsgItem msgItem2 = new MsgItem(currentUserId, true, true, i2, i, str, currentTime);
                msgItem2.sendState = 0;
                msgItem2.createTime = currentTime;
                if (MessageUtils.isSupportAtMessage(i2)) {
                    msgItem2.inputAtList = atList;
                }
                if (i2 == 2 && msgItem2.post == 0 && ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID).equals(currentUserId)) {
                    msgItem2.post = MsgItem.MSG_TYPE_ALLIANCE_ALL;
                }
                msgItem2.initUserForSendedMsg();
                if (chatChannel.msgList != null && chatChannel.msgList.size() > 0 && i2 != 2 && (msgItem = chatChannel.msgList.get(chatChannel.msgList.size() - 1)) != null) {
                    msgItem2.sequenceId = msgItem.sequenceId + 1;
                }
                chatChannel.sendingMsgList.add(msgItem2);
                if (list == null || list.isEmpty()) {
                    jSONString = "";
                } else {
                    jSONString = JSON.toJSONString(list);
                }
                sendMessage(chatChannel, msgItem2, z, z2, jSONString);
                MessageWrapper.notifyMessageSend(chatChannel, msgItem2);
            } catch (Exception e) {
                e = e;
                LogUtil.printException(e);
            }
        } catch (Exception e2) {
            e = e2;
        }
    }

    private void sendMessage(ChatChannel chatChannel, MsgItem msgItem, boolean z, boolean z2, String str) {
        try {
            printNearBy(chatChannel);
            chatChannel.addDummyMsg(msgItem);
            chatChannel.getTimeNeedShowMsgIndex();
            MessageWrapper.notifyMessageSend(chatChannel, msgItem);
            trackSendAction(chatChannel.channelType, false, false, msgItem);
            String message = getMessage(chatChannel, msgItem);
            if (ChannelUtils.isRandomChat(chatChannel.channelType)) {
                if (ChatServiceController.randomChatEnable) {
                    sendMsgToStandaloneServer(chatChannel, message, z, z2, msgItem.sendLocalTime, msgItem.post, msgItem.media, str);
                }
            } else if (ChatServiceController.isBattleChatEnable && chatChannel.channelType == 0) {
                if (z) {
                    sendMsg2Server(chatChannel, message, z, z2, msgItem.sendLocalTime, msgItem.post, msgItem.media, str);
                } else {
                    sendMsgToStandaloneServer(chatChannel, message, z, z2, msgItem.sendLocalTime, msgItem.post, msgItem.media, str);
                }
            } else if (!WebSocketManager.isSendFromWebSocket(chatChannel.channelType) && !chatChannel.isNearbyChannel()) {
                sendMsg2Server(chatChannel, message, false, false, msgItem.sendLocalTime, msgItem.post, msgItem.media, str);
            } else if (z) {
                sendMsg2Server(chatChannel, message, z, z2, msgItem.sendLocalTime, msgItem.post, msgItem.media, str);
            } else {
                sendMsgToStandaloneServer(chatChannel, message, false, false, msgItem.sendLocalTime, msgItem.post, msgItem.media, str);
            }
            pintMessageSend(chatChannel);
            this.mPreviousSendTime = System.currentTimeMillis();
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:46:0x00bb  */
    /* JADX WARN: Removed duplicated region for block: B:73:0x0184  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private void sendMsgToStandaloneServer(com.elex.chatservice.model.ChatChannel r12, java.lang.String r13, boolean r14, boolean r15, int r16, int r17, java.lang.String r18, java.lang.String r19) {
        /*
            Method dump skipped, instruction units count: 457
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.ecg.chatui.manager.MessageManager.sendMsgToStandaloneServer(com.elex.chatservice.model.ChatChannel, java.lang.String, boolean, boolean, int, int, java.lang.String, java.lang.String):void");
    }

    private void sendMsg2Server(ChatChannel chatChannel, String str, boolean z, boolean z2, int i, int i2, String str2, String str3) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "channelType", Integer.valueOf(chatChannel.channelType), "messageText", str, "isHornMessage", Boolean.valueOf(z), "usePoint", Boolean.valueOf(z2), "sendLocalTime", Integer.valueOf(i), "post", Integer.valueOf(i2), "media", str2, "atUids", str3);
        if (chatChannel.channelType == 6) {
            sendCustomChatMsg2Server(chatChannel, str, z, z2, i, i2, str2, str3);
            return;
        }
        if (chatChannel.channelType == 3 || chatChannel.channelType == 11 || chatChannel.channelType == 14) {
            sendGroupMessageToServer(chatChannel, str, z, z2, i, i2, str2, str3);
            return;
        }
        if (chatChannel.channelType == 2) {
            sendUserMessageToServer(chatChannel, str, z, z2, i, i2, str2);
            return;
        }
        if (chatChannel.channelType == 0 || chatChannel.channelType == 7) {
            sendCountryMessageToServer(chatChannel, str, z, z2, i, i2, str2);
        } else if (chatChannel.channelType == 1) {
            sendAllianceMessageToServer(chatChannel, str, z, z2, i, i2, str2);
        }
    }

    private void sendCustomChatMsg2Server(ChatChannel chatChannel, String str, boolean z, boolean z2, int i, int i2, String str2, String str3) {
        if (chatChannel == null || TextUtils.isEmpty(chatChannel.channelID)) {
            return;
        }
        if (chatChannel.channelType == 2) {
            sendUserMessageToServer(chatChannel, str, z, z2, i, i2, str2);
        } else if (chatChannel.channelType == 3 || chatChannel.channelType == 11) {
            sendGroupMessageToServer(chatChannel, str, z, z2, i, i2, str2, str3);
        }
    }

    private void sendGroupMessageToServer(ChatChannel chatChannel, String str, boolean z, boolean z2, int i, int i2, String str2, String str3) {
        if (chatChannel != null) {
            if (chatChannel.channelType == 3 || chatChannel.channelType == 11 || chatChannel.channelType == 14) {
                boolean z3 = i2 == 15;
                boolean z4 = i2 == 303;
                if (ECGUtils.customWebSocketEnable()) {
                    if (TextUtils.isEmpty(str3)) {
                        WebSocketManager.getInstance().roomGroupSendMsg(chatChannel.channelID, str, i2, str2, i, 14 == chatChannel.channelType ? chatChannel.getTeamReceiveUserArray() : null);
                        return;
                    } else {
                        WebSocketManager.getInstance().sendRoomMsgWithAt(str, i, chatChannel, i2, str2, str3);
                        return;
                    }
                }
                JniController.getInstance().excuteJNIVoidMethod("sendChatRoomMsg", new Object[]{chatChannel.channelID, str, Integer.toString(i), Boolean.valueOf(z3), Boolean.valueOf(z4)});
            }
        }
    }

    private void sendUserMessageToServer(ChatChannel chatChannel, String str, boolean z, boolean z2, int i, int i2, String str2) {
        String langByKey;
        String str3;
        boolean z3;
        boolean z4;
        int i3;
        if (chatChannel == null || chatChannel.channelType != 2) {
            return;
        }
        String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(UserManager.getInstance().getCurrentMail().opponentUid);
        if (actualUidFromChannelId.equals(UserManager.getInstance().getCurrentUserId())) {
            langByKey = LanguageManager.getLangByKey(LanguageKeys.TIP_ALLIANCE);
            str3 = UserManager.getInstance().getCurrentUser().allianceId;
        } else {
            langByKey = UserManager.getInstance().getCurrentMail().opponentName;
            str3 = "";
        }
        if (UserManager.getInstance().getCurrentMail() == null || !StringUtils.isNotEmpty(UserManager.getInstance().getCurrentMail().opponentUid)) {
            z3 = false;
            z4 = false;
        } else if (UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
            z3 = true;
            z4 = false;
        } else {
            if (UserManager.getInstance().getCurrentMail().opponentUid.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE)) {
                z3 = false;
                z4 = true;
            }
            z3 = false;
            z4 = false;
        }
        if (ChatServiceController.isModContactMode() || z3) {
            i3 = i2 == 15 ? 39 : 23;
        } else {
            i3 = (ChatServiceController.isDriftingBottleContactMode() || z4) ? 43 : i2 == 15 ? 37 : i2 == 303 ? 45 : 0;
        }
        JniController.getInstance().excuteJNIVoidMethod("sendMailMsg", new Object[]{langByKey, "", str, str3, UserManager.getInstance().getCurrentMail().mailUid, Boolean.valueOf(UserManager.getInstance().getCurrentMail().isCurChannelFirstVisit), Integer.valueOf(i3), Integer.toString(i), actualUidFromChannelId});
    }

    private void sendCountryMessageToServer(ChatChannel chatChannel, String str, boolean z, boolean z2, int i, int i2, String str2) {
        if (chatChannel != null) {
            if (chatChannel.channelType == 0 || chatChannel.channelType == 7) {
                if (!z) {
                    JniController.getInstance().excuteJNIVoidMethod("sendChatMessage", new Object[]{str, 0, Integer.toString(i), Integer.valueOf(i2), str2, WebSocketManager.getInstance().getRoomId(chatChannel.channelType), WebSocketManager.getInstance().getExtraRoomId(chatChannel.channelType)});
                    return;
                }
                if (ChatServiceController.isBattleChatEnable) {
                    JniController.getInstance().excuteJNIVoidMethod("sendOriginalServerHornMessage", new Object[]{str, Boolean.valueOf(z2), WebSocketManager.getInstance().getRoomId(chatChannel.channelType), WebSocketManager.getInstance().getExtraRoomId(chatChannel.channelType), Integer.toString(i)});
                } else {
                    JniController.getInstance().excuteJNIVoidMethod("sendHornMessage", new Object[]{str, Boolean.valueOf(z2), Integer.toString(i)});
                }
                if (!z2) {
                    com.elex.chatservice.model.ConfigManager.isFirstUserHorn = false;
                } else {
                    com.elex.chatservice.model.ConfigManager.isFirstUserCornForHorn = false;
                }
            }
        }
    }

    private void sendAllianceMessageToServer(ChatChannel chatChannel, String str, boolean z, boolean z2, int i, int i2, String str2) {
        if (chatChannel == null || chatChannel.channelType != 1) {
            return;
        }
        JniController.getInstance().excuteJNIVoidMethod("sendChatMessage", new Object[]{str, 1, Integer.toString(i), Integer.valueOf(i2), str2, WebSocketManager.getInstance().getRoomId(chatChannel.channelType), WebSocketManager.getInstance().getExtraRoomId(chatChannel.channelType)});
    }

    private List<InputAtContent> getAtList(String str, List<InputAtContent> list) {
        Matcher matcher = Pattern.compile("(\\n){2,}").matcher(str);
        while (matcher.find()) {
            String strGroup = matcher.group();
            int length = strGroup.length();
            int iIndexOf = str.indexOf(strGroup);
            if (list != null) {
                for (InputAtContent inputAtContent : list) {
                    if (inputAtContent != null && inputAtContent.getStartPos() > iIndexOf) {
                        inputAtContent.setStartPos((inputAtContent.getStartPos() - length) + 1);
                    }
                }
            }
            strGroup.replaceAll("(\\n){2,}", "\\\n");
        }
        ArrayList arrayList = new ArrayList();
        if (list != null) {
            for (int i = 0; i < list.size(); i++) {
                InputAtContent inputAtContent2 = list.get(i);
                if (inputAtContent2 != null) {
                    arrayList.add(inputAtContent2);
                }
            }
        }
        return arrayList;
    }

    public String getMessage(ChatChannel chatChannel, MsgItem msgItem) {
        if (chatChannel.channelType == 2 && chatChannel.isDriftingBottleChannel()) {
            try {
                DriftingBottleContent driftingBottleContent = new DriftingBottleContent();
                driftingBottleContent.setText(msgItem.msg);
                driftingBottleContent.setType(0);
                return JSON.toJSONString(driftingBottleContent);
            } catch (JSONException e) {
                e.printStackTrace();
            }
        }
        return msgItem.msg;
    }

    public boolean check(ChatChannel chatChannel) {
        if (chatChannel == null || chatChannel.channelType < 0 || TextUtils.isEmpty(chatChannel.channelID) || !isSendIntervalValid()) {
            Log.d(TAG, "sendMessage channel is null!!!");
            return false;
        }
        if (!isChatRestrict(chatChannel.channelType)) {
            return true;
        }
        showChatRestrictConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_RESTRICT));
        return false;
    }

    public void trackSendAction(int i, boolean z, boolean z2, MsgItem msgItem) {
        if (msgItem.inputAtList != null && msgItem.inputAtList.size() > 0) {
            LogUtil.trackATplayers("at_send");
            return;
        }
        boolean z3 = msgItem.post == 0 || msgItem.post == 15 || msgItem.post == 6;
        boolean zIsSendFromWebSocket = WebSocketManager.isSendFromWebSocket(i);
        StringBuilder sb = new StringBuilder("SendMessage-");
        sb.append(i);
        sb.append(z3 ? "-by_user" : "");
        sb.append(z ? "-horn" : "");
        sb.append(zIsSendFromWebSocket ? "-ws" : "");
        sb.append(z2 ? "-resend" : "");
        sb.append(msgItem.isAudioMessage() ? "-audio" : "");
        LogUtil.trackPageView(sb.toString());
    }

    private boolean isChatRestrict(int i) {
        if (ChatServiceController.name_check_enable) {
            if ((i == 7) | (i == 0)) {
                return !ChatServiceController.nameNicked;
            }
        }
        return false;
    }

    private boolean isSendIntervalValid() {
        if (System.currentTimeMillis() - this.mPreviousSendTime > com.elex.chatservice.model.ConfigManager.sendInterval) {
            return true;
        }
        showToast(LanguageManager.getLangByKey(LanguageKeys.TIP_SENDMSG_WARN));
        return false;
    }

    private void showToast(String str) {
        Toast.makeText(ChatManager.getContext(), str, 0).show();
    }

    public void printNearBy(ChatChannel chatChannel) {
        if (chatChannel.isNearbyChannel() || ChatServiceController.contactMode == 3) {
            LogUtil.trackNearby("nearby_send");
            if (chatChannel.msgList == null || chatChannel.msgList.size() == 0) {
                LogUtil.trackNearby("nearby_group");
            }
        }
    }

    public void pintMessageSend(ChatChannel chatChannel) {
        if (chatChannel.channelType == 2) {
            LogUtil.trackAction("send_user_mail_text");
            return;
        }
        if (chatChannel.channelType == 3 || chatChannel.channelType == 11) {
            LogUtil.trackAction("send_chatroom_text");
        } else if (ChannelUtils.isRandomChat(chatChannel.channelType)) {
            LogUtil.trackAction("send_random_text");
        }
    }

    public static void showChatNotice(Activity activity, String str, final OnMessageDialogClickListener onMessageDialogClickListener) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog(activity);
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        alertDialogCreateAlertDialog.setCanceledOnTouchOutside(false);
        alertDialogCreateAlertDialog.setOnDismissListener(new DialogInterface.OnDismissListener() { // from class: com.elex.ecg.chatui.manager.MessageManager.1
            @Override // android.content.DialogInterface.OnDismissListener
            public void onDismiss(DialogInterface dialogInterface) {
                OnMessageDialogClickListener onMessageDialogClickListener2 = onMessageDialogClickListener;
                if (onMessageDialogClickListener2 != null) {
                    onMessageDialogClickListener2.onDialogDismiss(dialogInterface);
                }
            }
        });
        alertDialogCreateAlertDialog.setOnShowListener(new DialogInterface.OnShowListener() { // from class: com.elex.ecg.chatui.manager.MessageManager.2
            @Override // android.content.DialogInterface.OnShowListener
            public void onShow(DialogInterface dialogInterface) {
                OnMessageDialogClickListener onMessageDialogClickListener2 = onMessageDialogClickListener;
                if (onMessageDialogClickListener2 != null) {
                    onMessageDialogClickListener2.onDialogShowed(dialogInterface);
                }
            }
        });
        ((Button) Objects.requireNonNull(setDialogView(alertDialogCreateAlertDialog, str, 0, new View.OnClickListener() { // from class: com.elex.ecg.chatui.manager.MessageManager.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                AlertDialog alertDialog = alertDialogCreateAlertDialog;
                if (alertDialog != null) {
                    onMessageDialogClickListener.onOkClick(alertDialog);
                }
            }
        }, "", false, null, "", false, false, true, false, 0L, 0L))).setText(LanguageManager.getLangByKey(LanguageKeys.BTN_TEXT_KNOW));
    }

    public static void showChatRestrictConfirm(String str) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.ecg.chatui.manager.MessageManager.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                ChatServiceController.doHostAction("changeNickName", "", "", "", false);
            }
        }, 0, false).setText(LanguageManager.getLangByKey(LanguageKeys.BTN_CHANGE_NAME));
    }

    private static Button setDialogView(AlertDialog alertDialog, String str, View.OnClickListener onClickListener, int i, boolean z) {
        return setDialogView(alertDialog, str, i, onClickListener, "", z, null, "", false, false, false, false, 0L, 0L);
    }

    private static Button setDialogView(final AlertDialog alertDialog, String str, int i, View.OnClickListener onClickListener, String str2, boolean z, final View.OnClickListener onClickListener2, String str3, boolean z2, boolean z3, boolean z4, boolean z5, long j, long j2) {
        try {
            Window windowInitAlertDialog = initAlertDialog(alertDialog, R.layout.cs__confirm_dialog);
            if (!z4) {
                if (!z2) {
                    setDismissListener((FrameLayout) windowInitAlertDialog.findViewById(R.id.confirmFrameLayout), alertDialog);
                } else {
                    setDismissListener((FrameLayout) windowInitAlertDialog.findViewById(R.id.confirmFrameLayout), alertDialog, onClickListener);
                }
            }
            int i2 = 0;
            if (z3) {
                alertDialog.setCancelable(false);
            }
            TextView textView = (TextView) windowInitAlertDialog.findViewById(R.id.alertTextView);
            Button button = (Button) windowInitAlertDialog.findViewById(R.id.exitBtn0);
            Button button2 = (Button) windowInitAlertDialog.findViewById(R.id.exitBtn1);
            if (!z) {
                i2 = 8;
            }
            button2.setVisibility(i2);
            textView.setText(str);
            if (StringUtils.isEmpty(str2)) {
                str2 = LanguageManager.getLangByKey("confirm");
            }
            button.setText(str2);
            button.setOnClickListener(onClickListener);
            if (StringUtils.isEmpty(str3)) {
                str3 = LanguageManager.getLangByKey("cancel_btn_label");
            }
            button2.setText(str3);
            button2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.manager.MessageManager.5
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    View.OnClickListener onClickListener3 = onClickListener2;
                    if (onClickListener3 != null) {
                        onClickListener3.onClick(view);
                    }
                    alertDialog.cancel();
                }
            });
            return button;
        } catch (Exception e) {
            LogUtil.printException(e);
            return null;
        }
    }

    private static void setDismissListener(View view, final Dialog dialog) {
        view.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.ecg.chatui.manager.MessageManager.6
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                dialog.dismiss();
                return true;
            }
        });
    }

    private static void setDismissListener(View view, final Dialog dialog, final View.OnClickListener onClickListener) {
        view.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.ecg.chatui.manager.MessageManager.7
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                onClickListener.onClick(view2);
                dialog.dismiss();
                return true;
            }
        });
    }

    private static Window initAlertDialog(AlertDialog alertDialog, int i) {
        alertDialog.show();
        Window window = alertDialog.getWindow();
        window.setContentView(i);
        window.setBackgroundDrawable(new ColorDrawable());
        window.setLayout(-1, -1);
        return window;
    }

    private static AlertDialog createAlertDialog() {
        try {
            return new AlertDialog.Builder(ChatServiceController.hostActivity).create();
        } catch (Exception e) {
            LogUtil.printException(e);
            return null;
        }
    }

    private static AlertDialog createAlertDialog(Activity activity) {
        try {
            if (activity == null) {
                return createAlertDialog();
            }
            return new AlertDialog.Builder(activity).create();
        } catch (Exception e) {
            LogUtil.printException(e);
            return null;
        }
    }
}
