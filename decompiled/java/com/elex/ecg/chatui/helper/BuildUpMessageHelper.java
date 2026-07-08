package com.elex.ecg.chatui.helper;

import android.content.Context;
import android.graphics.drawable.Drawable;
import android.util.Pair;
import android.widget.TextView;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.helper.RallyMessageHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.TimeManager;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.data.model.impl.message.BuildUpMessage;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.skin.R;
import com.elex.ecg.chatui.utils.TimeUtils;
import com.elex.ecg.chatui.viewmodel.impl.message.BuildUpMessageItem;
import skin.support.content.res.SkinCompatResources;

/* JADX INFO: loaded from: classes3.dex */
public class BuildUpMessageHelper {
    private static final String TAG = "BuildUpMessageHelper";
    protected BuildUpMessageHelper helper;
    protected BuildUpMessageItem messageItem;
    protected MsgItem msgItem;

    public void setMessageItem(BuildUpMessageItem buildUpMessageItem) {
        this.messageItem = buildUpMessageItem;
        if (check()) {
            MsgItem msgItem = (MsgItem) buildUpMessageItem.getMessage().getMessage();
            this.msgItem = msgItem;
            if (msgItem != null && msgItem.isGameShareMessage()) {
                this.helper = new CBuildUpMessageHelper();
            } else {
                this.helper = new RBuildUpMessageHelper();
            }
            this.helper.setMessageItem(buildUpMessageItem, this.msgItem);
        }
    }

    protected void setMessageItem(BuildUpMessageItem buildUpMessageItem, MsgItem msgItem) {
        this.messageItem = buildUpMessageItem;
        this.msgItem = msgItem;
    }

    public CharSequence getTitle(boolean z) {
        BuildUpMessageHelper buildUpMessageHelper = this.helper;
        if (buildUpMessageHelper != null) {
            return buildUpMessageHelper.getTitle(z);
        }
        return "";
    }

    public CharSequence getContent(Context context, TextView textView, IMessage iMessage) {
        BuildUpMessageHelper buildUpMessageHelper = this.helper;
        if (buildUpMessageHelper != null) {
            return buildUpMessageHelper.getContent(context, textView, iMessage);
        }
        return "";
    }

    public boolean isSupportExpire() {
        BuildUpMessageHelper buildUpMessageHelper = this.helper;
        if (buildUpMessageHelper != null) {
            return buildUpMessageHelper.isSupportExpire();
        }
        return false;
    }

    public boolean isExpire() {
        BuildUpMessageHelper buildUpMessageHelper = this.helper;
        if (buildUpMessageHelper != null) {
            return buildUpMessageHelper.isExpire();
        }
        return false;
    }

    public CharSequence getExpireTip(boolean z) {
        BuildUpMessageHelper buildUpMessageHelper = this.helper;
        if (buildUpMessageHelper != null) {
            return buildUpMessageHelper.getExpireTip(z);
        }
        return "";
    }

    public int getExpireDuration() {
        BuildUpMessageHelper buildUpMessageHelper = this.helper;
        if (buildUpMessageHelper != null) {
            return buildUpMessageHelper.getExpireDuration();
        }
        return 0;
    }

    public int getTextColor(Context context, boolean z) {
        BuildUpMessageHelper buildUpMessageHelper = this.helper;
        if (buildUpMessageHelper != null) {
            return buildUpMessageHelper.getTextColor(context, z);
        }
        return getTextColorInner(context, z);
    }

    public Pair<Drawable, Drawable> getBackground(Context context, boolean z) {
        BuildUpMessageHelper buildUpMessageHelper = this.helper;
        if (buildUpMessageHelper != null) {
            return buildUpMessageHelper.getBackground(context, z);
        }
        return getBackgroundInner(context, z);
    }

    protected int getTextColorInner(Context context, boolean z) {
        if (z) {
            return SkinCompatResources.getColor(context, R.color.ecg_chatui_chat_message_build_up_gray_text_color);
        }
        return SkinCompatResources.getColor(context, R.color.ecg_chatui_chat_message_build_up_text_color);
    }

    protected Pair<Drawable, Drawable> getBackgroundInner(Context context, boolean z) {
        int i;
        Drawable background;
        int i2;
        Drawable background2;
        int i3;
        int i4;
        if (this.messageItem.isReceive()) {
            if (z) {
                i3 = R.drawable.ecg_background_chat_build_up_gray_left_top;
            } else {
                i3 = R.drawable.ecg_background_chat_build_up_left_top;
            }
            background = getBackground(context, i3);
            if (z) {
                i4 = R.drawable.ecg_background_chat_build_up_gray_left_bottom;
            } else {
                i4 = R.drawable.ecg_background_chat_build_up_left_bottom;
            }
            background2 = getBackground(context, i4);
        } else {
            if (z) {
                i = R.drawable.ecg_background_chat_build_up_gray_right_top;
            } else {
                i = R.drawable.ecg_background_chat_build_up_right_top;
            }
            background = getBackground(context, i);
            if (z) {
                i2 = R.drawable.ecg_background_chat_build_up_gray_right_bottom;
            } else {
                i2 = R.drawable.ecg_background_chat_build_up_right_bottom;
            }
            background2 = getBackground(context, i2);
        }
        return new Pair<>(background, background2);
    }

    protected Drawable getBackground(Context context, int i) {
        return SkinCompatResources.getDrawable(context, i);
    }

    protected boolean check() {
        BuildUpMessage buildUpMessage;
        BuildUpMessageItem buildUpMessageItem = this.messageItem;
        if (buildUpMessageItem == null || buildUpMessageItem.getMessage() == null || !(this.messageItem.getMessage() instanceof BuildUpMessage) || (buildUpMessage = (BuildUpMessage) this.messageItem.getMessage()) == null || buildUpMessage.getMessage() == null) {
            return false;
        }
        return buildUpMessage.getMessage() instanceof MsgItem;
    }

    static class RBuildUpMessageHelper extends BuildUpMessageHelper {
        private RallyMessageHelper.BuildUpExtra buildUpExtra;

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public boolean isSupportExpire() {
            return true;
        }

        RBuildUpMessageHelper() {
        }

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public void setMessageItem(BuildUpMessageItem buildUpMessageItem, MsgItem msgItem) {
            super.setMessageItem(buildUpMessageItem, msgItem);
            if (check()) {
                this.buildUpExtra = RallyMessageHelper.BuildUpExtra.parse(msgItem.attachmentId);
            }
        }

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public CharSequence getTitle(boolean z) {
            return LanguageManager.getLangKey(LanguageKey.KEY_BUILD_UP);
        }

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public CharSequence getContent(Context context, TextView textView, IMessage iMessage) {
            return TextMessageHelper.getText(context, textView, iMessage);
        }

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public CharSequence getExpireTip(boolean z) {
            if (z) {
                return LanguageManager.getLangKey(LanguageKey.KEY_BUILD_UP_EXPIRE);
            }
            return TimeUtils.formatDuration(getExpireDuration() * 1000);
        }

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public boolean isExpire() {
            return isSupportExpire() && getExpireDuration() <= 0;
        }

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public int getExpireDuration() {
            RallyMessageHelper.BuildUpExtra buildUpExtra = this.buildUpExtra;
            if (buildUpExtra != null) {
                return buildUpExtra.getEndTime() - TimeManager.getInstance().getCurrentTime();
            }
            return 0;
        }
    }

    static class CBuildUpMessageHelper extends BuildUpMessageHelper {
        CBuildUpMessageHelper() {
        }

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public CharSequence getTitle(boolean z) {
            return CommonMessageHelper.getMessageTitleSpan(this.msgItem, z);
        }

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public CharSequence getContent(Context context, TextView textView, IMessage iMessage) {
            return CommonMessageHelper.getMessageSpan(this.msgItem);
        }

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public CharSequence getExpireTip(boolean z) {
            if (z) {
                return LanguageManager.getLangKey(LanguageKey.KEY_BUILD_UP_EXPIRE);
            }
            return CommonMessageHelper.getExpireTip(this.msgItem);
        }

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public boolean isSupportExpire() {
            return CommonMessageHelper.isSupportExpire(this.msgItem);
        }

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public boolean isExpire() {
            return isSupportExpire() && getExpireDuration() <= 0;
        }

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public int getExpireDuration() {
            return CommonMessageHelper.getExpireDuration(this.msgItem);
        }

        @Override // com.elex.ecg.chatui.helper.BuildUpMessageHelper
        public Pair<Drawable, Drawable> getBackground(Context context, boolean z) {
            String string;
            String string2;
            try {
                if (CommonMessageHelper.hasBubbleImage(this.msgItem)) {
                    String bubbleImage = CommonMessageHelper.getBubbleImage(this.msgItem);
                    String str = "_gray";
                    if (this.messageItem.isReceive()) {
                        StringBuilder sb = new StringBuilder();
                        sb.append(bubbleImage);
                        sb.append(z ? "_gray" : "");
                        sb.append("_left_top");
                        string = sb.toString();
                        StringBuilder sb2 = new StringBuilder();
                        sb2.append(bubbleImage);
                        if (!z) {
                            str = "";
                        }
                        sb2.append(str);
                        sb2.append("_left_bottom");
                        string2 = sb2.toString();
                    } else {
                        StringBuilder sb3 = new StringBuilder();
                        sb3.append(bubbleImage);
                        sb3.append(z ? "_gray" : "");
                        sb3.append("_right_top");
                        string = sb3.toString();
                        StringBuilder sb4 = new StringBuilder();
                        sb4.append(bubbleImage);
                        if (!z) {
                            str = "";
                        }
                        sb4.append(str);
                        sb4.append("_right_bottom");
                        string2 = sb4.toString();
                    }
                    return new Pair<>(getBackground(context, UIManager.getDrawableId(string)), getBackground(context, UIManager.getDrawableId(string2)));
                }
                return super.getBackground(context, z);
            } catch (Exception e) {
                SDKLog.e(BuildUpMessageHelper.TAG, "getBackground err:", e);
                return getBackgroundInner(context, z);
            }
        }
    }
}
