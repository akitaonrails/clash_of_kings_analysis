package com.elex.chatservice.view.emoj;

import android.content.Context;
import android.graphics.Canvas;
import android.util.AttributeSet;
import android.widget.ImageView;
import com.bumptech.glide.Glide;

/* JADX INFO: loaded from: classes3.dex */
public final class EmojiSubscripeImageView extends ImageView {
    EmojIcon currentEmoji;

    public EmojiSubscripeImageView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    @Override // android.widget.ImageView, android.view.View
    public void onMeasure(int i, int i2) {
        super.onMeasure(i, i2);
        int measuredWidth = getMeasuredWidth();
        setMeasuredDimension(measuredWidth, measuredWidth);
    }

    @Override // android.widget.ImageView, android.view.View
    protected void onDraw(Canvas canvas) {
        super.onDraw(canvas);
    }

    @Override // android.widget.ImageView, android.view.View
    protected void onDetachedFromWindow() {
        super.onDetachedFromWindow();
    }

    void setEmoji(EmojIcon emojIcon) {
        if (emojIcon.equals(this.currentEmoji)) {
            return;
        }
        setImageDrawable(null);
        this.currentEmoji = emojIcon;
        Glide.with(getContext()).load(this.currentEmoji.getIconCNDPath()).into(this);
    }
}
