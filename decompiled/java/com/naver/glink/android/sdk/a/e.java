package com.naver.glink.android.sdk.a;

import android.text.Editable;
import android.text.TextWatcher;

/* JADX INFO: compiled from: ForwardTextWatcher.java */
/* JADX INFO: loaded from: classes5.dex */
public class e implements TextWatcher {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private final TextWatcher f99a;

    public e() {
        this.f99a = null;
    }

    public e(TextWatcher textWatcher) {
        this.f99a = textWatcher;
    }

    @Override // android.text.TextWatcher
    public void beforeTextChanged(CharSequence charSequence, int i, int i2, int i3) {
        TextWatcher textWatcher = this.f99a;
        if (textWatcher != null) {
            textWatcher.beforeTextChanged(charSequence, i, i2, i3);
        }
    }

    @Override // android.text.TextWatcher
    public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
        TextWatcher textWatcher = this.f99a;
        if (textWatcher != null) {
            textWatcher.onTextChanged(charSequence, i, i2, i3);
        }
    }

    @Override // android.text.TextWatcher
    public void afterTextChanged(Editable editable) {
        TextWatcher textWatcher = this.f99a;
        if (textWatcher != null) {
            textWatcher.afterTextChanged(editable);
        }
    }
}
