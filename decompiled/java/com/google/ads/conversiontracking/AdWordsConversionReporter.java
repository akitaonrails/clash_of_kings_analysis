package com.google.ads.conversiontracking;

import android.content.Context;
import android.net.Uri;
import android.util.Log;
import com.google.ads.conversiontracking.g;

/* JADX INFO: loaded from: classes3.dex */
public class AdWordsConversionReporter extends GoogleConversionReporter {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private final Context f55a;
    private final String b;
    private final String c;
    private final g.d d;
    private final String e;
    private final String f;
    private final boolean g;

    public AdWordsConversionReporter(Context context, String str, String str2, String str3, boolean z) {
        this(context, str, str2, str3, null, z);
    }

    public AdWordsConversionReporter(Context context, String str, String str2, String str3, String str4, boolean z) {
        g.d dVar;
        this.f55a = context;
        this.b = str;
        this.c = str2;
        this.e = str3;
        this.f = str4;
        this.g = z;
        if (this instanceof DoubleClickConversionReporter) {
            dVar = g.d.DOUBLECLICK_CONVERSION;
        } else {
            dVar = g.d.GOOGLE_CONVERSION;
        }
        this.d = dVar;
    }

    @Override // com.google.ads.conversiontracking.GoogleConversionReporter
    public void report() {
        boolean z;
        g.c cVarC = new g.c().a(this.b).a(this.d).b(this.c).c(this.e);
        String str = this.f;
        if (str != null) {
            cVarC.d(str);
        }
        if (this.d == g.d.GOOGLE_CONVERSION) {
            c cVarA = c.a(this.f55a);
            cVarA.c(this.b);
            cVarC.a(cVarA.d(this.b));
        }
        if (g.a(this.f55a, cVarC, this.g)) {
            try {
                if (this.d == g.d.GOOGLE_CONVERSION) {
                    cVarC.a(g.a(this.f55a, this.b));
                    z = true;
                } else {
                    z = false;
                }
                a(this.f55a, cVarC, true, this.g, z);
            } catch (Exception e) {
                Log.e("GoogleConversionReporter", "Error sending ping", e);
            }
        }
    }

    public static boolean registerReferrer(Context context, Uri uri) {
        if (uri == null) {
            Log.e("GoogleConversionReporter", "Failed to register referrer from a null click url");
            return false;
        }
        String strValueOf = String.valueOf(uri);
        StringBuilder sb = new StringBuilder(String.valueOf(strValueOf).length() + 13);
        sb.append("Registering: ");
        sb.append(strValueOf);
        Log.i("GoogleConversionReporter", sb.toString());
        g.b bVarA = g.a(uri);
        if (bVarA == null) {
            String strValueOf2 = String.valueOf(uri);
            StringBuilder sb2 = new StringBuilder(String.valueOf(strValueOf2).length() + 31);
            sb2.append("Failed to parse referrer from: ");
            sb2.append(strValueOf2);
            Log.w("GoogleConversionReporter", sb2.toString());
            return false;
        }
        boolean zA = g.a(context, bVarA);
        if (zA) {
            String strValueOf3 = String.valueOf(uri);
            StringBuilder sb3 = new StringBuilder(String.valueOf(strValueOf3).length() + 25);
            sb3.append("Successfully registered: ");
            sb3.append(strValueOf3);
            Log.i("GoogleConversionReporter", sb3.toString());
        } else {
            String strValueOf4 = String.valueOf(uri);
            StringBuilder sb4 = new StringBuilder(String.valueOf(strValueOf4).length() + 20);
            sb4.append("Failed to register: ");
            sb4.append(strValueOf4);
            Log.w("GoogleConversionReporter", sb4.toString());
        }
        return zA;
    }

    public static void reportWithConversionId(Context context, String str, String str2, String str3, boolean z) {
        new AdWordsConversionReporter(context, str, str2, str3, z).report();
    }

    public static void reportWithConversionId(Context context, String str, String str2, String str3, String str4, boolean z) {
        new AdWordsConversionReporter(context, str, str2, str3, str4, z).report();
    }
}
