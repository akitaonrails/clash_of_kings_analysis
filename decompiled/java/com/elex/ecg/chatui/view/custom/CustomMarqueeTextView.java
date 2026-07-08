package com.elex.ecg.chatui.view.custom;

import android.content.Context;
import android.text.TextUtils;
import android.util.AttributeSet;
import androidx.appcompat.widget.AppCompatTextView;

/* JADX INFO: loaded from: classes3.dex */
public class CustomMarqueeTextView extends AppCompatTextView {
    private int marqueeNum;

    @Override // android.view.View
    public boolean isFocused() {
        return true;
    }

    public void setMarqueeNum(int i) {
        this.marqueeNum = i;
    }

    public CustomMarqueeTextView(Context context) {
        super(context);
        this.marqueeNum = -1;
        setAttr();
    }

    public CustomMarqueeTextView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.marqueeNum = -1;
        setAttr();
    }

    public CustomMarqueeTextView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.marqueeNum = -1;
        setAttr();
    }

    private void setAttr() {
        setEllipsize(TextUtils.TruncateAt.MARQUEE);
        setMarqueeRepeatLimit(this.marqueeNum);
        setSingleLine(true);
    }
}
