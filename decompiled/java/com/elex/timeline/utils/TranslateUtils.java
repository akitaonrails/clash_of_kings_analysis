package com.elex.timeline.utils;

import android.app.Activity;
import android.content.Context;
import android.text.SpannableString;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.method.LinkMovementMethod;
import android.text.style.ForegroundColorSpan;
import android.util.Log;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.translate.Translate;
import com.elex.chatservice.translate.TranslateEntry;
import com.elex.chatservice.translate.TranslateManager;
import com.elex.chatservice.translate.TranslateResult;
import com.elex.timeline.R;
import com.elex.timeline.manager.ClipboardManager;
import com.elex.timeline.manager.UserManager;
import com.elex.timeline.model.CommentItem;
import com.elex.timeline.model.TimelineItem;
import com.elex.timeline.model.User;
import com.elex.timeline.widget.ActionTextView;
import com.naver.glink.android.sdk.ChannelCodes;
import net.londatiga.android.QuickAction;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class TranslateUtils {
    public static void setActionQuick(final Context context, final ActionTextView actionTextView, final TimelineItem timelineItem) {
        if (context == null || timelineItem == null) {
            return;
        }
        if (((context instanceof Activity) && ((Activity) context).isFinishing()) || TextUtils.isEmpty(timelineItem.getTextSpan()) || !isActionQuickEnable()) {
            return;
        }
        final boolean zTimeLineCropEnable = ECGUtils.timeLineCropEnable();
        boolean zTimeLineTranslateEnable = ECGUtils.timeLineTranslateEnable();
        if (zTimeLineTranslateEnable) {
            TranslateResult translate = TranslateManager.getInstance().getTranslate(timelineItem.getTextSpan().toString(), ConfigManager.getInstance().gameLang);
            actionTextView.setMovementMethod(LinkMovementMethod.getInstance());
            actionTextView.setText(getTranslateString(timelineItem, translate));
            zTimeLineTranslateEnable = isTranslateEnable(timelineItem) && (translate == null || TextUtils.isEmpty(translate.getMessage()));
        }
        actionTextView.setEnable(zTimeLineCropEnable, zTimeLineTranslateEnable);
        actionTextView.setOnActionItemClickListener(new QuickAction.OnActionItemClickListener() { // from class: com.elex.timeline.utils.TranslateUtils.1
            @Override // net.londatiga.android.QuickAction.OnActionItemClickListener
            public void onItemClick(QuickAction quickAction, int i, int i2) {
                if (i2 == 0) {
                    ClipboardManager.copy(context, timelineItem.getTextSpan().toString());
                } else if (1 == i2) {
                    TranslateManager.getInstance().translate(timelineItem.getTextSpan().toString(), ConfigManager.getInstance().gameLang, new Translate.Listener() { // from class: com.elex.timeline.utils.TranslateUtils.1.1
                        @Override // com.elex.chatservice.translate.Translate.Listener
                        public void onTranslateError(TranslateEntry translateEntry) {
                        }

                        @Override // com.elex.chatservice.translate.Translate.Listener
                        public void onTranslateComplete(TranslateEntry translateEntry, TranslateResult translateResult) {
                            if (timelineItem == null || TextUtils.isEmpty(timelineItem.getTextSpan()) || !timelineItem.getTextSpan().toString().equals(translateEntry.getMessage())) {
                                return;
                            }
                            actionTextView.setText(TranslateUtils.getTranslateString(timelineItem, translateResult));
                            actionTextView.setEnable(zTimeLineCropEnable, false);
                        }
                    });
                }
            }
        });
    }

    public static void setActionQuick(Context context, ActionTextView actionTextView, CommentItem commentItem) {
        setActionQuick(context, actionTextView, commentItem, false);
    }

    public static void setActionQuick(final Context context, final ActionTextView actionTextView, final CommentItem commentItem, final boolean z) {
        if (context == null || commentItem == null) {
            return;
        }
        if (((context instanceof Activity) && ((Activity) context).isFinishing()) || TextUtils.isEmpty(commentItem.getCommentContent()) || !isActionQuickEnable()) {
            return;
        }
        final boolean zTimeLineCropEnable = ECGUtils.timeLineCropEnable();
        boolean zTimeLineTranslateEnable = ECGUtils.timeLineTranslateEnable();
        if (zTimeLineTranslateEnable) {
            TranslateResult translate = TranslateManager.getInstance().getTranslate(commentItem.getCommentContent(), ConfigManager.getInstance().gameLang);
            actionTextView.setMovementMethod(LinkMovementMethod.getInstance());
            actionTextView.setText(getTranslateString(context, commentItem, translate, z));
            zTimeLineTranslateEnable = isTranslateEnable(commentItem) && (translate == null || TextUtils.isEmpty(translate.getMessage()));
        }
        actionTextView.setEnable(zTimeLineCropEnable, zTimeLineTranslateEnable);
        actionTextView.setOnActionItemClickListener(new QuickAction.OnActionItemClickListener() { // from class: com.elex.timeline.utils.TranslateUtils.2
            @Override // net.londatiga.android.QuickAction.OnActionItemClickListener
            public void onItemClick(QuickAction quickAction, int i, int i2) {
                if (i2 == 0) {
                    ClipboardManager.copy(context, commentItem.getCommentContent());
                } else if (1 == i2) {
                    TranslateManager.getInstance().translate(commentItem.getCommentContent(), ConfigManager.getInstance().gameLang, new Translate.Listener() { // from class: com.elex.timeline.utils.TranslateUtils.2.1
                        @Override // com.elex.chatservice.translate.Translate.Listener
                        public void onTranslateError(TranslateEntry translateEntry) {
                        }

                        @Override // com.elex.chatservice.translate.Translate.Listener
                        public void onTranslateComplete(TranslateEntry translateEntry, TranslateResult translateResult) {
                            if (commentItem == null || TextUtils.isEmpty(commentItem.getCommentContent()) || !commentItem.getCommentContent().equals(translateEntry.getMessage())) {
                                return;
                            }
                            actionTextView.setMovementMethod(LinkMovementMethod.getInstance());
                            actionTextView.setText(TranslateUtils.getTranslateString(context, commentItem, translateResult, z));
                            actionTextView.setEnable(zTimeLineCropEnable, false);
                        }
                    });
                }
            }
        });
    }

    public static boolean isActionQuickEnable() {
        return ECGUtils.timeLineCropEnable() || ECGUtils.timeLineTranslateEnable();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static SpannableStringBuilder getTranslateString(TimelineItem timelineItem, TranslateResult translateResult) {
        if (timelineItem == null || TextUtils.isEmpty(timelineItem.getTextSpan())) {
            return null;
        }
        SpannableStringBuilder textSpan = timelineItem.getTextSpan();
        buildTranslateBuffer(textSpan, timelineItem.getTextSpan().toString(), translateResult);
        return textSpan;
    }

    private static SpannableStringBuilder getTranslateString(Context context, CommentItem commentItem, TranslateResult translateResult) {
        return getTranslateString(context, commentItem, translateResult, false);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static SpannableStringBuilder getTranslateString(Context context, CommentItem commentItem, TranslateResult translateResult, boolean z) {
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder();
        if (commentItem == null) {
            return spannableStringBuilder;
        }
        if (z && !TextUtils.isEmpty(commentItem.getReplyToUsername())) {
            spannableStringBuilder.append((CharSequence) LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_REPLY));
            SpannableString spannableString = new SpannableString(commentItem.getReplyToUsername());
            int color = context.getResources().getColor(R.color.txt_nickname);
            spannableString.setSpan(new ForegroundColorSpan(color), 0, commentItem.getReplyToUsername().length(), 33);
            spannableStringBuilder.append((CharSequence) spannableString).append((CharSequence) "：");
        }
        if (!TextUtils.isEmpty(commentItem.getCommentContent())) {
            spannableStringBuilder.append((CharSequence) commentItem.getCommentContent());
            buildTranslateBuffer(spannableStringBuilder, commentItem.getCommentContent(), translateResult);
        }
        return spannableStringBuilder;
    }

    private static void buildTranslateBuffer(SpannableStringBuilder spannableStringBuilder, String str, TranslateResult translateResult) {
        if (spannableStringBuilder == null || translateResult == null || TextUtils.isEmpty(translateResult.getMessage()) || isSameLang(translateResult.getOriginalLang(), translateResult.getTargetLang()) || TextUtils.isDigitsOnly(str)) {
            return;
        }
        spannableStringBuilder.append("\n\n").append((CharSequence) translateResult.getMessage());
        if (TextUtils.isEmpty(translateResult.getOriginalLang())) {
            return;
        }
        spannableStringBuilder.append("\n\n").append((CharSequence) LanguageManager.getLangByKey(LanguageKeys.TIP_TRANSLATED_BY, LanguageManager.getOriginalLangByKey(translateResult.getOriginalLang())));
    }

    public static boolean isTranslateEnable(CommentItem commentItem) {
        User user;
        if (commentItem != null) {
            return TextUtils.isEmpty(commentItem.getCreateUid()) || (user = UserManager.getInstance().user) == null || TextUtils.isEmpty(user.getUid()) || !commentItem.getCreateUid().equals(user.getUid());
        }
        Log.e("TranslateManager", "timelineItem is null");
        return false;
    }

    public static boolean isTranslateEnable(TimelineItem timelineItem) {
        User user;
        if (timelineItem == null) {
            Log.e("TranslateManager", "timelineItem is null");
            return false;
        }
        User createUser = timelineItem.getCreateUser();
        return createUser == null || TextUtils.isEmpty(createUser.getUid()) || (user = UserManager.getInstance().user) == null || TextUtils.isEmpty(user.getUid()) || !createUser.getUid().equals(user.getUid());
    }

    public static boolean isSameLang(String str, String str2) {
        return (StringUtils.isEmpty(str) || StringUtils.isEmpty(str2) || (!str.equalsIgnoreCase(str2) && !isSameZhLang(str, str2))) ? false : true;
    }

    private static boolean isSameZhLang(String str, String str2) {
        if (!StringUtils.isEmpty(str) && !StringUtils.isEmpty(str2)) {
            if (isZhCN(str) && isZhCN(str2)) {
                return true;
            }
            if (isZhTW(str) && isZhTW(str2)) {
                return true;
            }
        }
        return false;
    }

    private static boolean isZhCN(String str) {
        if (StringUtils.isEmpty(str)) {
            return false;
        }
        return "zh-CN".equalsIgnoreCase(str) || ChannelCodes.CHINESE_SIMPLIFIED.equalsIgnoreCase(str) || "zh-Hans".equalsIgnoreCase(str) || "zh-CHS".equalsIgnoreCase(str);
    }

    private static boolean isZhTW(String str) {
        if (StringUtils.isEmpty(str)) {
            return false;
        }
        return "zh-TW".equalsIgnoreCase(str) || ChannelCodes.CHINESE_TRADITIONAL.equalsIgnoreCase(str) || "zh-Hant".equalsIgnoreCase(str) || "zh-CHT".equalsIgnoreCase(str);
    }
}
