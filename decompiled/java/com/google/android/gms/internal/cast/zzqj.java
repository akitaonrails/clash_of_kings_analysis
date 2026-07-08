package com.google.android.gms.internal.cast;

import com.google.android.gms.internal.cast.zzqj;
import com.google.android.gms.internal.cast.zzqm;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public class zzqj<MessageType extends zzqm<MessageType, BuilderType>, BuilderType extends zzqj<MessageType, BuilderType>> extends zzpd<MessageType, BuilderType> {
    protected zzqm zza;
    private final zzqm zzb;

    protected zzqj(MessageType messagetype) {
        this.zzb = messagetype;
        if (messagetype.zzK()) {
            throw new IllegalArgumentException("Default instance must be immutable.");
        }
        this.zza = messagetype.zzx();
    }

    private static void zza(Object obj, Object obj2) {
        zzsc.zza().zzb(obj.getClass()).zze(obj, obj2);
    }

    @Override // com.google.android.gms.internal.cast.zzpd
    /* JADX INFO: renamed from: zzn, reason: merged with bridge method [inline-methods] */
    public final zzqj clone() {
        zzqj zzqjVar = (zzqj) this.zzb.zzb(5, null, null);
        zzqjVar.zza = zzr();
        return zzqjVar;
    }

    public final zzqj zzo(zzqm zzqmVar) {
        if (!this.zzb.equals(zzqmVar)) {
            if (!this.zza.zzK()) {
                zzu();
            }
            zza(this.zza, zzqmVar);
        }
        return this;
    }

    /* JADX WARN: Code restructure failed: missing block: B:12:0x0036, code lost:
    
        if (r4 != false) goto L13;
     */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final MessageType zzp() {
        /*
            r6 = this;
            com.google.android.gms.internal.cast.zzqm r0 = r6.zzr()
            java.lang.Boolean r1 = java.lang.Boolean.TRUE
            boolean r1 = r1.booleanValue()
            r2 = 1
            r3 = 0
            java.lang.Object r4 = r0.zzb(r2, r3, r3)
            java.lang.Byte r4 = (java.lang.Byte) r4
            byte r4 = r4.byteValue()
            if (r4 != r2) goto L19
            goto L38
        L19:
            if (r4 == 0) goto L39
            com.google.android.gms.internal.cast.zzsc r4 = com.google.android.gms.internal.cast.zzsc.zza()
            java.lang.Class r5 = r0.getClass()
            com.google.android.gms.internal.cast.zzsf r4 = r4.zzb(r5)
            boolean r4 = r4.zzh(r0)
            if (r1 == 0) goto L36
            if (r2 == r4) goto L31
            r1 = r3
            goto L32
        L31:
            r1 = r0
        L32:
            r2 = 2
            r0.zzb(r2, r1, r3)
        L36:
            if (r4 == 0) goto L39
        L38:
            return r0
        L39:
            com.google.android.gms.internal.cast.zzsv r1 = new com.google.android.gms.internal.cast.zzsv
            r1.<init>(r0)
            throw r1
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.cast.zzqj.zzp():com.google.android.gms.internal.cast.zzqm");
    }

    @Override // com.google.android.gms.internal.cast.zzrt
    /* JADX INFO: renamed from: zzq, reason: merged with bridge method [inline-methods] */
    public MessageType zzr() {
        if (!this.zza.zzK()) {
            return (MessageType) this.zza;
        }
        this.zza.zzF();
        return (MessageType) this.zza;
    }

    @Override // com.google.android.gms.internal.cast.zzrv
    public final /* bridge */ /* synthetic */ zzru zzs() {
        throw null;
    }

    protected final void zzt() {
        if (this.zza.zzK()) {
            return;
        }
        zzu();
    }

    protected void zzu() {
        zzqm zzqmVarZzx = this.zzb.zzx();
        zza(zzqmVarZzx, this.zza);
        this.zza = zzqmVarZzx;
    }
}
