package com.elex.ecg.chatui.viewmodel.impl.conversation;

import android.text.Spannable;
import android.text.SpannableString;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.skin.R;
import com.elex.ecg.chatui.widget.AvatarView;

/* JADX INFO: loaded from: classes3.dex */
public class BattleItem extends BaseConversationItem {
    @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
    public boolean isCountry() {
        return true;
    }

    public BattleItem(IConversation iConversation) {
        super(iConversation);
    }

    public BattleItem(IConversation iConversation, boolean z) {
        super(iConversation, z);
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
    public Spannable getTitle() {
        return new SpannableString(getBattleTitle());
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IAvatarView
    public void setAvatar(AvatarView avatarView) {
        if (avatarView != null) {
            avatarView.setIconResource(R.drawable.ecgnc_icon_country_channel);
        }
    }

    public static String getBattleTitle() {
        if (ChatServiceController.isInAncientSencen()) {
            return LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD_ANCIENT);
        }
        if (ChatServiceController.isInDragonSencen()) {
            return LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD_DRAGON);
        }
        if (ChatServiceController.serverType == 15) {
            return LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD_DESPOT);
        }
        if (ChatServiceController.serverType == 17) {
            return LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD_EMPIRE);
        }
        if (ChatServiceController.serverType == 9) {
            return LanguageManager.getLangByKey(LanguageKeys.BATTLE_NEUTRAL);
        }
        if (ChatServiceController.getInstance().isInKingdomBattleField()) {
            return LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD_KINGDOM);
        }
        if (ChatServiceController.getInstance().needShowBattleTipLayout()) {
            return LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD);
        }
        if (ChatServiceController.canEnterDragonObserverRoom()) {
            return LanguageManager.getLangByKey(LanguageKeys.DRAGON_OBSERVER_CHAT_ROOM);
        }
        if (ChatServiceController.isMysteriousSea() || ChatServiceController.isMysteriousSeaNew()) {
            return LanguageManager.getLangByKey(LanguageKeys.KEY_MYSTERIOUS_SEA);
        }
        if (ChatServiceController.isWorldChampionship()) {
            return LanguageManager.getLangByKey(LanguageKeys.KEY_WORLD_CHAMPIONSHIP);
        }
        return LanguageManager.getLangByKey(LanguageKeys.BATTLE_FIELD);
    }
}
