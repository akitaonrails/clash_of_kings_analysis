package com.elex.chatservice.view.emoj;

import android.content.Context;
import android.graphics.Paint;
import android.text.SpannableStringBuilder;
import android.util.AttributeSet;
import android.widget.TextView;
import androidx.appcompat.widget.AppCompatTextView;
import com.elex.chatservice.emoj.EmojiManager;

/* JADX INFO: loaded from: classes3.dex */
public class EmojTextView extends AppCompatTextView {
    public EmojTextView(Context context) {
        super(context);
    }

    public EmojTextView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public EmojTextView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // android.widget.TextView
    public void setText(CharSequence charSequence, TextView.BufferType bufferType) {
        if (EmojiManager.getInstance().isSupport()) {
            if (charSequence == null) {
                charSequence = "";
            }
            SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(charSequence);
            Paint.FontMetrics fontMetrics = getPaint().getFontMetrics();
            float f = fontMetrics.descent - fontMetrics.ascent;
            EmojiManager.getInstance().replaceWithImages(getContext(), spannableStringBuilder, f, f);
            super.setText(spannableStringBuilder, bufferType);
            return;
        }
        super.setText(charSequence, bufferType);
    }
}
