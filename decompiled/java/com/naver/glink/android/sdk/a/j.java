package com.naver.glink.android.sdk.a;

import android.os.SystemClock;
import android.view.View;

/* JADX INFO: compiled from: SingleOnClickListener.java */
/* JADX INFO: loaded from: classes5.dex */
public abstract class j implements View.OnClickListener {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private long f106a;

    public abstract void a(View view);

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (SystemClock.elapsedRealtime() - this.f106a < 1000) {
            return;
        }
        this.f106a = SystemClock.elapsedRealtime();
        try {
            a(view);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
