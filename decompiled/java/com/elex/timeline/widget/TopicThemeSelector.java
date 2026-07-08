package com.elex.timeline.widget;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.RectF;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.method.LinkMovementMethod;
import android.text.style.ClickableSpan;
import android.text.style.ReplacementSpan;
import android.util.AttributeSet;
import android.view.View;
import androidx.appcompat.widget.AppCompatTextView;
import com.elex.timeline.model.TopicTheme;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class TopicThemeSelector extends AppCompatTextView {
    private OnThemeSelectListener mListener;
    private int mMaxSize;
    private boolean mSelectState;
    private List<TopicTheme> mThemes;

    public interface OnThemeSelectListener {
        void onSelect(TopicTheme topicTheme);
    }

    public TopicThemeSelector(Context context) {
        super(context);
        this.mSelectState = false;
        this.mMaxSize = 3;
    }

    public TopicThemeSelector(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mSelectState = false;
        this.mMaxSize = 3;
    }

    public TopicThemeSelector(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mSelectState = false;
        this.mMaxSize = 3;
    }

    public void setThemeSelectListener(OnThemeSelectListener onThemeSelectListener) {
        this.mListener = onThemeSelectListener;
    }

    public void setMaxSize(int i) {
        this.mMaxSize = i;
    }

    public void setData(List<TopicTheme> list) {
        if (this.mThemes == list) {
            return;
        }
        this.mThemes = getMaxThemes(list);
        refresh();
    }

    public void clearSelect() {
        setSelectState(false);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setSelectState(boolean z) {
        this.mSelectState = z;
        refresh();
    }

    private List<TopicTheme> getMaxThemes(List<TopicTheme> list) {
        if (list == null) {
            return list;
        }
        int size = list.size();
        int i = this.mMaxSize;
        return size <= i ? list : list.subList(0, i - 1);
    }

    private void refresh() {
        setMovementMethod(LinkMovementMethod.getInstance());
        setText(" ");
        if (getThemes(this.mThemes) != null) {
            append(getThemes(this.mThemes));
        }
    }

    private SpannableStringBuilder getThemes(List<TopicTheme> list) {
        if (list == null || list.isEmpty()) {
            return null;
        }
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder();
        Iterator<TopicTheme> it = list.iterator();
        while (it.hasNext()) {
            appendTheme(spannableStringBuilder, it.next());
        }
        return spannableStringBuilder;
    }

    private void appendTheme(SpannableStringBuilder spannableStringBuilder, TopicTheme topicTheme) {
        if (spannableStringBuilder == null || topicTheme == null || TextUtils.isEmpty(topicTheme.getText())) {
            return;
        }
        int length = spannableStringBuilder.length();
        int length2 = topicTheme.getText().length();
        spannableStringBuilder.append((CharSequence) topicTheme.getText());
        int i = length2 + length;
        spannableStringBuilder.setSpan(new ThemeClickSpan(topicTheme), length, i, 33);
        spannableStringBuilder.setSpan(new RadiusBackgroundSpan(getTextColor(), getBackgroundColor()), length, i, 33);
        spannableStringBuilder.append("  ");
    }

    private int getTextColor() {
        if (this.mSelectState) {
            return Color.parseColor("#c9c9c9");
        }
        return Color.parseColor("#7a7a7a");
    }

    private int getBackgroundColor() {
        if (this.mSelectState) {
            return Color.parseColor("#7a7a7a");
        }
        return Color.parseColor("#f6f6f6");
    }

    private class ThemeClickSpan extends ClickableSpan {
        private TopicTheme theme;

        ThemeClickSpan(TopicTheme topicTheme) {
            this.theme = topicTheme;
        }

        @Override // android.text.style.ClickableSpan
        public void onClick(View view) {
            if (TopicThemeSelector.this.mSelectState) {
                return;
            }
            if (TopicThemeSelector.this.mListener != null) {
                TopicThemeSelector.this.mListener.onSelect(this.theme);
            }
            TopicThemeSelector.this.setSelectState(true);
        }
    }

    public static class RadiusBackgroundSpan extends ReplacementSpan {
        private int mBackgroundColor;
        private int mRadius;
        private int mSize;
        private int mTextColor;

        public RadiusBackgroundSpan(int i, int i2) {
            this.mTextColor = i;
            this.mBackgroundColor = i2;
        }

        @Override // android.text.style.ReplacementSpan
        public int getSize(Paint paint, CharSequence charSequence, int i, int i2, Paint.FontMetricsInt fontMetricsInt) {
            this.mRadius = (int) (paint.getFontMetrics().bottom - paint.getFontMetrics().top);
            int iMeasureText = (int) (paint.measureText(charSequence, i, i2) + (this.mRadius * 2));
            this.mSize = iMeasureText;
            return iMeasureText;
        }

        @Override // android.text.style.ReplacementSpan
        public void draw(Canvas canvas, CharSequence charSequence, int i, int i2, float f, int i3, int i4, int i5, Paint paint) {
            int color = paint.getColor();
            paint.setColor(this.mBackgroundColor);
            paint.setAntiAlias(true);
            RectF rectF = new RectF(f, i3, this.mSize + f, i5);
            int i6 = this.mRadius;
            canvas.drawRoundRect(rectF, i6, i6, paint);
            paint.setColor(this.mTextColor);
            canvas.drawText(charSequence, i, i2, f + this.mRadius, i4, paint);
            paint.setColor(color);
        }
    }
}
