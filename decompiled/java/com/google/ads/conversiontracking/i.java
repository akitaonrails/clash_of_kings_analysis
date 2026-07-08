package com.google.ads.conversiontracking;

import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.RemoteException;
import android.util.Log;
import com.google.ads.conversiontracking.q;
import java.io.IOException;

/* JADX INFO: loaded from: classes3.dex */
public final class i {

    public static final class a {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        private final String f81a;
        private final boolean b;

        public a(String str, boolean z) {
            this.f81a = str;
            this.b = z;
        }

        public String a() {
            return this.f81a;
        }

        public boolean b() {
            return this.b;
        }
    }

    public static a a(Context context) throws IllegalStateException, k, IOException, j {
        p.a("Calling this from your main thread can lead to deadlock");
        return a(context, b(context));
    }

    static a a(Context context, n nVar) throws IOException {
        try {
            try {
                q qVarA = q.a.a(nVar.a());
                return new a(qVarA.a(), qVarA.a(true));
            } finally {
                try {
                    context.unbindService(nVar);
                } catch (IllegalArgumentException e) {
                    Log.i("AdvertisingIdClient", "getAdvertisingIdInfo unbindService failed.", e);
                }
            }
        } catch (RemoteException e2) {
            Log.i("AdvertisingIdClient", "GMS remote exception ", e2);
            throw new IOException("Remote exception");
        } catch (InterruptedException unused) {
            throw new IOException("Interrupted exception");
        }
    }

    private static n b(Context context) throws k, IOException, j {
        try {
            context.getPackageManager().getPackageInfo("com.android.vending", 0);
            try {
                l.b(context);
                n nVar = new n();
                Intent intent = new Intent("com.google.android.gms.ads.identifier.service.START");
                intent.setPackage("com.google.android.gms");
                if (context.bindService(intent, nVar, 1)) {
                    return nVar;
                }
                throw new IOException("Connection failure");
            } catch (j e) {
                throw new IOException(e);
            }
        } catch (PackageManager.NameNotFoundException unused) {
            throw new j(9);
        }
    }
}
