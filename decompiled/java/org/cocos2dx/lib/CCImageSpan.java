package org.cocos2dx.lib;

import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Rect;
import android.graphics.drawable.Drawable;
import android.text.style.ImageSpan;

/* JADX INFO: loaded from: classes7.dex */
public class CCImageSpan extends ImageSpan {
    private float mOffsetY;
    private float mScale;

    public CCImageSpan(Bitmap bitmap, int i, float f) {
        super(bitmap, i);
        this.mOffsetY = f;
        this.mScale = getDrawable().getBounds().bottom / bitmap.getHeight();
    }

    @Override // android.text.style.DynamicDrawableSpan, android.text.style.ReplacementSpan
    public int getSize(Paint paint, CharSequence charSequence, int i, int i2, Paint.FontMetricsInt fontMetricsInt) {
        Rect bounds = getDrawable().getBounds();
        int i3 = (int) (this.mOffsetY * this.mScale);
        if (fontMetricsInt != null) {
            fontMetricsInt.ascent = Math.min(0, (-bounds.bottom) - i3);
            fontMetricsInt.descent = Math.max(0, -i3);
            fontMetricsInt.top = fontMetricsInt.ascent;
            fontMetricsInt.bottom = fontMetricsInt.descent;
        }
        return bounds.bottom + Math.max(0, i3);
    }

    @Override // android.text.style.DynamicDrawableSpan, android.text.style.ReplacementSpan
    public void draw(Canvas canvas, CharSequence charSequence, int i, int i2, float f, int i3, int i4, int i5, Paint paint) {
        Drawable drawable = getDrawable();
        int i6 = (int) (this.mOffsetY * this.mScale);
        canvas.save();
        canvas.translate(f, Math.max(0, -i6));
        drawable.draw(canvas);
        canvas.restore();
    }
}
