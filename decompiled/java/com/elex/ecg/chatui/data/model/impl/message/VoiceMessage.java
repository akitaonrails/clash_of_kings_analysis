package com.elex.ecg.chatui.data.model.impl.message;

import android.text.TextUtils;
import com.elex.chatservice.chatui.voice.VoiceDownload;
import com.elex.chatservice.model.MsgItem;
import java.io.File;

/* JADX INFO: loaded from: classes3.dex */
public class VoiceMessage extends BaseMessage {
    @Override // com.elex.ecg.chatui.data.model.impl.message.BaseMessage, com.elex.ecg.chatui.data.model.IMessage
    public boolean isExpire() {
        return false;
    }

    public VoiceMessage(MsgItem msgItem) {
        super(msgItem);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.message.BaseMessage, com.elex.ecg.chatui.data.model.IMessage
    public boolean isValid() {
        try {
            String localPath = getLocalPath();
            if (TextUtils.isEmpty(localPath)) {
                return false;
            }
            File file = new File(localPath);
            if (file.exists()) {
                return file.isFile();
            }
            return false;
        } catch (Exception unused) {
            return false;
        }
    }

    @Override // com.elex.ecg.chatui.data.model.impl.message.BaseMessage, com.elex.ecg.chatui.data.model.IMessage
    public boolean isClick() {
        return this.message != null && this.message.isClicked;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.message.BaseMessage, com.elex.ecg.chatui.data.model.IMessage
    public int getDuration() {
        if (this.message == null) {
            return 0;
        }
        return this.message.mediaDuration;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.message.BaseMessage, com.elex.ecg.chatui.data.model.IMessage
    public void prepare() {
        super.prepare();
        if (!isValid() || this.message.chatChannel == null) {
            return;
        }
        VoiceDownload.downloadVoiceAsyn(this.message, this.message.chatChannel.channelID, this.message.chatChannel.channelType);
    }
}
