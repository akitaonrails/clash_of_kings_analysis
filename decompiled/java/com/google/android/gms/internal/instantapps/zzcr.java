package com.google.android.gms.internal.instantapps;

import com.google.android.gms.internal.instantapps.zzcr;
import com.google.android.gms.internal.instantapps.zzcu;
import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public class zzcr<MessageType extends zzcu<MessageType, BuilderType>, BuilderType extends zzcr<MessageType, BuilderType>> extends zzbf<MessageType, BuilderType> {
    protected MessageType zza;
    protected boolean zzb = false;
    private final MessageType zzc;

    protected zzcr(MessageType messagetype) {
        this.zzc = messagetype;
        this.zza = (MessageType) messagetype.zzf(4, null, null);
    }

    private static final void zza(MessageType messagetype, MessageType messagetype2) {
        zzef.zza().zzb(messagetype.getClass()).zzg(messagetype, messagetype2);
    }

    @Override // com.google.android.gms.internal.instantapps.zzbf
    protected final /* bridge */ /* synthetic */ zzbf zze(zzbg zzbgVar) {
        zzh((zzcu) zzbgVar);
        return this;
    }

    /* JADX WARN: Multi-variable type inference failed */
    @Override // com.google.android.gms.internal.instantapps.zzbf
    /* JADX INFO: renamed from: zzg, reason: merged with bridge method [inline-methods] */
    public final BuilderType clone() {
        BuilderType buildertype = (BuilderType) this.zzc.zzf(5, null, null);
        buildertype.zzh(zzl());
        return buildertype;
    }

    public final BuilderType zzh(MessageType messagetype) {
        if (this.zzb) {
            zzn();
            this.zzb = false;
        }
        zza(this.zza, messagetype);
        return this;
    }

    public final BuilderType zzi(byte[] bArr, int i, int i2, zzci zzciVar) throws zzdc {
        if (this.zzb) {
            zzn();
            this.zzb = false;
        }
        try {
            zzef.zza().zzb(this.zza.getClass()).zzh(this.zza, bArr, 0, i2, new zzbj(zzciVar));
            return this;
        } catch (zzdc e) {
            throw e;
        } catch (IOException e2) {
            throw new RuntimeException("Reading from byte array should not throw IOException.", e2);
        } catch (IndexOutOfBoundsException unused) {
            throw zzdc.zzf();
        }
    }

    public final MessageType zzj() {
        MessageType messagetype = (MessageType) zzl();
        boolean zBooleanValue = Boolean.TRUE.booleanValue();
        boolean z = true;
        byte bByteValue = ((Byte) messagetype.zzf(1, null, null)).byteValue();
        if (bByteValue != 1) {
            if (bByteValue == 0) {
                z = false;
            } else {
                boolean zZzj = zzef.zza().zzb(messagetype.getClass()).zzj(messagetype);
                if (zBooleanValue) {
                    messagetype.zzf(2, true != zZzj ? null : messagetype, null);
                }
                z = zZzj;
            }
        }
        if (z) {
            return messagetype;
        }
        throw new zzev(messagetype);
    }

    @Override // com.google.android.gms.internal.instantapps.zzdw
    /* JADX INFO: renamed from: zzk, reason: merged with bridge method [inline-methods] */
    public MessageType zzl() {
        if (this.zzb) {
            return this.zza;
        }
        MessageType messagetype = this.zza;
        zzef.zza().zzb(messagetype.getClass()).zzf(messagetype);
        this.zzb = true;
        return this.zza;
    }

    @Override // com.google.android.gms.internal.instantapps.zzdy
    public final /* bridge */ /* synthetic */ zzdx zzm() {
        return this.zzc;
    }

    protected void zzn() {
        MessageType messagetype = (MessageType) this.zza.zzf(4, null, null);
        zza(messagetype, this.zza);
        this.zza = messagetype;
    }
}
