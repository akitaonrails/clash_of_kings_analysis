package com.naver.glink.android.sdk.ui.widget;

import android.content.Context;
import android.util.AttributeSet;
import android.view.KeyEvent;
import android.view.View;
import android.widget.EditText;

/* JADX INFO: loaded from: classes5.dex */
public class PreImeKeyListeningEditText extends EditText {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private View.OnKeyListener f459a;

    public PreImeKeyListeningEditText(Context context) {
        super(context, null);
    }

    public PreImeKeyListeningEditText(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public PreImeKeyListeningEditText(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    public void setOnKeyPreImeListener(View.OnKeyListener onKeyListener) {
        this.f459a = onKeyListener;
    }

    @Override // android.widget.TextView, android.view.View
    public boolean onKeyPreIme(int i, KeyEvent keyEvent) {
        View.OnKeyListener onKeyListener = this.f459a;
        if (onKeyListener != null) {
            onKeyListener.onKey(this, i, keyEvent);
        }
        return super.onKeyPreIme(i, keyEvent);
    }
}
