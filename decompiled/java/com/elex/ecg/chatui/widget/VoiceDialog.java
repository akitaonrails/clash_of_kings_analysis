package com.elex.ecg.chatui.widget;

import android.app.AlertDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.graphics.drawable.Drawable;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.TextView;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import skin.support.content.res.SkinCompatResources;

/* JADX INFO: loaded from: classes3.dex */
public class VoiceDialog extends AlertDialog {
    private TextView mVoiceContentView;
    private ImageView mVoiceIconView;
    private TextView mVoicePopupView;

    public VoiceDialog(Context context) {
        super(context);
    }

    public VoiceDialog(Context context, int i) {
        super(context, i);
    }

    protected VoiceDialog(Context context, boolean z, DialogInterface.OnCancelListener onCancelListener) {
        super(context, z, onCancelListener);
    }

    @Override // android.app.AlertDialog, android.app.Dialog
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        initView();
    }

    private void initView() {
        setContentView(LayoutInflater.from(getContext()).inflate(R.layout.ecg_chatui_chat_voice_popup_layout, (ViewGroup) null));
        this.mVoiceIconView = (ImageView) findViewById(R.id.voice_popup_window_icon);
        this.mVoiceContentView = (TextView) findViewById(R.id.voice_popup_window_content);
        this.mVoicePopupView = (TextView) findViewById(R.id.voice_popup_window_tip);
    }

    public void showVoice() {
        if (!isShowing()) {
            show();
        }
        setTip(LanguageManager.getLangKey(LanguageKey.KEY_SWIPE_UP_CANCEL));
    }

    public void showShortTip() {
        setTip(LanguageManager.getLangKey(LanguageKey.KEY_TALK_SHORT_TIP));
        setVoiceIcon(SkinCompatResources.getDrawable(getContext(), com.elex.ecg.chatui.skin.R.drawable.ecgnc_background_voice_record_mark));
    }

    public void showLongTip() {
        setTip(LanguageManager.getLangKey(LanguageKey.KEY_TALK_LONG_TIP));
        setVoiceIcon(SkinCompatResources.getDrawable(getContext(), com.elex.ecg.chatui.skin.R.drawable.ecgnc_background_voice_record_mark));
    }

    public void showCountdown(int i) {
        ImageView imageView = this.mVoiceIconView;
        if (imageView != null) {
            imageView.setImageDrawable(SkinCompatResources.getDrawable(getContext(), com.elex.ecg.chatui.skin.R.drawable.ecgnc_background_voice_record_counttime));
        }
        TextView textView = this.mVoiceContentView;
        if (textView != null) {
            textView.setText(i + "");
            this.mVoiceContentView.setVisibility(0);
        }
    }

    public void updateVoiceVolume(int i) {
        setVoiceIcon(SkinCompatResources.getDrawable(getContext(), getBackgroundDrawableId(i)));
    }

    private void setTip(String str) {
        TextView textView = this.mVoicePopupView;
        if (textView != null) {
            textView.setText(str);
        }
    }

    private void setVoiceIcon(Drawable drawable) {
        ImageView imageView = this.mVoiceIconView;
        if (imageView != null) {
            imageView.setImageDrawable(drawable);
        }
        TextView textView = this.mVoiceContentView;
        if (textView != null) {
            textView.setVisibility(8);
        }
    }

    private int getBackgroundDrawableId(int i) {
        switch (i) {
            case 0:
                return com.elex.ecg.chatui.skin.R.drawable.ecgnc_animation_record_voice_01;
            case 1:
                return com.elex.ecg.chatui.skin.R.drawable.ecgnc_animation_record_voice_02;
            case 2:
                return com.elex.ecg.chatui.skin.R.drawable.ecgnc_animation_record_voice_03;
            case 3:
                return com.elex.ecg.chatui.skin.R.drawable.ecgnc_animation_record_voice_04;
            case 4:
                return com.elex.ecg.chatui.skin.R.drawable.ecgnc_animation_record_voice_05;
            case 5:
                return com.elex.ecg.chatui.skin.R.drawable.ecgnc_animation_record_voice_06;
            case 6:
                return com.elex.ecg.chatui.skin.R.drawable.ecgnc_animation_record_voice_07;
            default:
                return com.elex.ecg.chatui.skin.R.drawable.ecgnc_animation_record_voice_01;
        }
    }
}
