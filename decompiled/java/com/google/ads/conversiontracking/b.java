package com.google.ads.conversiontracking;

import android.content.Context;
import android.util.Log;
import com.google.ads.conversiontracking.g;

/* JADX INFO: loaded from: classes3.dex */
public class b extends GoogleConversionReporter {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private Context f64a;

    @Override // com.google.ads.conversiontracking.GoogleConversionReporter
    public void report() {
    }

    public b(Context context) {
        this.f64a = context;
    }

    public void a(String str, long j) {
        try {
            a(this.f64a, new g.c().a(str).a(true).b().a(j), false, true, true);
        } catch (Exception e) {
            Log.e("GoogleConversionReporter", "Error sending ping", e);
        }
    }
}
