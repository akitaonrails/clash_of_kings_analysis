package com.naver.glink.android.sdk.a;

import android.text.InputFilter;
import android.text.Spanned;
import android.text.TextUtils;
import android.util.Log;
import java.io.UnsupportedEncodingException;

/* JADX INFO: compiled from: ByteLengthInputFilter.java */
/* JADX INFO: loaded from: classes5.dex */
public class b implements InputFilter {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f97a = "ByteLengthInputFilter";
    private int b;

    public b(int i) {
        this.b = i;
    }

    public static int a(String str) {
        if (TextUtils.isEmpty(str)) {
            return 0;
        }
        try {
            return str.getBytes("KSC5601").length;
        } catch (UnsupportedEncodingException e) {
            Log.e(f97a, "exception: " + e);
            return 0;
        }
    }

    @Override // android.text.InputFilter
    public CharSequence filter(CharSequence charSequence, int i, int i2, Spanned spanned, int i3, int i4) {
        try {
            String str = new String();
            StringBuilder sb = new StringBuilder();
            sb.append(str);
            int i5 = 0;
            sb.append((Object) spanned.subSequence(0, i3));
            int iB = b((sb.toString() + ((Object) charSequence.subSequence(i, i2))) + ((Object) spanned.subSequence(i4, spanned.length()))) - (spanned.length() - (i4 - i3));
            if (iB >= 0) {
                i5 = iB;
            }
            int iA = a(spanned.toString(), charSequence.toString(), i);
            if (i5 <= 0 && iA <= 0) {
                return "";
            }
            if (i5 >= i2 - i) {
                return null;
            }
            if (spanned.length() == 0 && iA <= 0) {
                return charSequence.subSequence(i, i5 + i);
            }
            if (iA <= 0) {
                return charSequence.subSequence(i, (charSequence.length() - 1) + i);
            }
            return charSequence.subSequence(i, iA + i);
        } catch (StringIndexOutOfBoundsException e) {
            e.printStackTrace();
            return "";
        }
    }

    protected int a(String str, String str2, int i) {
        int length = str2.length();
        while (a(str2.subSequence(i, i + length).toString()) > this.b - a(str)) {
            length--;
        }
        return length;
    }

    protected int b(String str) {
        if (a(str) == 0) {
            return 0;
        }
        return this.b - (a(str) - str.length());
    }
}
