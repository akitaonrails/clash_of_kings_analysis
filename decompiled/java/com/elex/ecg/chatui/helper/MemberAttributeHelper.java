package com.elex.ecg.chatui.helper;

import android.app.Activity;
import android.content.Context;
import android.text.Spannable;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.style.ForegroundColorSpan;
import android.util.Log;
import com.elex.chatservice.controller.CrossServiceChatManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.util.CrossServiceChatHelper;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.skin.R;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import skin.support.content.res.SkinCompatResources;

/* JADX INFO: loaded from: classes3.dex */
public class MemberAttributeHelper {
    private static final String TAG = "MemberAttributeHelper";

    public static Spannable getCrossGroupName(Context context, IConversationView iConversationView) {
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder();
        try {
            String creatorName = CrossServiceChatHelper.getCreatorName((ChatChannel) iConversationView.getConversation().getConversation());
            spannableStringBuilder.append((CharSequence) creatorName);
            SkinCompatResources.getInstance();
            spannableStringBuilder.setSpan(new ForegroundColorSpan(SkinCompatResources.getColor(context, R.color.ecg_chatui_chat_cross_group_settings_text_color_id)), 0, creatorName.length(), 33);
            spannableStringBuilder.append((CharSequence) LanguageManager.getLangByKey(LanguageKeys.JOIN_CROSS_SERVICE_GROUP));
        } catch (Exception e) {
            Log.e(TAG, "getCrossGroupName", e);
        }
        return spannableStringBuilder;
    }

    public static void showCrossServiceSetting(Context context, IConversationView iConversationView) {
        try {
            String allianceId = CrossServiceChatHelper.getAllianceId((ChatChannel) iConversationView.getConversation().getConversation());
            boolean z = context instanceof Activity;
            CrossServiceChatManager.getInstance();
            CrossServiceChatManager.showCrossServiceSetting((Activity) context, allianceId);
        } catch (Exception e) {
            Log.e(TAG, "showCrossServiceSetting", e);
        }
    }

    public static Spannable getAttributeTitle(IMessage iMessage) {
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder();
        try {
            IFriend sender = iMessage.getSender();
            if (sender != null && !TextUtils.isEmpty(sender.getFriendId())) {
                spannableStringBuilder.append((CharSequence) CrossServiceChatHelper.getCrossServiceAttributeTitle(UserManager.getInstance().getUser(sender.getFriendId())));
            }
        } catch (Exception e) {
            Log.e(TAG, "getAttributeTitle", e);
        }
        return spannableStringBuilder;
    }

    public static Spannable getAttributeContent(IMessage iMessage, boolean z) {
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder();
        try {
            MsgItem msgItem = (MsgItem) iMessage.getMessage();
            if (z) {
                spannableStringBuilder.append((CharSequence) CrossServiceChatHelper.getMemberAttribute(msgItem));
            } else {
                spannableStringBuilder.append((CharSequence) CrossServiceChatHelper.getMemberAttribute(msgItem, 4));
            }
        } catch (Exception e) {
            Log.e(TAG, "getAttributeContent", e);
        }
        return spannableStringBuilder;
    }
}
