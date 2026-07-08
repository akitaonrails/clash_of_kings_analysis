package com.elex.chatservice.view;

import android.app.Activity;
import android.util.Log;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.util.LogUtil;
import net.londatiga.android.ActionItem;
import net.londatiga.android.QuickAction;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ChatQuickActionFactory {
    public static final int ID_BAN = 5;
    public static final int ID_BLOCK = 11;
    public static final int ID_COPY = 2;
    public static final int ID_INVITE = 10;
    public static final int ID_JOIN_ALLIANCE = 1;
    public static final int ID_ORIGINAL_LANGUAGE = 7;
    public static final int ID_REPORT_HEAD_IMG = 14;
    public static final int ID_REPORT_PLAYER_CHAT = 16;
    public static final int ID_SAY_HELLO = 18;
    public static final int ID_SEND_MAIL = 3;
    public static final int ID_SWITCH_TO_RECEIVER = 24;
    public static final int ID_SWITCH_TO_SPEAKER = 25;
    public static final int ID_TRANSLATE = 6;
    public static final int ID_TRANSLATE_NOT_UNDERSTAND = 17;
    public static final int ID_UNBAN = 8;
    public static final int ID_UNBLOCK = 12;
    public static final int ID_VIEW_ACTIVITY = 33;
    public static final int ID_VIEW_ALLIANCEHELP = 26;
    public static final int ID_VIEW_ALLIANCETASK_SHARE = 21;
    public static final int ID_VIEW_ALLIANCE_TREASURE = 23;
    public static final int ID_VIEW_BATTLE_REPORT = 9;
    public static final int ID_VIEW_BUY_MSG_BG = 28;
    public static final int ID_VIEW_CANNON_INFO = 31;
    public static final int ID_VIEW_COMMON_SHARED = 36;
    public static final int ID_VIEW_DETECT_REPORT = 13;
    public static final int ID_VIEW_DRAGON_SHARE = 34;
    public static final int ID_VIEW_EQUIPMENT = 15;
    public static final int ID_VIEW_FIRST_KILL = 27;
    public static final int ID_VIEW_GOLDEN_BOX = 37;
    public static final int ID_VIEW_KING_INFO = 30;
    public static final int ID_VIEW_LOTTERY_SHARE = 20;
    public static final int ID_VIEW_NEW_RALLY = 35;
    public static final int ID_VIEW_PROFILE = 4;
    public static final int ID_VIEW_RALLY_INFO = 19;
    public static final int ID_VIEW_RANKING_LIST = 32;
    public static final int ID_VIEW_RED_PACKAGE = 22;
    public static final int ID_VIEW_VIP_LOTTERY = 29;

    public static QuickAction createQuickAction(Activity activity, MsgItem msgItem) {
        QuickAction quickActionActuallyCreateQuickAction = actuallyCreateQuickAction(activity, msgItem, 0, 0);
        return quickActionActuallyCreateQuickAction.isWiderThanScreen() ? actuallyCreateQuickAction(activity, msgItem, 1, quickActionActuallyCreateQuickAction.getMaxItemWidth()) : quickActionActuallyCreateQuickAction;
    }

    private static QuickAction actuallyCreateQuickAction(Activity activity, MsgItem msgItem, int i, int i2) {
        boolean z;
        boolean z2;
        QuickAction quickAction = new QuickAction(activity, i);
        if (i == 1 && i2 > 0) {
            quickAction.maxItemWidth = i2;
        }
        if (ConfigManager.getInstance().scaleFontandUI && ConfigManager.scaleRatio > 0.0d) {
            quickAction.scaleRatio = ConfigManager.scaleRatio;
        }
        boolean zCanNotShowTranslateQuickActionMenu = msgItem.canNotShowTranslateQuickActionMenu();
        boolean zIsEquipMessage = msgItem.isEquipMessage();
        boolean z3 = msgItem.canShowTranslateMsg() || (msgItem.isTranslatedByForce && !msgItem.isOriginalLangByForce);
        boolean z4 = (!msgItem.isAllianceInviteMessage() || !msgItem.isInAlliance() || msgItem.isSelfMsg() || UserManager.getInstance().getCurrentUser() == null || UserManager.getInstance().getCurrentUser().isInAlliance() || ChatServiceController.isInMailDialog()) ? false : true;
        boolean z5 = (msgItem.isNpcMessage() || msgItem.isSystemMessage() || msgItem.isSelfMsg() || msgItem.isTipMsg() || UserManager.getInstance().isInRestrictList(msgItem.uid, 1)) ? false : true;
        boolean z6 = (msgItem.isNpcMessage() || msgItem.isSystemMessage() || msgItem.isSelfMsg() || msgItem.isTipMsg() || !UserManager.getInstance().isInRestrictList(msgItem.uid, 1)) ? false : true;
        boolean z7 = (msgItem.isNpcMessage() || msgItem.isSystemMessage() || !msgItem.isNotInRestrictList() || msgItem.isSelfMsg() || msgItem.isTipMsg() || UserManager.getInstance().getCurrentUser() == null || !UserManager.getInstance().isInBanAuthority(UserManager.getInstance().getCurrentUser().mGmod) || ChatServiceController.isInMailDialog()) ? false : true;
        boolean z8 = (msgItem.isNpcMessage() || msgItem.isSystemMessage() || !msgItem.isInRestrictList() || msgItem.isSelfMsg() || msgItem.isTipMsg() || UserManager.getInstance().getCurrentUser() == null || !UserManager.getInstance().isInBanAuthority(UserManager.getInstance().getCurrentUser().mGmod) || ChatServiceController.isInMailDialog()) ? false : true;
        boolean z9 = msgItem.isBattleReport() && UserManager.getInstance().getCurrentUser() != null && (UserManager.getInstance().getCurrentUser().isInAlliance() || (SwitchManager.isDisable(Constant.ECG_CHAT_REPORT_IN_BATTLE_DISABLE) && UserManager.getInstance().getCurrentUser().isInBattleCamp())) && !ChatServiceController.isInMailDialog();
        boolean z10 = msgItem.isDetectReport() && UserManager.getInstance().getCurrentUser() != null && (UserManager.getInstance().getCurrentUser().isInAlliance() || (SwitchManager.isDisable(Constant.ECG_CHAT_REPORT_IN_BATTLE_DISABLE) && UserManager.getInstance().getCurrentUser().isInBattleCamp())) && !ChatServiceController.isInMailDialog();
        boolean z11 = (msgItem.isNpcMessage() || msgItem.isInAlliance() || UserManager.getInstance().getCurrentUser() == null || !UserManager.getInstance().getCurrentUser().isInAlliance() || UserManager.getInstance().getCurrentUser().allianceRank < 3 || msgItem.isSelfMsg() || msgItem.isTipMsg() || ChatServiceController.isInMailDialog()) ? false : true;
        boolean z12 = !msgItem.isNpcMessage() && (msgItem.isHornMessage() || !msgItem.isSystemMessage()) && !msgItem.isSelfMsg() && msgItem.isCustomHeadImage();
        boolean z13 = !msgItem.isNpcMessage() && (msgItem.isHornMessage() || !msgItem.isSystemMessage()) && !msgItem.isSelfMsg();
        boolean z14 = msgItem.isAllianceJoinMessage() && !msgItem.isSelfMsg();
        boolean zIsRallyMessage = msgItem.isRallyMessage();
        boolean zIsLotteryMessage = msgItem.isLotteryMessage();
        boolean z15 = msgItem.isAllianceTaskMessage() && StringUtils.isNotEmpty(msgItem.msg) && msgItem.msg.contains(LanguageKeys.TIP_ALLIANCE_TASK_SHARE_1);
        boolean z16 = msgItem.isAllianceTreasureMessage() && !msgItem.isSelfMsg();
        boolean z17 = msgItem.isAudioMessage() && ConfigManager.playAudioBySpeaker;
        boolean z18 = msgItem.isAudioMessage() && !ConfigManager.playAudioBySpeaker;
        boolean z19 = msgItem.isAllianceHelpMessage() && !msgItem.isSelfMsg();
        boolean zIsMonsterFirstKillMessage = msgItem.isMonsterFirstKillMessage();
        boolean z20 = z4;
        boolean z21 = z11;
        boolean z22 = ChatServiceController.currentMainCityLevel > 5 && !msgItem.isSelfMsg() && msgItem.getCustomChatBgId() > 0 && UserManager.getInstance().getCurrentUser() != null && UserManager.getInstance().getCurrentUser().getCustomChatBg() <= 0;
        boolean zIsVipLotteryShare = msgItem.isVipLotteryShare();
        boolean zIsKingTip = msgItem.isKingTip();
        boolean z23 = msgItem.isCannonTip() && UserManager.getInstance().getCurrentUser() != null && UserManager.getInstance().getCurrentUser().isInAlliance();
        boolean zIsRankingListTip = msgItem.isRankingListTip();
        boolean zIsActivityTip = msgItem.isActivityTip();
        boolean zIsDragonShareMsg = msgItem.isDragonShareMsg();
        boolean zIsNewRallyMsg = msgItem.isNewRallyMsg();
        boolean zIsCommonSharedMsg = msgItem.isCommonSharedMsg();
        boolean zIsGoldenBoxMsg = msgItem.isGoldenBoxMsg();
        boolean z24 = ChatServiceController.translateDevelopEnable && !msgItem.isSelfMsg() && z3 && !msgItem.isNpcMessage() && (msgItem.isHornMessage() || !msgItem.isSystemMessage()) && StringUtils.isNotEmpty(msgItem.msg) && StringUtils.isNotEmpty(msgItem.translateMsg) && StringUtils.isNotEmpty(msgItem.originalLang);
        if (SwitchManager.isEnable(Constant.CHAT_REPORT_OPT)) {
            if (z12) {
                z2 = z12;
                z = z8;
                quickAction.addActionItem(new ActionItem(14, LanguageManager.getLangByKey(LanguageKeys.MENU_REPORT_HEADIMG)));
            } else {
                z = z8;
                z2 = z12;
            }
            if (z13) {
                quickAction.addActionItem(new ActionItem(16, LanguageManager.getLangByKey(LanguageKeys.MENU_REPORT_PLAYER_CHAT)));
            }
        } else {
            z = z8;
            z2 = z12;
        }
        if (z19) {
            quickAction.addActionItem(new ActionItem(26, LanguageManager.getLangByKey(LanguageKeys.MENU_ALLIANCE_HELP)));
        }
        if (zIsEquipMessage) {
            quickAction.addActionItem(new ActionItem(15, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW_EQUIPMENT)));
        }
        if (z9) {
            ActionItem actionItem = new ActionItem(9, LanguageManager.getLangByKey(LanguageKeys.MENU_BATTLEREPORT));
            Log.e(LogUtil.TAG_VIEW, "canViewBattleReport" + actionItem.getTitle() + " id: " + actionItem.getActionId() + " ss" + actionItem.toString());
            quickAction.addActionItem(actionItem);
        }
        if (z10) {
            quickAction.addActionItem(new ActionItem(13, LanguageManager.getLangByKey(LanguageKeys.MENU_DETECTREPORT)));
        }
        if (zIsRallyMessage) {
            quickAction.addActionItem(new ActionItem(19, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW_RALLY_INFO)));
        }
        if (zIsLotteryMessage) {
            quickAction.addActionItem(new ActionItem(20, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW)));
        }
        if (z15) {
            quickAction.addActionItem(new ActionItem(21, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW_TASK)));
        }
        if (!zCanNotShowTranslateQuickActionMenu) {
            if (z3) {
                quickAction.addActionItem(new ActionItem(7, LanguageManager.getLangByKey(LanguageKeys.MENU_ORIGINALLAN)));
            } else {
                quickAction.addActionItem(new ActionItem(6, LanguageManager.getLangByKey(LanguageKeys.MENU_TRANSLATE)));
            }
        }
        if (z22) {
            quickAction.addActionItem(new ActionItem(28, LanguageManager.getLangByKey(LanguageKeys.MENU_BUY_MSG_BG)));
        }
        if (z24) {
            quickAction.addActionItem(new ActionItem(17, LanguageManager.getLangByKey(LanguageKeys.MENU_REPORT_CHAT_TRANSLATION)));
        }
        if (zIsKingTip) {
            quickAction.addActionItem(new ActionItem(30, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW_KING)));
        }
        if (z23) {
            quickAction.addActionItem(new ActionItem(31, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW_CANNON)));
        }
        if (zIsRankingListTip) {
            quickAction.addActionItem(new ActionItem(32, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW_RANKING_LIST)));
        }
        if (zIsDragonShareMsg) {
            quickAction.addActionItem(new ActionItem(34, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW)));
        }
        if (zIsNewRallyMsg) {
            quickAction.addActionItem(new ActionItem(35, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW)));
        }
        if (zIsCommonSharedMsg) {
            quickAction.addActionItem(new ActionItem(36, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW)));
        }
        if (zIsGoldenBoxMsg) {
            quickAction.addActionItem(new ActionItem(37, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW)));
        }
        if (zIsActivityTip) {
            quickAction.addActionItem(new ActionItem(33, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW_ACTIVITY)));
        }
        if (zIsVipLotteryShare) {
            quickAction.addActionItem(new ActionItem(29, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW)));
        }
        if (z16) {
            quickAction.addActionItem(new ActionItem(23, LanguageManager.getLangByKey(LanguageKeys.MENU_ALLIANCE_TREASURE)));
        }
        if (!msgItem.isAudioMessage() && !msgItem.isVoiceMessage()) {
            quickAction.addActionItem(new ActionItem(2, LanguageManager.getLangByKey(LanguageKeys.MENU_COPY)));
        }
        if (z14) {
            String langByKey = LanguageManager.getLangByKey(LanguageKeys.MENU_SAY_HELLO);
            if (StringUtils.isEmpty(langByKey) || langByKey.equals(LanguageKeys.MENU_SAY_HELLO)) {
                langByKey = "Say Hello";
            }
            quickAction.addActionItem(new ActionItem(18, langByKey));
        }
        if (z5) {
            quickAction.addActionItem(new ActionItem(11, LanguageManager.getLangByKey("105312")));
        }
        if (z6) {
            quickAction.addActionItem(new ActionItem(12, LanguageManager.getLangByKey("105315")));
        }
        if (z7) {
            quickAction.addActionItem(new ActionItem(5, LanguageManager.getLangByKey(LanguageKeys.MENU_BAN)));
        }
        if (z) {
            quickAction.addActionItem(new ActionItem(8, LanguageManager.getLangByKey(LanguageKeys.MENU_UNBAN)));
        }
        if (z21) {
            quickAction.addActionItem(new ActionItem(10, LanguageManager.getLangByKey(LanguageKeys.MENU_INVITE)));
        }
        if (z20) {
            quickAction.addActionItem(new ActionItem(1, LanguageManager.getLangByKey(LanguageKeys.MENU_JOIN)));
        }
        if (zIsMonsterFirstKillMessage) {
            quickAction.addActionItem(new ActionItem(27, LanguageManager.getLangByKey(LanguageKeys.MENU_VIEW)));
        }
        if (SwitchManager.isDisable(Constant.CHAT_REPORT_OPT)) {
            if (z2) {
                quickAction.addActionItem(new ActionItem(14, LanguageManager.getLangByKey(LanguageKeys.MENU_REPORT_HEADIMG)));
            }
            if (z13) {
                quickAction.addActionItem(new ActionItem(16, LanguageManager.getLangByKey(LanguageKeys.MENU_REPORT_PLAYER_CHAT)));
            }
        }
        if (msgItem.isAudioMessage()) {
            if (z17) {
                quickAction.addActionItem(new ActionItem(24, LanguageManager.getLangByKey(LanguageKeys.MENU_SWITCH_TO_RECEIVER)));
            }
            if (z18) {
                quickAction.addActionItem(new ActionItem(25, LanguageManager.getLangByKey(LanguageKeys.MENU_SWITCH_TO_SPEAKER)));
            }
        }
        return quickAction;
    }
}
