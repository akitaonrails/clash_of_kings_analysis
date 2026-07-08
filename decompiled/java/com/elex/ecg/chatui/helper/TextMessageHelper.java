package com.elex.ecg.chatui.helper;

import android.content.Context;
import android.graphics.Color;
import android.graphics.drawable.Drawable;
import android.os.Build;
import android.text.Spannable;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.method.LinkMovementMethod;
import android.text.style.ForegroundColorSpan;
import android.text.style.ImageSpan;
import android.util.Log;
import android.view.View;
import android.widget.TextView;
import com.alibaba.fastjson.asm.Opcodes;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.helper.RallyMessageHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ColorFragment;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.TranslateManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.translate.Translate;
import com.elex.chatservice.translate.TranslateEntry;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.chatservice.translate.TranslateResult;
import com.elex.chatservice.util.CrossServiceChatHelper;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ResUtil;
import com.elex.chatservice.util.TranslateListener;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.data.model.impl.message.DraftMessage;
import com.elex.ecg.chatui.manager.ChatManager;
import com.elex.ecg.chatui.skin.R;
import com.elex.ecg.chatui.view.MessageTextItemView;
import com.elex.ecg.chatui.viewmodel.impl.message.TextMessageItem;
import java.util.Iterator;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.apache.commons.lang3.StringUtils;
import skin.support.content.res.SkinCompatResources;

/* JADX INFO: loaded from: classes3.dex */
public class TextMessageHelper {
    private static final String TAG = "TextMessageHelper";
    private static Pattern sPattern = Pattern.compile("(1200|[1][0-1][0-9]{2}|[1-9][0-9]{2}|[1-9][0-9]|[0-9])(:|：|: |： )(1200|[1][0-1][0-9]{2}|[1-9][0-9]{2}|[1-9][0-9]|[0-9])");

    private static boolean isSupportAtMessage(int i) {
        return i == 0 || i == 10 || i == 1 || i == 8;
    }

    public static Spannable getConversationText(IConversation iConversation, TextView textView) {
        IMessage lastMessage;
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder();
        if (iConversation == null) {
            return spannableStringBuilder;
        }
        try {
            lastMessage = iConversation.getLastMessage();
        } catch (Exception e) {
            SDKLog.e(TAG, "getText", e);
        }
        if (lastMessage == null) {
            return spannableStringBuilder;
        }
        if (lastMessage instanceof DraftMessage) {
            spannableStringBuilder.append((CharSequence) lastMessage.getContent());
        } else if (!iConversation.isSingle()) {
            if (lastMessage.isReceive()) {
                if (iConversation.hasUnreadAtMessage()) {
                    int color = SkinCompatResources.getColor(textView.getContext(), R.color.ecg_chatui_chat_at_message_tip_background_id);
                    int length = spannableStringBuilder.length();
                    String langByKey = LanguageManager.getLangByKey(LanguageKeys.AT_MESSAGE_TIP);
                    int length2 = TextUtils.isEmpty(langByKey) ? 0 : langByKey.length();
                    spannableStringBuilder.append((CharSequence) langByKey);
                    spannableStringBuilder.setSpan(new ForegroundColorSpan(color), length, length2 + length, 33);
                }
                IFriend sender = lastMessage.getSender();
                if (sender != null && !TextUtils.isEmpty(sender.getName())) {
                    spannableStringBuilder.append((CharSequence) sender.getName()).append((CharSequence) " : ");
                }
            } else {
                spannableStringBuilder.append((CharSequence) LanguageManager.getLangByKey("105347")).append((CharSequence) " : ");
            }
        }
        if (lastMessage.getMessage() instanceof MsgItem) {
            MsgItem msgItem = (MsgItem) lastMessage.getMessage();
            if (msgItem.isAudioMessage() || msgItem.isVoiceMessage()) {
                spannableStringBuilder.append((CharSequence) ("[" + LanguageManager.getLangByKey(LanguageKeys.TIP_AUDIO) + "]"));
            } else if (msgItem.isNewEmojMsg()) {
                spannableStringBuilder.append((CharSequence) msgItem.parseNewEmojName());
            } else if (msgItem.isMemberAttributeMsg()) {
                spannableStringBuilder.append((CharSequence) CrossServiceChatHelper.getMemberAttribute(msgItem).toString());
            } else if (CommonMessageHelper.isCommonMessage(msgItem)) {
                spannableStringBuilder.append((CharSequence) CommonMessageHelper.getMessageContent(msgItem));
            } else if (msgItem.hasTranslated()) {
                spannableStringBuilder.append((CharSequence) getText(ChatManager.getContext(), textView, lastMessage, msgItem.translateMsg));
            } else if (msgItem.isAllianceAll()) {
                spannableStringBuilder.append((CharSequence) getText(ChatManager.getContext(), textView, lastMessage));
            } else {
                spannableStringBuilder.append((CharSequence) getText(ChatManager.getContext(), textView, lastMessage));
            }
        }
        return spannableStringBuilder;
    }

    public static void setText(MessageTextItemView messageTextItemView, TextMessageItem textMessageItem) {
        int i;
        String str;
        if (messageTextItemView == null || textMessageItem == null || !ChatArgHelper.checkMessage(textMessageItem.getMessage())) {
            return;
        }
        MsgItem msgItem = (MsgItem) textMessageItem.getMessage().getMessage();
        boolean z = false;
        if (SwitchManager.isEnable(Constant.CHAT_TRANSLATE_OP)) {
            msgItem.isOriginalLangByForce = false;
        }
        messageTextItemView.getContentView().setMovementMethod(LinkMovementMethod.getInstance());
        messageTextItemView.setOriginText();
        messageTextItemView.getContentView().setTag(msgItem);
        boolean zIsSupportDynamicTextBg = isSupportDynamicTextBg(msgItem);
        if (zIsSupportDynamicTextBg) {
            messageTextItemView.setContentTextColor(getDynamicTextBg(msgItem));
        } else {
            messageTextItemView.setContentTextColor(getDefaultColor());
        }
        if (RallyMessageHelper.isRallyMessage(msgItem) && RallyMessageHelper.isSupport()) {
            if (RallyMessageHelper.isExpire(msgItem)) {
                messageTextItemView.setContentTextColor(getExpireColor());
            } else {
                messageTextItemView.setContentTextColor(getDefaultColor());
            }
        }
        if (textMessageItem.isLeft()) {
            i = R.drawable.ecgnc_background_chat_bubble_left;
        } else {
            i = R.drawable.ecgnc_background_chat_bubble_right;
        }
        if (msgItem != null && msgItem.isBattleOfficialMsg() && (msgItem.channelType == 1002 || msgItem.channelType == 1003)) {
            boolean zIsSelfMsg = msgItem.isSelfMsg();
            if (ConfigManager.getInstance().needRTL()) {
                z = zIsSelfMsg;
            } else if (!zIsSelfMsg) {
                z = true;
            }
            if (!msgItem.isBattleOfficialMsg()) {
                str = "";
            } else if (z) {
                str = "chat_horn_left_bg";
            } else {
                str = "chat_horn_right_bg";
            }
            messageTextItemView.getContainer().setBackgroundResource(ResUtil.getId(ChatManager.getContext(), "drawable", str));
        } else if (CommonMessageHelper.hasBubbleImage(msgItem)) {
            String bubbleImage = CommonMessageHelper.getBubbleImage(msgItem);
            NinePatchHelper.getInstance().loadBubbleBackground(messageTextItemView.getContainer(), CommonMessageHelper.getBubbleName(msgItem), bubbleImage, i);
        } else if (zIsSupportDynamicTextBg) {
            NinePatchHelper.getInstance().loadBackground(messageTextItemView.getContainer(), msgItem.getCustomChatBgNormalName(), msgItem.getCustomChatBgPressedName(), i);
        } else {
            messageTextItemView.getContainer().setBackgroundResource(ResUtil.getId(ChatManager.getContext(), "drawable", getBackground(msgItem)));
        }
        setTranslate(messageTextItemView, msgItem);
    }

    private static boolean isTranslateButtonVisible(MsgItem msgItem) {
        if (msgItem == null || !TranslateHelper.isTranslateEnable(msgItem) || SwitchManager.isDisable(Constant.CHAT_TRANSLATE) || msgItem.canNotShowTranslateQuickActionMenu() || msgItem.neednotTranslate() || msgItem.isOriginalSameAsTargetLang()) {
            return false;
        }
        if (!ConfigManager.isAutoTranslateEnable() || !TranslateHelper.isAutoTranslateEnable(msgItem) || !TranslateHelper.hasTranslated(msgItem)) {
            return true;
        }
        if (TranslateHelper.isSameLang(ConfigManager.getInstance().gameLang, msgItem.originalLang)) {
            return SwitchManager.isEnable(Constant.CHAT_AUTO_TRANSLATE_BUTTON);
        }
        return false;
    }

    public static void setTranslate(final MessageTextItemView messageTextItemView, final MsgItem msgItem) {
        if (msgItem.isSelfMsg() || msgItem.isTipMsg() || messageTextItemView == null) {
            return;
        }
        if (TranslateHelper.hasTranslated(msgItem)) {
            setTranslateText(messageTextItemView, msgItem);
        }
        boolean zIsTranslateButtonVisible = isTranslateButtonVisible(msgItem);
        messageTextItemView.setTranslateButtonVisible(zIsTranslateButtonVisible);
        if (zIsTranslateButtonVisible) {
            messageTextItemView.getTranslateButton().setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.helper.TextMessageHelper.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    boolean zCanNotShowTranslateQuickActionMenu = msgItem.canNotShowTranslateQuickActionMenu();
                    boolean z = msgItem.canShowTranslateMsg() || (msgItem.isTranslatedByForce && !msgItem.isOriginalLangByForce);
                    if (zCanNotShowTranslateQuickActionMenu) {
                        return;
                    }
                    if (z) {
                        TextMessageHelper.setOriginText(messageTextItemView, msgItem);
                        return;
                    }
                    TextMessageHelper.setTranslateText(messageTextItemView, msgItem);
                    if (msgItem.isTranslateMsgValid() || !msgItem.isTranslateMsgValid() || view == null) {
                        return;
                    }
                    view.setVisibility(8);
                }
            });
        }
    }

    public static void setOriginText(MessageTextItemView messageTextItemView, MsgItem msgItem) {
        msgItem.hasTranslated = false;
        msgItem.isTranslatedByForce = false;
        msgItem.isOriginalLangByForce = true;
        messageTextItemView.setOriginText();
    }

    public static void setTranslateText(MessageTextItemView messageTextItemView, MsgItem msgItem) {
        if (msgItem.isTranslateMsgValid()) {
            msgItem.hasTranslated = true;
            msgItem.isTranslatedByForce = true;
            msgItem.hasTranslatedByForce = true;
            msgItem.isOriginalLangByForce = false;
            if (!isTranslateSame(msgItem)) {
                messageTextItemView.setTranslateText(msgItem.translateMsg, getTranslateTip(msgItem));
                return;
            } else {
                messageTextItemView.setTranslateButtonVisible(false);
                return;
            }
        }
        msgItem.isTranslating = true;
        translateMessage(messageTextItemView, msgItem);
    }

    private static void translateMessage(final MessageTextItemView messageTextItemView, final MsgItem msgItem) {
        messageTextItemView.setTag(com.elex.ecg.chatui.lib.R.id.tag_translate, msgItem);
        if (SwitchManager.isEnable(Constant.CHAT_TRANSLATE_URL_SWITCH)) {
            TranslateHelper.translate(msgItem, new Translate.Listener() { // from class: com.elex.ecg.chatui.helper.TextMessageHelper.2
                @Override // com.elex.chatservice.translate.Translate.Listener
                public void onTranslateComplete(TranslateEntry translateEntry, TranslateResult translateResult) {
                    msgItem.isTranslating = false;
                    msgItem.isOriginalLangByForce = false;
                    String translateTip = TextMessageHelper.getTranslateTip(msgItem);
                    if (!TextMessageHelper.isTranslateSame(msgItem) && translateResult != null) {
                        messageTextItemView.setTranslateTextOnUIThread(translateResult.getMessage(), translateTip);
                    } else {
                        messageTextItemView.setTranslateButtonVisibleOnUIThread(false);
                    }
                }

                @Override // com.elex.chatservice.translate.Translate.Listener
                public void onTranslateError(TranslateEntry translateEntry) {
                    msgItem.isTranslating = false;
                }
            });
        } else {
            TranslateManager.getInstance().loadTranslation(msgItem, new TranslateListener() { // from class: com.elex.ecg.chatui.helper.TextMessageHelper.3
                @Override // com.elex.chatservice.util.TranslateListener
                public void onTranslateFinish(String str) {
                    MsgItem msgItem2;
                    msgItem.isTranslating = false;
                    if (msgItem.canShowTranslateMsg() && TextMessageHelper.isTranslate(str) && (msgItem2 = (MsgItem) messageTextItemView.getTag(com.elex.ecg.chatui.lib.R.id.tag_translate)) != null && msgItem2.equals(msgItem)) {
                        msgItem.isOriginalLangByForce = false;
                        String translateTip = TextMessageHelper.getTranslateTip(msgItem);
                        if (!TextMessageHelper.isTranslateSame(msgItem)) {
                            messageTextItemView.setTranslateTextOnUIThread(str, translateTip);
                        } else {
                            messageTextItemView.setTranslateButtonVisibleOnUIThread(false);
                        }
                    }
                }
            });
        }
    }

    public static Spannable getText(Context context, TextView textView, IMessage iMessage) {
        try {
            if (!ChatArgHelper.checkMessage(iMessage)) {
                return null;
            }
            MsgItem msgItem = (MsgItem) iMessage.getMessage();
            return getText(context, textView, msgItem, msgItem.msg);
        } catch (Exception e) {
            SDKLog.e(TAG, "getText", e);
            return null;
        }
    }

    public static Spannable getText(Context context, TextView textView, IMessage iMessage, String str) {
        try {
            if (!ChatArgHelper.checkMessage(iMessage)) {
                throw new IllegalArgumentException("Message arg err!");
            }
            return getText(context, textView, (MsgItem) iMessage.getMessage(), str);
        } catch (Exception e) {
            Log.e(TAG, "getText", e);
            return null;
        }
    }

    private static Spannable getText(Context context, TextView textView, MsgItem msgItem, String str) {
        try {
            if (!CommonMessageHelper.isCommonMessage(msgItem) && !CommonMessageHelper.isGameShare(msgItem)) {
                MessageSpanList messageEntry = getMessageEntry(msgItem, str);
                if (messageEntry == null) {
                    return null;
                }
                msgItem.currentText = messageEntry.message;
                return getText(context, textView, msgItem, messageEntry);
            }
            return CommonMessageHelper.getMessageSpan(msgItem);
        } catch (Exception e) {
            SDKLog.e(TAG, "getText", e);
            return null;
        }
    }

    public static boolean isTranslateSame(MsgItem msgItem) {
        if (msgItem == null) {
            return false;
        }
        if (TranslateHelper.isSameLang(msgItem.originalLang, msgItem.translatedLang)) {
            return true;
        }
        return msgItem.translateMsg != null && msgItem.translateMsg.equals(msgItem.getOriginal());
    }

    private static int getExpireColor() {
        try {
            return SkinCompatResources.getColor(ChatManager.getContext(), R.color.ecg_chatui_chat_message_content_text_expire_color);
        } catch (Exception e) {
            SDKLog.e(TAG, "getExpireColor err:", e);
            return getDefaultColor();
        }
    }

    private static int getDefaultColor() {
        int i = R.color.ecg_chatui_chat_message_content_text_color_id;
        if (Build.VERSION.SDK_INT >= 23) {
            return ChatManager.getContext().getColor(i);
        }
        return ChatManager.getContext().getResources().getColor(i);
    }

    private static String getBackground(MsgItem msgItem) {
        if (msgItem == null) {
            return "";
        }
        boolean zIsSelfMsg = msgItem.isSelfMsg();
        if (!ConfigManager.getInstance().needRTL()) {
            zIsSelfMsg = !zIsSelfMsg;
        }
        if (isSystemMessage(msgItem)) {
            if (msgItem.isHornMessage() || msgItem.isStealFailedMessage()) {
                if (zIsSelfMsg) {
                    return "chat_horn_left_bg";
                }
                return "chat_horn_right_bg";
            }
            if (zIsSelfMsg) {
                return "chatsystem_left_bg";
            }
            return "chatsystem_right_bg";
        }
        if (msgItem.isBattleMsg()) {
            if (zIsSelfMsg) {
                return "chat_battle_left_bg";
            }
            return "chat_battle_right_bg";
        }
        if (msgItem.isKingMsg()) {
            if (zIsSelfMsg) {
                return "king_msg_left_bg";
            }
            return "king_msg_right_bg";
        }
        if (!msgItem.isSVIPMsg()) {
            if (zIsSelfMsg) {
                return "ecgnc_background_chat_bubble_left";
            }
            return "ecgnc_background_chat_bubble_right";
        }
        if (ChatServiceController.isNewYearStyleMsg) {
            if (zIsSelfMsg) {
                return "chat_newyear_left_bg_normal";
            }
            return "chat_newyear_right_bg_normal";
        }
        if (zIsSelfMsg) {
            return "chat_svip_left_bg";
        }
        return "chat_svip_right_bg";
    }

    private static boolean isSystemMessage(MsgItem msgItem) {
        if (SwitchManager.isEnable(Constant.CHAT_COMMON_MESSAGE_BUBBLE_OPT)) {
            return msgItem.isSystemMessage() && !msgItem.isCommonSysMsg();
        }
        return msgItem.isSystemMessage();
    }

    private static int getDynamicTextBg(MsgItem msgItem) {
        if (isSupportDynamicTextBg(msgItem)) {
            int customChatBgTextColor = msgItem.getCustomChatBgTextColor();
            if (msgItem.isChatBgTextColorValid()) {
                return customChatBgTextColor;
            }
            if (customChatBgTextColor != -1 && customChatBgTextColor != -2) {
                return customChatBgTextColor;
            }
            if (msgItem.getCustomChatBgId() == 16) {
                return Color.rgb(200, Opcodes.IFLE, 130);
            }
            if (msgItem.getCustomChatBgId() == 17) {
                return -730727;
            }
            if (msgItem.getCustomChatBgId() == 18) {
                return -474478;
            }
            if (msgItem.getCustomChatBgId() == 19) {
                return -5522471;
            }
            if (msgItem.getCustomChatBgId() == 20) {
                return -2571281;
            }
            if (msgItem.getCustomChatBgId() == 24) {
                return -4196883;
            }
        }
        return getDefaultColor();
    }

    private static boolean isSupportDynamicTextBg(MsgItem msgItem) {
        int msgItemType;
        if (msgItem == null || TextUtils.isEmpty(msgItem.getCustomChatBgNormalName()) || msgItem.isBattleOfficialMsg() || (!((msgItemType = msgItem.getMsgItemType(ChatManager.getContext())) == 0 || msgItemType == 6) || msgItem.isSystemMessage() || msgItem.isBattleMsg() || msgItem.isKingMsg())) {
            return false;
        }
        return (ChatServiceController.isNewYearStyleMsg && msgItem.isSVIPMsg()) ? false : true;
    }

    /* JADX WARN: Removed duplicated region for block: B:50:0x00fe A[PHI: r4 r5 r12
      0x00fe: PHI (r4v5 java.lang.String) = 
      (r4v1 java.lang.String)
      (r4v1 java.lang.String)
      (r4v1 java.lang.String)
      (r4v1 java.lang.String)
      (r4v6 java.lang.String)
     binds: [B:137:0x02c9, B:136:0x02bf, B:109:0x0212, B:104:0x0200, B:161:0x00fe] A[DONT_GENERATE, DONT_INLINE]
      0x00fe: PHI (r5v3 int) = (r5v0 int), (r5v0 int), (r5v0 int), (r5v0 int), (r5v4 int) binds: [B:137:0x02c9, B:136:0x02bf, B:109:0x0212, B:104:0x0200, B:161:0x00fe] A[DONT_GENERATE, DONT_INLINE]
      0x00fe: PHI (r12v33 java.lang.String) = 
      (r12v19 java.lang.String)
      (r12v21 java.lang.String)
      (r12v23 java.lang.String)
      (r12v24 java.lang.String)
      (r12v43 java.lang.String)
     binds: [B:137:0x02c9, B:136:0x02bf, B:109:0x0212, B:104:0x0200, B:161:0x00fe] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static com.elex.ecg.chatui.helper.MessageSpanList getMessageEntry(com.elex.chatservice.model.MsgItem r12, java.lang.String r13) {
        /*
            Method dump skipped, instruction units count: 856
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.ecg.chatui.helper.TextMessageHelper.getMessageEntry(com.elex.chatservice.model.MsgItem, java.lang.String):com.elex.ecg.chatui.helper.MessageSpanList");
    }

    private static Spannable getText(Context context, TextView textView, MsgItem msgItem, MessageSpanList messageSpanList) {
        Drawable drawable;
        int startPos;
        int iIndexOf;
        if (msgItem == null || messageSpanList == null || TextUtils.isEmpty(messageSpanList.message)) {
            return null;
        }
        String string = messageSpanList.message;
        if (msgItem.channelType == 0 && msgItem.inputAtList != null && !msgItem.inputAtList.isEmpty()) {
            Iterator<InputAtContent> it = msgItem.inputAtList.iterator();
            while (true) {
                if (!it.hasNext()) {
                    startPos = -1;
                    break;
                }
                InputAtContent next = it.next();
                if (next != null && next.isNpcAt()) {
                    startPos = next.getStartPos();
                    break;
                }
            }
            if (startPos >= 0 && (iIndexOf = string.indexOf(" ", startPos)) > startPos) {
                String strSubstring = string.substring(0, iIndexOf);
                String strSubstring2 = string.substring(iIndexOf);
                String strSubstring3 = string.substring(startPos, iIndexOf);
                if (strSubstring3.equals("@Agatha")) {
                    StringBuilder sb = new StringBuilder();
                    sb.append(strSubstring.replace(strSubstring3, "@" + LanguageManager.getNPCName()));
                    sb.append(strSubstring2);
                    string = sb.toString();
                }
            }
        }
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(string);
        Matcher matcher = sPattern.matcher(string);
        while (matcher.find()) {
            String strGroup = matcher.group();
            int iIndexOf2 = string.indexOf(strGroup);
            spannableStringBuilder.setSpan(new MessageClickSpan(strGroup.replaceAll("(:|：|: |： )", ",")), iIndexOf2, strGroup.length() + iIndexOf2, 33);
        }
        if (ChatServiceController.canShowSysIconInAdapter() && msgItem.isSystemMessage() && !msgItem.isHornMessage() && !msgItem.isStealFailedMessage()) {
            if (ConfigManager.getInstance().needRTL()) {
                drawable = context.getResources().getDrawable(com.elex.chatservice.R.drawable.sys_ar);
            } else {
                drawable = context.getResources().getDrawable(com.elex.chatservice.R.drawable.sys);
            }
            if (drawable != null) {
                adjustDrawable(drawable, textView);
                ImageSpan imageSpan = new ImageSpan(drawable, 1);
                spannableStringBuilder.insert(0, (CharSequence) "1");
                spannableStringBuilder.setSpan(imageSpan, 0, 1, 33);
            }
        }
        if ((msgItem.isBattleReport() || msgItem.isDetectReport()) && !UserManager.getInstance().getCurrentUser().allianceId.equals("")) {
            Drawable drawable2 = context.getResources().getDrawable(com.elex.chatservice.R.drawable.mail_battlereport);
            adjustDrawable(drawable2, textView);
            ImageSpan imageSpan2 = new ImageSpan(drawable2, 1);
            spannableStringBuilder.append((CharSequence) "1");
            String string2 = spannableStringBuilder.toString();
            spannableStringBuilder.setSpan(imageSpan2, string2.length() - 1 > 0 ? string2.length() - 1 : 0, string2.length(), 33);
        }
        if (msgItem.isEquipMessage()) {
            messageSpanList.appendColorSpan(spannableStringBuilder);
            Drawable drawable3 = context.getResources().getDrawable(com.elex.chatservice.R.drawable.equip_share);
            adjustDrawable(drawable3, textView);
            ImageSpan imageSpan3 = new ImageSpan(drawable3, 1);
            spannableStringBuilder.append((CharSequence) "1");
            String string3 = spannableStringBuilder.toString();
            spannableStringBuilder.setSpan(imageSpan3, string3.length() - 1 > 0 ? string3.length() - 1 : 0, string3.length(), 33);
        } else if (msgItem.isAllianceTaskMessage() || msgItem.isAllianceTreasureMessage() || RallyMessageHelper.isSupportOp(msgItem)) {
            messageSpanList.appendColorSpan(spannableStringBuilder);
        } else if (msgItem.isNeedParseDialog()) {
            if (msgItem.descriptionColorFragmentList != null) {
                String string4 = spannableStringBuilder.toString();
                for (int i = 0; i < msgItem.descriptionColorFragmentList.size(); i++) {
                    ColorFragment colorFragment = msgItem.descriptionColorFragmentList.get(i);
                    if (colorFragment != null && colorFragment.getColor() != 0 && StringUtils.isNotEmpty(colorFragment.getDialogExtra())) {
                        int iIndexOf3 = string4.indexOf(colorFragment.getDialogExtra());
                        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "txt", string4, "colorFragment.getDialogExtra()", colorFragment.getDialogExtra());
                        if (iIndexOf3 > -1) {
                            int length = colorFragment.getDialogExtra().length() + iIndexOf3;
                            if (length > string4.length()) {
                                length = string4.length();
                            }
                            spannableStringBuilder.setSpan(new MessageClickSpan("showGameLink|" + msgItem.actionArgs, msgItem.post), iIndexOf3, length, 33);
                            spannableStringBuilder.setSpan(new ForegroundColorSpan(colorFragment.getColor()), iIndexOf3, length, 33);
                        }
                    }
                }
            }
        } else if (msgItem.isAllianceAll()) {
            messageSpanList.appendColorSpan(spannableStringBuilder);
        }
        appendAtMessageSpan(msgItem, spannableStringBuilder);
        return spannableStringBuilder;
    }

    private static void appendAtMessageSpan(MsgItem msgItem, Spannable spannable) {
        if (msgItem == null || msgItem.inputAtList == null || spannable == null || !isSupportAtMessage(msgItem.channelType)) {
            return;
        }
        boolean z = false;
        for (InputAtContent inputAtContent : msgItem.inputAtList) {
            if (inputAtContent != null && !TextUtils.isEmpty(inputAtContent.getAtNameText())) {
                String string = spannable.toString();
                String atNameText = inputAtContent.getAtNameText();
                if (inputAtContent.isNpcAt()) {
                    atNameText = "@" + LanguageManager.getNPCName() + " ";
                }
                if (atNameText.endsWith(" ")) {
                    atNameText = atNameText.substring(0, atNameText.length() - 1);
                }
                int startPos = inputAtContent.getStartPos();
                if (z) {
                    startPos += LanguageManager.getNPCName().length() - 6;
                }
                if (startPos < 0) {
                    startPos = 0;
                }
                int length = atNameText.length() + startPos;
                if (string.length() > startPos && string.length() >= length) {
                    String strSubstring = string.substring(startPos, length);
                    if (StringUtils.isNotEmpty(strSubstring) && strSubstring.equals(atNameText)) {
                        spannable.setSpan(new ForegroundColorSpan(-16270846), startPos, length, 33);
                    }
                }
                if (!z && ChatServiceController.isInCountryOrSysCountryChannel() && inputAtContent.isNpcAt()) {
                    z = true;
                }
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static String getTranslateTip(MsgItem msgItem) {
        if (msgItem == null) {
            return null;
        }
        String originalLangByKey = msgItem.originalLang;
        String[] strArrSplit = originalLangByKey.split(",");
        for (int i = 0; i < strArrSplit.length; i++) {
            if (StringUtils.isNotEmpty(strArrSplit[i])) {
                originalLangByKey = LanguageManager.getOriginalLangByKey(strArrSplit[i]);
                if (!originalLangByKey.startsWith("lang.")) {
                    break;
                }
            }
        }
        if (TextUtils.isEmpty(originalLangByKey)) {
            return null;
        }
        return LanguageManager.getLangByKey(LanguageKeys.TIP_TRANSLATED_BY, originalLangByKey) + " ";
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static boolean isTranslate(String str) {
        return (TextUtils.isEmpty(str) || str.startsWith("{\"code\":{")) ? false : true;
    }

    private static void adjustDrawable(Drawable drawable, TextView textView) {
        if (drawable == null || textView == null) {
            return;
        }
        double lineHeight = ((double) textView.getLineHeight()) / ((double) drawable.getIntrinsicHeight());
        drawable.setBounds(0, 0, (int) (((double) drawable.getIntrinsicWidth()) * lineHeight), (int) (((double) drawable.getIntrinsicHeight()) * lineHeight));
    }
}
