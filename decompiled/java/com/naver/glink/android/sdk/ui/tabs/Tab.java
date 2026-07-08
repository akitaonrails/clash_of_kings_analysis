package com.naver.glink.android.sdk.ui.tabs;

import android.app.Fragment;
import com.facebook.internal.security.CertificateUtil;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.model.BaseModel;

/* JADX INFO: loaded from: classes5.dex */
public class Tab extends BaseModel {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public final Type f452a;
    public final Fragment b;
    boolean c;
    boolean d;

    Tab(Type type, Fragment fragment, boolean z) {
        this.f452a = type;
        this.b = fragment;
        this.c = z;
    }

    public enum Type {
        HOME(R.drawable.gl_ls_navi_1),
        NOTICE(R.drawable.gl_ls_navi_2),
        EVENT(R.drawable.gl_ls_navi_3),
        MENU(R.drawable.gl_ls_navi_4),
        PROFILE(R.drawable.gl_ls_navi_5),
        MEMBER(R.drawable.gl_ls_navi_5);

        public final String fragmentTag = name() + CertificateUtil.DELIMITER + getClass().getName();
        public final int iconRes;

        Type(int i) {
            this.iconRes = i;
        }
    }
}
