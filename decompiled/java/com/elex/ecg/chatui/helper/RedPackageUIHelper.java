package com.elex.ecg.chatui.helper;

import android.content.Context;
import android.graphics.drawable.Drawable;
import android.text.Spannable;
import android.text.SpannableString;
import android.text.TextUtils;
import android.util.Log;
import android.widget.TextView;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.view.dialog.DialogHelper;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.skin.R;
import com.elex.ecg.chatui.viewmodel.impl.message.RedPackageMessageItem;
import skin.support.content.res.SkinCompatResources;

/* JADX INFO: loaded from: classes3.dex */
public class RedPackageUIHelper {
    private static final String RED_PACKAGE_CLICK_ICON = "ecgnc_icon_chat_red_envelope_%s_clicked";
    private static final String RED_PACKAGE_ICON = "ecgnc_icon_chat_red_envelope_%s";
    private static final String TAG = "RedPackageUIHelper";

    public static int getRedPackageState(RedPackageMessageItem redPackageMessageItem) {
        if (SwitchManager.isDisable(Constant.CHAT_RED_PACKAGE_STATUS)) {
            return 1;
        }
        if (redPackageMessageItem == null || redPackageMessageItem.getMessage() == null) {
            return 3;
        }
        IMessage message = redPackageMessageItem.getMessage();
        if (message.getMessage() instanceof MsgItem) {
            return getRedPackageState((MsgItem) message.getMessage());
        }
        return 3;
    }

    public static int getRedPackageState(MsgItem msgItem) {
        if (SwitchManager.isEnable(Constant.CHAT_UNREAD_RED_ENVELOPE)) {
            msgItem.handleRedPackageFinishState();
        }
        return msgItem.messageState;
    }

    public static Spannable getTitle(Context context, TextView textView, RedPackageMessageItem redPackageMessageItem) {
        if (redPackageMessageItem == null || redPackageMessageItem.getMessage() == null) {
            return new SpannableString(getDefaultTitle());
        }
        IMessage message = redPackageMessageItem.getMessage();
        if (!(message.getMessage() instanceof MsgItem)) {
            return new SpannableString(getDefaultTitle());
        }
        MsgItem msgItem = (MsgItem) message.getMessage();
        if (!TextUtils.isEmpty(msgItem.mediaUrl)) {
            String langKey = LanguageManager.getLangKey(msgItem.mediaUrl);
            String langKey2 = LanguageManager.getLangKey("default");
            if (!TextUtils.isEmpty(langKey) && !langKey.equals(langKey2)) {
                return new SpannableString(langKey);
            }
        }
        if (!TextUtils.isEmpty(msgItem.msg) && !TextUtils.isEmpty(msgItem.msg.trim())) {
            return TextMessageHelper.getText(context, textView, redPackageMessageItem.getMessage());
        }
        return new SpannableString(getDefaultTitle());
    }

    private static String getDefaultTitle() {
        return LanguageManager.getLangKey("104973", LanguageManager.getLangKey("104983"));
    }

    public static int getBackgroundResId(boolean z, int i) {
        if (i == 1) {
            if (z) {
                return R.drawable.ecgnc_background_chat_bubble_red_package_right;
            }
            return R.drawable.ecgnc_background_chat_bubble_red_package_left;
        }
        if (z) {
            return R.drawable.ecgnc_background_chat_bubble_red_package_right_expire;
        }
        return R.drawable.ecgnc_background_chat_bubble_red_package_left_expire;
    }

    public static int getColorResId(int i) {
        if (i == 1) {
            return R.color.ecg_chatui_chat_message_red_package_title_text_color;
        }
        return R.color.ecg_chatui_chat_message_red_package_title_expire_text_color;
    }

    public static Drawable getIcon(RedPackageMessageItem redPackageMessageItem, int i) {
        if (SwitchManager.isDisable(Constant.CHAT_RED_PACKAGE_ICON)) {
            return SkinCompatResources.getDrawable(UIManager.getContext(), getDefaultIconResId(i));
        }
        if (redPackageMessageItem == null || redPackageMessageItem.getMessage() == null) {
            return SkinCompatResources.getDrawable(UIManager.getContext(), getDefaultIconResId(i));
        }
        IMessage message = redPackageMessageItem.getMessage();
        if (!(message.getMessage() instanceof MsgItem)) {
            return SkinCompatResources.getDrawable(UIManager.getContext(), getDefaultIconResId(i));
        }
        MsgItem msgItem = (MsgItem) message.getMessage();
        if (TextUtils.isEmpty(msgItem.mediaMd5)) {
            return SkinCompatResources.getDrawable(UIManager.getContext(), getDefaultIconResId(i));
        }
        Drawable iconResId = getIconResId(msgItem.mediaMd5, i);
        return iconResId == null ? SkinCompatResources.getDrawable(UIManager.getContext(), getDefaultIconResId(i)) : iconResId;
    }

    private static Drawable getIconResId(String str, int i) {
        return i == 1 ? getDrawable(UIManager.getContext(), String.format(RED_PACKAGE_ICON, str)) : getDrawable(UIManager.getContext(), String.format(RED_PACKAGE_CLICK_ICON, str));
    }

    private static int getDefaultIconResId(int i) {
        if (i == 1) {
            return R.drawable.ecgnc_background_chat_bubble_red_package_icon;
        }
        return R.drawable.ecgnc_background_chat_bubble_red_package_expire_icon;
    }

    public static String getRedPackageTip(int i) {
        if (SwitchManager.isDisable(Constant.CHAT_RED_PACKAGE_STATUS)) {
            return LanguageManager.getLangKey(LanguageKey.KEY_CLICK_TO_DETAIL);
        }
        switch (i) {
            case 0:
                return LanguageManager.getLangKey(LanguageKey.KEY_CLAIMED);
            case 1:
                return LanguageManager.getLangKey("104974");
            case 2:
                return LanguageManager.getLangKey(LanguageKey.KEY_HAS_CLAIMED);
            case 3:
            default:
                return LanguageManager.getLangKey(LanguageKey.KEY_HAS_EXPIRED);
            case 4:
            case 5:
            case 6:
            case 7:
            case 8:
                return LanguageManager.getLangKey("180013");
        }
    }

    private static Drawable getDrawable(Context context, String str) {
        int identifier;
        if (TextUtils.isEmpty(str)) {
            return null;
        }
        try {
            identifier = context.getResources().getIdentifier(str, "drawable", context.getPackageName());
        } catch (Exception e) {
            Log.e("SkinCompatResources", "getDrawable-e:" + e.getMessage());
        }
        if (identifier != 0) {
            return SkinCompatResources.getDrawable(context, identifier);
        }
        int identifier2 = SkinCompatResources.getInstance().getSkinResources().getIdentifier(str, "drawable", SkinCompatResources.getInstance().getSkinPkgName());
        if (identifier2 != 0) {
            return SkinCompatResources.getInstance().getSkinResources().getDrawable(identifier2);
        }
        return null;
    }

    public static void showStatusTipDialog(Context context) {
        DialogHelper.showTipDialog(context, getRedPackageTip(3), 2000L);
    }
}
