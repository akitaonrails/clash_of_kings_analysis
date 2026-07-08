package com.elex.ecg.chatui.helper;

import android.app.Activity;
import android.app.Dialog;
import android.content.DialogInterface;
import android.content.Intent;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import android.util.Log;
import android.widget.Toast;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONArray;
import com.alibaba.fastjson.JSONObject;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.RedPackageManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.ndk.ECGNativeJniWrapper;
import com.elex.chatservice.util.LogUtil;
import com.elex.ecg.chatui.activity.ChatActivity;
import com.elex.ecg.chatui.activity.ChatMainActivity;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.manager.ChatListUIManager;
import com.elex.ecg.chatui.manager.MessageManager;
import java.util.ArrayList;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class GameAction {
    public static final String SHOW_EQUIP_URL = "ShowEquip";
    public static final String SHOW_GAME_LINK = "showGameLink";
    private static final String TAG = "GameAction";

    public static void banMessage() {
    }

    public static void setCurrentConversationToGame(String str, int i) {
        setCurrentConversationToGame(str, i, -1);
    }

    public static void setCurrentConversationToGame(String str, int i, int i2) {
        try {
            int channelType = ConversationType.toChannelType(str, i);
            SDKLog.d(TAG, "setCurrentConversationToGame conversationId: " + str + ", channelType:" + channelType);
            if (SwitchManager.isEnable(Constant.CHAT_LAUNCH_GROUP_CHAT) && ChatListUIManager.isCreateSenesGroup(i, str)) {
                channelType = 6;
            }
            JniController.getInstance().excuteJNIVoidMethod("postCurChannel", new Object[]{Integer.valueOf(channelType)});
            ChatServiceController.setCurrentChannelType(channelType);
            ChatListUIManager.getInstance().setCurrentConversation(i, str, i2);
        } catch (Exception e) {
            Log.e(TAG, "setCurrentConversationToGame err:" + e);
        }
    }

    public static void inviteJoinAlliance(String str, String str2) {
        doHostAction("inviteJoinAlliance", str, str2, "", true);
    }

    public static void joinAlliance(String str, String str2) {
        doHostAction("joinAlliance", str, str2, "", true);
    }

    public static void joinAllianceClick() {
        doHostAction("joinAllianceBtnClick", "", "", "", true);
    }

    public static void sendMail(String str, String str2) {
        if (ChatServiceController.isNewMailListEnable) {
            ChatActivity.showActivity(ChatServiceController.getCurrentActivity(), str, 3);
        } else {
            doHostAction("sendMail", str, str2, "", true);
        }
    }

    public static void shieldUser(String str, String str2) {
        JniController.getInstance().excuteJNIVoidMethod("shieldPlayer", new Object[]{str});
        UserManager.getInstance().addRestrictUser(str, 1);
    }

    public static void unShieldUser(String str, String str2) {
        JniController.getInstance().excuteJNIVoidMethod("unShieldPlayer", new Object[]{str, str2});
        UserManager.getInstance().removeRestrictUser(str, 1);
    }

    public static void unBanMessage(String str, boolean z) {
        if (z) {
            JniController.getInstance().excuteJNIVoidMethod("unBanPlayerNotice", new Object[]{str});
            UserManager.getInstance().removeRestrictUser(str, 6);
        } else {
            JniController.getInstance().excuteJNIVoidMethod("unBanPlayer", new Object[]{str});
            UserManager.getInstance().removeRestrictUser(str, 2);
        }
    }

    public static void showPlayer(String str, String str2) {
        String str3;
        if (ChatServiceController.isModContactMode()) {
            str3 = "showPlayerInfo@mod";
        } else if (ChatServiceController.isDriftingBottleContactMode()) {
            str3 = "showPlayerInfo@driftingbottle";
        } else if (ChatServiceController.isNearbyContactMode()) {
            str3 = "showPlayerInfo@nearby";
        } else {
            str3 = "showPlayerInfo";
        }
        doHostAction(str3, str, str2, "", true);
    }

    public static void viewBattleReport(String str, String str2) {
        doHostAction("viewBattleReport", str, "", str2, true);
    }

    public static void viewDetectReport(String str, String str2) {
        doHostAction("viewDetectReport", str, "", str2, true);
    }

    public static void showEquipment(String str) {
        doHostAction("showEquipment", "", "", str, true);
    }

    public static void showAllianceHelp(String str) {
        doHostAction("showAllianceHelp", "", "", str, false);
    }

    public static void buyChatBubble() {
        doHostAction("buyChatBg", "", "", "", false);
    }

    public static void viewFirstKill(String str) {
        JSONArray jSONArray;
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("attachmentId is null!!!");
            }
            JSONObject object = JSON.parseObject(str);
            if (object != null && object.containsKey("dialog")) {
                String string = object.getString("dialog");
                if (TextUtils.isEmpty(string)) {
                    return;
                }
                if (!string.equals("170169") && !string.equals("170170") && !string.equals("170171")) {
                    if (!object.containsKey("msgarr") || (jSONArray = object.getJSONArray("msgarr")) == null) {
                        return;
                    }
                    if (jSONArray.size() == 2 || jSONArray.size() == 3) {
                        doHostAction("showMonsterFirstKill", "", "", jSONArray.getString(1), false);
                        return;
                    }
                    return;
                }
                doHostAction("showKnightFarm", "", "", "", false);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "viewFirstKill", e);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:12:0x001e  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static void viewVipLottery(java.lang.String r3) {
        /*
            boolean r0 = android.text.TextUtils.isEmpty(r3)
            r1 = 0
            java.lang.String r2 = ""
            if (r0 != 0) goto L1e
            com.alibaba.fastjson.JSONArray r3 = com.alibaba.fastjson.JSON.parseArray(r3)     // Catch: com.alibaba.fastjson.JSONException -> L1a
            if (r3 == 0) goto L1e
            int r0 = r3.size()     // Catch: com.alibaba.fastjson.JSONException -> L1a
            if (r0 <= 0) goto L1e
            java.lang.String r3 = r3.getString(r1)     // Catch: com.alibaba.fastjson.JSONException -> L1a
            goto L1f
        L1a:
            r3 = move-exception
            r3.printStackTrace()
        L1e:
            r3 = r2
        L1f:
            java.lang.String r0 = "viewVipGiftBox"
            doHostAction(r0, r2, r2, r3, r1)
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.ecg.chatui.helper.GameAction.viewVipLottery(java.lang.String):void");
    }

    public static void showGamePopupView(int i, String str) {
        doHostAction("showGamePopupView", "", "" + i, str, true);
    }

    public static void showRealNameAuthView() {
        doHostAction("showRealNameAuthView", "", "", "", false);
    }

    public static void reportMessage(String str, String str2, MsgItem msgItem) {
        JniController.getInstance().excuteJNIVoidMethod("reportPlayerChatContent", new Object[]{str, str2});
        Toast toastMakeText = Toast.makeText(ChatServiceController.getCurrentActivity(), LanguageManager.getLangByKey(LanguageKeys.TIP_REPORT_CONTENT_SUCCESS), 0);
        toastMakeText.setGravity(48, 0, ChatServiceController.getInstance().getToastPosY());
        toastMakeText.show();
        UserManager.getInstance().addReportContent(msgItem, 4);
    }

    public static void h5CallGame(String str) {
        ECGNativeJniWrapper.h5CallGame(str);
    }

    public static void doHostAction(String str, String str2, String str3, String str4, boolean z) {
        doHostAction(str, str2, str3, str4, z, false);
    }

    public static void doHostAction(String str, String str2, String str3, String str4, boolean z, boolean z2) {
        LogUtil.printVariablesWithFuctionName(4, TAG, "action", str, "attachmentId", str4, "returnToChat", Boolean.valueOf(z));
        try {
            JniController.getInstance().excuteJNIVoidMethod("setActionAfterResume", new Object[]{str, str2, str3, str4, Boolean.valueOf(z)});
            showGameActivity(ChatServiceController.getCurrentActivity(), z2);
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public static void showGameActivity(Activity activity, boolean z) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_VIEW, new Object[0]);
        ChatServiceController.isReturningToGame = true;
        ServiceInterface.clearActivityStack();
        Intent intent = new Intent(activity, ChatServiceController.hostClass);
        intent.setFlags(603979776);
        activity.startActivity(intent);
        if (!z) {
            activity.overridePendingTransition(R.anim.in_from_left, R.anim.out_to_right);
        } else {
            activity.overridePendingTransition(R.anim.in_from_right, R.anim.out_to_left_fast);
        }
    }

    public static void onSingleChatCommon(String str, int i) {
        try {
            if (StringUtils.isEmpty(str)) {
                throw new IllegalArgumentException("ActionArgs is null!!!");
            }
            SDKLog.d(TAG, "onSingleChatCommon args:" + str + "post:" + i);
            String[] strArrSplit = str.split("\\|");
            if (strArrSplit.length < 1) {
                throw new IllegalArgumentException("Parse args failed!");
            }
            if (StringUtils.isEmpty(strArrSplit[0]) || !SHOW_GAME_LINK.equals(strArrSplit[0])) {
                throw new IllegalArgumentException("First Args not game link!");
            }
            if (StringUtils.isEmpty(strArrSplit[1])) {
                throw new IllegalArgumentException("ActionArgs is null!");
            }
            SDKLog.d(TAG, "onSingleChatCommon actionArgs:" + strArrSplit[1]);
            doHostAction("showGamePopupView", "", String.valueOf(i), strArrSplit[1], false);
        } catch (Exception e) {
            SDKLog.e(TAG, "onSingleChatCommon click failed!", e);
        }
    }

    public static void onGoldCoinFountain(String str, int i) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("ActionArgs is null!!!");
            }
            SDKLog.d(TAG, "onGoldCoinFountain args:" + str + "post:" + i);
            String[] strArrSplit = str.split("\\|");
            if (strArrSplit.length < 1) {
                throw new IllegalArgumentException("Parse args failed!");
            }
            if (StringUtils.isEmpty(strArrSplit[0]) || !SHOW_GAME_LINK.equals(strArrSplit[0])) {
                throw new IllegalArgumentException("First Args not game link!");
            }
            if (StringUtils.isEmpty(strArrSplit[1])) {
                throw new NullPointerException("ActionArgs is null!");
            }
            SDKLog.d(TAG, "onGoldCoinFountain actionArgs:" + strArrSplit[1]);
            doHostAction("showGamePopupView", "", String.valueOf(i), strArrSplit[1], false);
        } catch (Exception e) {
            SDKLog.e(TAG, "onGoldCoinFountain click failed!", e);
        }
    }

    public static void reportUserPhoto(String str) {
        JniController.getInstance().excuteJNIVoidMethod("reportCustomHeadImg", new Object[]{str});
        Toast toastMakeText = Toast.makeText(ChatServiceController.getCurrentActivity(), LanguageManager.getLangByKey(LanguageKeys.TIP_REPORT_HEADIMG_SUCCESS), 0);
        toastMakeText.setGravity(48, 0, ChatServiceController.getInstance().getToastPosY());
        toastMakeText.show();
        UserManager.getInstance().addRestrictUser(str, 3);
    }

    public static void reportTranslateOptiminze(MsgItem msgItem) {
        JniController.getInstance().excuteJNIVoidMethod("translateOptimize", new Object[]{"notunderstand", msgItem.originalLang, msgItem.translatedLang, msgItem.msg, msgItem.translateMsg});
        Toast toastMakeText = Toast.makeText(ChatServiceController.getCurrentActivity(), LanguageManager.getLangByKey(LanguageKeys.TIP_REPORT_TRANSLATION_SUCCESS), 0);
        toastMakeText.setGravity(48, 0, ChatServiceController.getInstance().getToastPosY());
        toastMakeText.show();
        UserManager.getInstance().addReportContent(msgItem, 5);
    }

    public static void banPlayer(String str, int i, String str2, boolean z) {
        if (z) {
            JniController.getInstance().excuteJNIVoidMethod("banPlayerNoticeByIndex", new Object[]{str, Integer.valueOf(i), str2});
            UserManager.getInstance().addRestrictUser(str, 6);
        } else {
            JniController.getInstance().excuteJNIVoidMethod("banPlayerByIndex", new Object[]{str, Integer.valueOf(i), str2});
            UserManager.getInstance().addRestrictUser(str, 2);
        }
    }

    public static void viewRallyInfo(String str) {
        doHostAction("viewRallyInfo", "", "", str, true);
    }

    public static void viewLotteryShare() {
        doHostAction("viewAllianceTaskShare", "", "", "", true);
    }

    public static void viewAllianceTaskShare() {
        doHostAction("viewAllianceTaskShare", "", "", "", true);
    }

    public static void getRedPackageStatus(String str) {
        SDKLog.d(TAG, "REDPACKAGE getRedPackageStatus attachmentId:" + str);
        JniController.getInstance().excuteJNIVoidMethod("getRedPackageStatus", new Object[]{str});
    }

    public static void pickRedPackage(MsgItem msgItem) {
        SDKLog.d(TAG, "REDPACKAGE pickRedPackage attachmentId:" + msgItem.attachmentId);
        if (RedPackageManager.isNewUIEnable()) {
            RedPackageManager.showRedPackageDetail(ChatServiceController.getCurrentActivity(), msgItem, "pickRedPackage");
        } else {
            doHostAction("pickRedPackage", "", "", msgItem.attachmentId, true);
        }
    }

    public static void viewRedPackage(MsgItem msgItem) {
        SDKLog.d(TAG, "REDPACKAGE viewRedPackage" + msgItem.attachmentId);
        if (RedPackageManager.isNewUIEnable()) {
            RedPackageManager.showRedPackageDetail(ChatServiceController.getCurrentActivity(), msgItem, "viewRedPackage");
        } else {
            doHostAction("viewRedPackage", "", "", msgItem.attachmentId, true);
        }
    }

    public static void viewAllianceTreasure(String str) {
        doHostAction("viewAllianceTreasure", "", "", str, true);
    }

    public static void gotoCoordinate(String str, String str2) {
        if (ChatMainActivity.isInPve()) {
            new Handler(Looper.getMainLooper()).post(new Runnable() { // from class: com.elex.ecg.chatui.helper.GameAction$$ExternalSyntheticLambda0
                @Override // java.lang.Runnable
                public final void run() {
                    MessageManager.showChatNotice(ChatServiceController.getCurrentActivity(), LanguageManager.getLangByKey(LanguageKeys.KEY_NOTICE_FORBIDDEN_TO_OTHER_WORLD_IN_PVE), new MessageManager.OnMessageDialogClickListener() { // from class: com.elex.ecg.chatui.helper.GameAction.1
                        @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                        public void onCancelClick(Dialog dialog) {
                        }

                        @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                        public void onDialogDismiss(DialogInterface dialogInterface) {
                        }

                        @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                        public void onDialogShowed(DialogInterface dialogInterface) {
                        }

                        @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                        public void onOkClick(Dialog dialog) {
                            dialog.cancel();
                        }
                    });
                }
            });
        } else if (ChatServiceController.getInstance().isInHolyLandBattleRoom()) {
            SDKLog.d(TAG, "在寒霜战场，不跳转");
        } else {
            doHostAction("gotoCoordinate", str, str2, "", false);
        }
    }

    public static void createGroup(String str, ArrayList<String> arrayList) {
        JniController.getInstance().excuteJNIVoidMethod("createChatRoom", new Object[]{str, UserManager.getInstance().createUidStr(arrayList), str, "", 0});
    }

    public static void renameGroup(String str, String str2) {
        JniController.getInstance().excuteJNIVoidMethod("modifyChatRoomName", new Object[]{str, str2});
    }

    public static void addMembers(String str, ArrayList<String> arrayList) {
        JniController.getInstance().excuteJNIVoidMethod("inviteChatRoomMember", new Object[]{str, UserManager.getInstance().createNameStr(arrayList), UserManager.getInstance().createUidStr(arrayList)});
    }

    public static void kickMembers(String str, ArrayList<String> arrayList) {
        JniController.getInstance().excuteJNIVoidMethod("kickChatRoomMember", new Object[]{str, UserManager.getInstance().createNameStr(arrayList), UserManager.getInstance().createUidStr(arrayList)});
    }

    public static void quitGroup(String str) {
        JniController.getInstance().excuteJNIVoidMethod("quitChatRoom", new Object[]{str});
    }

    public static int getHornBanedTime() {
        return ((Integer) JniController.getInstance().excuteJNIMethod("getHornBanedTime", null)).intValue();
    }

    public static int isHornEnough() {
        return ((Integer) JniController.getInstance().excuteJNIMethod("isHornEnough", null)).intValue();
    }

    public static boolean isCornEnough(int i) {
        return ((Boolean) JniController.getInstance().excuteJNIMethod("isCornEnough", new Object[]{Integer.valueOf(i)})).booleanValue();
    }

    public static void showEmojSubscribActivity() {
        try {
            ServiceInterface.showEmojSubscribActivity(ChatServiceController.currentActivity);
        } catch (Exception unused) {
        }
    }

    public static void commonMessageClick(String str) {
        doHostAction("commonMessageClick", "", "", str, true);
    }
}
