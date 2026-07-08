package com.github.clans.fab;

import android.content.Context;

/* JADX INFO: compiled from: Util.java */
/* JADX INFO: loaded from: classes3.dex */
final class a {
    static boolean a() {
        return true;
    }

    static boolean b() {
        return true;
    }

    private a() {
    }

    static int a(Context context, float f) {
        return Math.round(f * context.getResources().getDisplayMetrics().density);
    }
}
