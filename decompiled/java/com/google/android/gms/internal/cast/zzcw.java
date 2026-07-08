package com.google.android.gms.internal.cast;

import android.hardware.display.DisplayManager;
import android.os.RemoteException;
import android.view.Display;
import android.view.Surface;
import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzcw extends zzcv {
    final /* synthetic */ zzcy zza;
    private final zzdd zzb;

    public zzcw(zzcy zzcyVar, zzdd zzddVar) {
        this.zza = zzcyVar;
        this.zzb = zzddVar;
    }

    /* JADX WARN: Multi-variable type inference failed */
    @Override // com.google.android.gms.internal.cast.zzcv, com.google.android.gms.internal.cast.zzdf
    public final void zzb(int i, int i2, Surface surface) {
        zzda.zza.d("onConnected", new Object[0]);
        DisplayManager displayManager = (DisplayManager) this.zzb.getContext().getSystemService("display");
        if (displayManager == null) {
            zzda.zza.e("Unable to get the display manager", new Object[0]);
            this.zza.setResult(new zzcz(Status.RESULT_INTERNAL_ERROR));
            return;
        }
        zzda.zzf(this.zza.zzc);
        this.zza.zzc.zzc = displayManager.createVirtualDisplay("private_display", i, i2, ((i < i2 ? i : i2) * 320) / 1080, surface, 2);
        zzda zzdaVar = this.zza.zzc;
        if (zzdaVar.zzc == null) {
            zzda.zza.e("Unable to create virtual display", new Object[0]);
            this.zza.setResult(new zzcz(Status.RESULT_INTERNAL_ERROR));
        } else {
            if (zzdaVar.zzc.getDisplay() == null) {
                zzda.zza.e("Virtual display does not have a display", new Object[0]);
                this.zza.setResult(new zzcz(Status.RESULT_INTERNAL_ERROR));
                return;
            }
            try {
                ((zzdg) this.zzb.getService()).zzf(this, this.zza.zzc.zzc.getDisplay().getDisplayId());
            } catch (RemoteException | IllegalStateException unused) {
                zzda.zza.e("Unable to provision the route's new virtual Display", new Object[0]);
                this.zza.setResult(new zzcz(Status.RESULT_INTERNAL_ERROR));
            }
        }
    }

    @Override // com.google.android.gms.internal.cast.zzcv, com.google.android.gms.internal.cast.zzdf
    public final void zzc() {
        zzda.zza.d("onConnectedWithDisplay", new Object[0]);
        zzda zzdaVar = this.zza.zzc;
        if (zzdaVar.zzc == null) {
            zzda.zza.e("There is no virtual display", new Object[0]);
            this.zza.setResult(new zzcz(Status.RESULT_INTERNAL_ERROR));
            return;
        }
        Display display = zzdaVar.zzc.getDisplay();
        if (display != null) {
            this.zza.setResult(new zzcz(display));
        } else {
            zzda.zza.e("Virtual display no longer has a display", new Object[0]);
            this.zza.setResult(new zzcz(Status.RESULT_INTERNAL_ERROR));
        }
    }

    @Override // com.google.android.gms.internal.cast.zzcv, com.google.android.gms.internal.cast.zzdf
    public final void zzd(int i) throws RemoteException {
        zzda.zza.d("onError: %d", Integer.valueOf(i));
        zzda.zzf(this.zza.zzc);
        this.zza.setResult(new zzcz(Status.RESULT_INTERNAL_ERROR));
    }
}
