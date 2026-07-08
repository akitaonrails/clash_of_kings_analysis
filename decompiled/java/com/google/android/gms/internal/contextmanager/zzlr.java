package com.google.android.gms.internal.contextmanager;

import java.io.IOException;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzlr extends zzlq<zzmc> {
    zzlr() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlq
    final int zza(Map.Entry<?, ?> entry) {
        return 106879161;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlq
    final zzlu<zzmc> zzb(Object obj) {
        return ((zzmb) obj).zza;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlq
    final zzlu<zzmc> zzc(Object obj) {
        return ((zzmb) obj).zzc();
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlq
    final Object zzd(zzlp zzlpVar, zznn zznnVar, int i) {
        return zzlpVar.zzc(zznnVar, i);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlq
    final void zze(Object obj) {
        ((zzmb) obj).zza.zzg();
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlq
    final boolean zzf(zznn zznnVar) {
        return zznnVar instanceof zzmb;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlq
    final void zzg(zzll zzllVar, Map.Entry<?, ?> entry) throws IOException {
        zzpd zzpdVar = zzpd.DOUBLE;
        switch (r0.zzb) {
            case DOUBLE:
                zzllVar.zzf(106879161, ((Double) entry.getValue()).doubleValue());
                break;
            case FLOAT:
                zzllVar.zzo(106879161, ((Float) entry.getValue()).floatValue());
                break;
            case INT64:
                zzllVar.zzt(106879161, ((Long) entry.getValue()).longValue());
                break;
            case UINT64:
                zzllVar.zzK(106879161, ((Long) entry.getValue()).longValue());
                break;
            case INT32:
                zzllVar.zzr(106879161, ((Integer) entry.getValue()).intValue());
                break;
            case FIXED64:
                zzllVar.zzm(106879161, ((Long) entry.getValue()).longValue());
                break;
            case FIXED32:
                zzllVar.zzk(106879161, ((Integer) entry.getValue()).intValue());
                break;
            case BOOL:
                zzllVar.zzb(106879161, ((Boolean) entry.getValue()).booleanValue());
                break;
            case STRING:
                zzllVar.zzG(106879161, (String) entry.getValue());
                break;
            case GROUP:
                zzllVar.zzq(106879161, entry.getValue(), zznw.zza().zzb(entry.getValue().getClass()));
                break;
            case MESSAGE:
                zzllVar.zzv(106879161, entry.getValue(), zznw.zza().zzb(entry.getValue().getClass()));
                break;
            case BYTES:
                zzllVar.zzd(106879161, (zzld) entry.getValue());
                break;
            case UINT32:
                zzllVar.zzI(106879161, ((Integer) entry.getValue()).intValue());
                break;
            case ENUM:
                zzllVar.zzr(106879161, ((Integer) entry.getValue()).intValue());
                break;
            case SFIXED32:
                zzllVar.zzx(106879161, ((Integer) entry.getValue()).intValue());
                break;
            case SFIXED64:
                zzllVar.zzz(106879161, ((Long) entry.getValue()).longValue());
                break;
            case SINT32:
                zzllVar.zzB(106879161, ((Integer) entry.getValue()).intValue());
                break;
            case SINT64:
                zzllVar.zzD(106879161, ((Long) entry.getValue()).longValue());
                break;
        }
    }
}
