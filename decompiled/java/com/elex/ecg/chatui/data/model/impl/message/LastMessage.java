package com.elex.ecg.chatui.data.model.impl.message;

import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.helper.LordShowdownHelper;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.util.CrossServiceChatHelper;

/* JADX INFO: loaded from: classes3.dex */
public class LastMessage extends Message {
    public LastMessage(MsgItem msgItem) {
        super(msgItem);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.message.BaseMessage, com.elex.ecg.chatui.data.model.IMessage
    public String getContent() {
        if (this.message == null) {
            return "";
        }
        if (this.message.isAudioMessage() || this.message.isVoiceMessage()) {
            return "[" + LanguageManager.getLangByKey(LanguageKeys.TIP_AUDIO) + "]";
        }
        if (this.message.isNewEmojMsg()) {
            return this.message.parseNewEmojName();
        }
        if (this.message.isMemberAttributeMsg()) {
            return CrossServiceChatHelper.getMemberAttribute(this.message).toString();
        }
        if (CommonMessageHelper.isCommonMessage(this.message) || CommonMessageHelper.isGameShare(this.message)) {
            return CommonMessageHelper.getMessageContent(this.message);
        }
        if (this.message.isLordShowdownMessage()) {
            return LordShowdownHelper.getContent(this.message);
        }
        return super.getContent();
    }
}
