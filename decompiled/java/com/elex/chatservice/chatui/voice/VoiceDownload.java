package com.elex.chatservice.chatui.voice;

import android.text.TextUtils;
import com.elex.chatservice.chatui.file.FileMD5;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.ChatFileManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.thread.ThreadExecutorWrapper;
import java.io.File;
import java.util.UUID;

/* JADX INFO: loaded from: classes.dex */
public class VoiceDownload {
    private static final String TAG = "VoiceDownload";

    public static void downloadVoiceAsyn(final MsgItem msgItem, final String str, final int i) {
        ThreadExecutorWrapper.executeTask(new Runnable() { // from class: com.elex.chatservice.chatui.voice.VoiceDownload$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                VoiceDownload.downloadVoice(msgItem, str, i);
            }
        });
    }

    public static void downloadVoice(final MsgItem msgItem, final String str, final int i) {
        try {
            if (needDownload(msgItem, str, i)) {
                if (TextUtils.isEmpty(msgItem.localUuid)) {
                    msgItem.localUuid = UUID.randomUUID().toString();
                }
                ChatFileManager.getInstance().downloadVoice(msgItem.mediaUrl, msgItem.mediaMd5, msgItem.localUuid, new ChatFileManager.FileDownloadListener() { // from class: com.elex.chatservice.chatui.voice.VoiceDownload.1
                    @Override // com.elex.chatservice.chatui.mamager.ChatFileManager.FileDownloadListener
                    public void onDownloadComplete(String str2, String str3) {
                        VoiceDownload.onDownloadVoiceSuccess(msgItem, str2, str, i);
                    }

                    @Override // com.elex.chatservice.chatui.mamager.ChatFileManager.FileDownloadListener
                    public void onDownloadError(String str2, String str3) {
                        SDKLog.d(VoiceDownload.TAG, "onDownloadError message:" + str2);
                    }
                });
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "downloadVoice err:", e);
        }
    }

    private static boolean needDownload(MsgItem msgItem, String str, int i) {
        if (msgItem == null || !msgItem.isVoiceMessage() || TextUtils.isEmpty(msgItem.mediaUrl)) {
            return false;
        }
        if (TextUtils.isEmpty(msgItem.localFilePath)) {
            return true;
        }
        if (new File(msgItem.localFilePath).exists()) {
            return !FileMD5.checkMD5(msgItem.mediaMd5, r2);
        }
        return true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void onDownloadVoiceSuccess(MsgItem msgItem, String str, String str2, int i) {
        try {
            SDKLog.e(TAG, "onDownloadVoiceSuccess filePath:" + str);
            ChatChannel channel = ChannelManager.getInstance().getChannel(i, str2);
            msgItem.localFilePath = str;
            DBManager.getInstance().updateMessage(msgItem, channel.getChatTable());
        } catch (Exception e) {
            SDKLog.e(TAG, "onDownloadVoiceSuccess err:", e);
        }
    }
}
