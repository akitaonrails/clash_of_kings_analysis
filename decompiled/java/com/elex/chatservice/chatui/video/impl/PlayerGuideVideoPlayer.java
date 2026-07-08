package com.elex.chatservice.chatui.video.impl;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import com.elex.chatservice.chatui.video.IVideoInfo;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.ndk.ECGNativeJniWrapper;

/* JADX INFO: loaded from: classes.dex */
public class PlayerGuideVideoPlayer extends BaseVideoPlayer {
    private final String TAG = "PlayerGuideVideoPlayer";

    public enum PGVideoCode {
        UNKNOW("Unknow", 0),
        SWITCHOFF("SwitchOff", 1),
        VIDEO_NOT_FOUND("Video lost", 2),
        COMPLETE("Video play finish", 3),
        USER_SKIPED("User skiped", 4);

        public int code;
        public String reason;

        PGVideoCode(String str, int i) {
            this.reason = str;
            this.code = i;
        }
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoPlayer, com.elex.chatservice.chatui.video.IVideoPlayer
    public void showVideo(Activity activity, IVideoInfo iVideoInfo) {
        super.showVideo(activity, iVideoInfo);
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoPlayer, com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayPrepared() {
        super.onPlayPrepared();
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoPlayer, com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayStart() {
        super.onPlayStart();
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoPlayer, com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayStop() {
        AlertDialog.Builder builder = new AlertDialog.Builder(this.mActivity);
        builder.setMessage(LanguageManager.getLangByKey(LanguageKeys.SKIP_DIALOG_CONTENT));
        builder.setPositiveButton(LanguageManager.getLangByKey(LanguageKeys.SKIP_DIALOG_CONFIRM), new DialogInterface.OnClickListener() { // from class: com.elex.chatservice.chatui.video.impl.PlayerGuideVideoPlayer.1
            @Override // android.content.DialogInterface.OnClickListener
            public void onClick(DialogInterface dialogInterface, int i) {
                PlayerGuideVideoPlayer.this.release();
                ECGNativeJniWrapper.playNewPlayerGuideVideoFinish(PGVideoCode.USER_SKIPED.code);
            }
        });
        builder.setNegativeButton(LanguageManager.getLangByKey(LanguageKeys.SKIP_DIALOG_CANCEL), new DialogInterface.OnClickListener() { // from class: com.elex.chatservice.chatui.video.impl.PlayerGuideVideoPlayer.2
            @Override // android.content.DialogInterface.OnClickListener
            public void onClick(DialogInterface dialogInterface, int i) {
                dialogInterface.cancel();
                if (PlayerGuideVideoPlayer.this.mPlayerView != null) {
                    PlayerGuideVideoPlayer.this.mPlayerView.onResume();
                }
            }
        });
        builder.show();
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoPlayer, com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayError() {
        super.onPlayError();
        ECGNativeJniWrapper.playNewPlayerGuideVideoFinish(PGVideoCode.UNKNOW.code);
    }

    @Override // com.elex.chatservice.chatui.video.impl.BaseVideoPlayer, com.elex.chatservice.view.video.VideoPlayListener
    public void onPlayComplete() {
        super.onPlayComplete();
        ECGNativeJniWrapper.playNewPlayerGuideVideoFinish(PGVideoCode.COMPLETE.code);
    }
}
