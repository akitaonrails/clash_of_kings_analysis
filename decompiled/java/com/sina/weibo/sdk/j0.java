package com.sina.weibo.sdk;

import android.view.View;
import com.sina.weibo.sdk.web.WebActivity;

/* JADX INFO: loaded from: classes5.dex */
public final class j0 implements View.OnClickListener {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public final /* synthetic */ WebActivity f545a;

    public j0(WebActivity webActivity) {
        this.f545a = webActivity;
    }

    @Override // android.view.View.OnClickListener
    public final void onClick(View view) {
        WebActivity webActivity = this.f545a;
        webActivity.f555a.setVisibility(8);
        webActivity.d.setVisibility(0);
        this.f545a.d.reload();
    }
}
