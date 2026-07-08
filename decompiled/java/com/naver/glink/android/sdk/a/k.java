package com.naver.glink.android.sdk.a;

import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.style.ForegroundColorSpan;
import com.naver.glink.android.sdk.model.BaseModel;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: compiled from: SpannableBuilder.java */
/* JADX INFO: loaded from: classes5.dex */
public class k {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private List<a> f107a = new ArrayList();
    private StringBuilder b = new StringBuilder();

    public k a(String str) {
        if (!TextUtils.isEmpty(str)) {
            this.b.append(str);
        }
        return this;
    }

    public k a(String str, int i) {
        if (!TextUtils.isEmpty(str)) {
            this.f107a.add(new a(new ForegroundColorSpan(i), this.b.length(), this.b.length() + str.length()));
            this.b.append(str);
        }
        return this;
    }

    public SpannableStringBuilder a() {
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(this.b.toString());
        for (a aVar : this.f107a) {
            spannableStringBuilder.setSpan(aVar.f108a, aVar.b, aVar.c, 33);
        }
        return spannableStringBuilder;
    }

    /* JADX INFO: compiled from: SpannableBuilder.java */
    private static class a extends BaseModel {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        final Object f108a;
        final int b;
        final int c;

        a(Object obj, int i, int i2) {
            this.f108a = obj;
            this.b = i;
            this.c = i2;
        }
    }
}
