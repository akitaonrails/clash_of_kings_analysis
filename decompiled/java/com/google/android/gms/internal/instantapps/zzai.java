package com.google.android.gms.internal.instantapps;

import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import com.google.android.gms.common.internal.Preconditions;
import com.google.android.gms.instantapps.InstantAppIntentData;
import com.google.android.gms.instantapps.InstantApps;
import com.google.android.gms.instantapps.LaunchData;
import com.google.android.gms.instantapps.Launcher;
import com.google.android.gms.tasks.Task;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzai implements Launcher {
    private static zzai zza;
    private final Context zzb;
    private final zzad zzc = new zzad();

    zzai(Context context) {
        this.zzb = context;
    }

    public static synchronized zzai zza(Context context) {
        Preconditions.checkNotNull(context);
        Context applicationContext = context.getApplicationContext();
        zzai zzaiVar = zza;
        if (zzaiVar == null || zzaiVar.zzb != applicationContext) {
            zza = new zzai(applicationContext);
        }
        return zza;
    }

    @Override // com.google.android.gms.instantapps.Launcher
    public final InstantAppIntentData getInstantAppIntentData(String str, Intent intent) {
        return zzaf.zza(this.zzb, str, intent, new zzaq(), Bundle.EMPTY);
    }

    @Override // com.google.android.gms.instantapps.Launcher
    public final Task<LaunchData> getInstantAppLaunchData(String str) {
        return InstantApps.getInstantAppsClient(this.zzb).zza(str);
    }

    @Override // com.google.android.gms.instantapps.Launcher
    public final boolean initializeIntentClient() {
        return zzaf.zzc(this.zzb);
    }
}
