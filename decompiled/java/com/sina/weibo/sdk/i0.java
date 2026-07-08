package com.sina.weibo.sdk;

import android.view.View;
import com.sina.weibo.sdk.web.WebActivity;

/* JADX INFO: loaded from: classes5.dex */
public final class i0 implements View.OnClickListener {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public final /* synthetic */ WebActivity f540a;

    public i0(WebActivity webActivity) {
        this.f540a = webActivity;
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        this.f540a.g.b();
    }
}
