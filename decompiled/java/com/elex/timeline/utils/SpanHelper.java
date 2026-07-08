package com.elex.timeline.utils;

import android.text.SpannableStringBuilder;
import android.text.TextPaint;
import android.text.TextUtils;
import android.text.style.BackgroundColorSpan;
import android.text.style.ClickableSpan;
import android.text.style.ForegroundColorSpan;
import android.text.style.StyleSpan;
import android.text.style.UnderlineSpan;
import android.util.Log;
import android.view.View;
import com.elex.chatservice.util.LogUtil;
import com.elex.timeline.model.SpecialText;
import com.elex.timeline.model.TimelineItem;
import com.elex.timeline.model.TopicTheme;
import com.elex.timeline.view.AvatarSelectActivity;
import com.elex.timeline.view.MyTimelineActivity;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class SpanHelper {
    private static final String TAG = "SpanHelper";

    public static SpannableStringBuilder getTextSpan(TimelineItem timelineItem) {
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder();
        if (timelineItem == null) {
            return spannableStringBuilder;
        }
        if (timelineItem.getTheme() != null) {
            spannableStringBuilder.append((CharSequence) getTextSpan(timelineItem.getTheme()));
        }
        if (!TextUtils.isEmpty(timelineItem.getText())) {
            spannableStringBuilder.append((CharSequence) getTextSpan(timelineItem.getText(), timelineItem.getSpecialText()));
        }
        return spannableStringBuilder;
    }

    public static SpannableStringBuilder getTextSpan(TopicTheme topicTheme) {
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder();
        if (topicTheme != null && !TextUtils.isEmpty(topicTheme.getText())) {
            spannableStringBuilder.append((CharSequence) topicTheme.getText());
            int length = topicTheme.getText().length();
            if (topicTheme.hasTextColor()) {
                spannableStringBuilder.setSpan(new ForegroundColorSpan(topicTheme.getTextColor()), 0, length, 33);
            }
            if (topicTheme.hasBackgroundColor()) {
                spannableStringBuilder.setSpan(new BackgroundColorSpan(topicTheme.getBackGroundColor()), 0, length, 33);
            }
            spannableStringBuilder.setSpan(new ThemeClickSpan(topicTheme), 0, length, 33);
        }
        return spannableStringBuilder;
    }

    private static SpannableStringBuilder getTextSpan(String str, List<SpecialText> list) {
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder();
        if (TextUtils.isEmpty(str)) {
            return spannableStringBuilder;
        }
        spannableStringBuilder.append((CharSequence) str);
        if (list != null && !list.isEmpty()) {
            Iterator<SpecialText> it = list.iterator();
            while (it.hasNext()) {
                appendSpecialText(spannableStringBuilder, str, it.next());
            }
        }
        return spannableStringBuilder;
    }

    private static void appendSpecialText(SpannableStringBuilder spannableStringBuilder, String str, SpecialText specialText) {
        if (spannableStringBuilder == null || specialText == null || TextUtils.isEmpty(str) || !hasSpan(specialText)) {
            return;
        }
        String text = specialText.getText();
        int length = text.length();
        int length2 = str.length();
        int i = 0;
        while (true) {
            int iIndexOf = str.indexOf(text, i);
            if (iIndexOf == -1) {
                return;
            }
            int i2 = iIndexOf + length;
            if (iIndexOf < 0 || iIndexOf > length2 - 1) {
                break;
            }
            if (specialText.hasTextColor()) {
                spannableStringBuilder.setSpan(new ForegroundColorSpan(specialText.getTextColor()), iIndexOf, i2, 33);
            }
            if (specialText.isTextBold()) {
                spannableStringBuilder.setSpan(new StyleSpan(1), iIndexOf, i2, 33);
            }
            if (specialText.hasUnderlineColor() || specialText.isUnderlineBold()) {
                spannableStringBuilder.setSpan(new UnderlineColorText(specialText), iIndexOf, i2, 33);
            }
            if (specialText.hasBackgroundColor()) {
                spannableStringBuilder.setSpan(new BackgroundColorSpan(specialText.getBackgroundColor()), iIndexOf, i2, 33);
            }
            if (specialText.canClick()) {
                spannableStringBuilder.setSpan(new SpecialTextClickSpan(specialText.getText()), iIndexOf, i2, 33);
            }
            i = i2;
        }
        LogUtil.printVariablesWithFuctionName(3, TAG, "Not found text!!!");
    }

    private static boolean hasSpan(SpecialText specialText) {
        if (specialText == null) {
            return false;
        }
        return specialText.hasTextColor() || specialText.hasBackgroundColor() || specialText.hasUnderlineColor() || specialText.isTextBold() || specialText.isUnderlineBold() || specialText.canClick();
    }

    public static class SpecialTextClickSpan extends ClickableSpan {
        private static final String TAG = "SpecialTextClickSpan";
        private String text;

        public SpecialTextClickSpan(String str) {
            this.text = str;
        }

        @Override // android.text.style.ClickableSpan
        public void onClick(View view) {
            Log.d(TAG, "onClick text:" + this.text);
            AvatarSelectActivity.showActivity(view.getContext());
        }

        @Override // android.text.style.ClickableSpan, android.text.style.CharacterStyle
        public void updateDrawState(TextPaint textPaint) {
            textPaint.setUnderlineText(false);
        }
    }

    private static class ThemeClickSpan extends ClickableSpan {
        private static final String TAG = "ThemeClickSpan";
        private TopicTheme theme;

        public ThemeClickSpan(TopicTheme topicTheme) {
            this.theme = topicTheme;
        }

        @Override // android.text.style.ClickableSpan
        public void onClick(View view) {
            Log.d(TAG, "onClick text:");
            MyTimelineActivity.showActivity(view.getContext(), this.theme);
        }

        @Override // android.text.style.ClickableSpan, android.text.style.CharacterStyle
        public void updateDrawState(TextPaint textPaint) {
            textPaint.setUnderlineText(false);
        }
    }

    public static class UnderlineColorText extends UnderlineSpan {
        private SpecialText special;

        public UnderlineColorText(SpecialText specialText) {
            this.special = specialText;
        }

        @Override // android.text.style.UnderlineSpan, android.text.style.CharacterStyle
        public void updateDrawState(TextPaint textPaint) {
            int color;
            try {
                if (this.special.hasUnderlineColor()) {
                    color = this.special.getUnderlineColor();
                } else {
                    color = textPaint.getColor();
                }
                TextPaint.class.getMethod("setUnderlineText", Integer.TYPE, Float.TYPE).invoke(textPaint, Integer.valueOf(color), Float.valueOf(this.special.isUnderlineBold() ? 5.0f : 1.0f));
            } catch (Exception unused) {
                textPaint.setUnderlineText(true);
            }
        }
    }
}
