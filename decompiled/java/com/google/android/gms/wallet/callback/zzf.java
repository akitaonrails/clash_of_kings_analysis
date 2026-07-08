package com.google.android.gms.wallet.callback;

import com.google.android.gms.common.internal.safeparcel.SafeParcelableSerializer;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wallet@@19.1.0 */
/* JADX INFO: loaded from: classes5.dex */
final class zzf implements OnCompleteListener {
    private final OnCompleteListener zza;

    zzf(OnCompleteListener onCompleteListener) {
        this.zza = onCompleteListener;
    }

    @Override // com.google.android.gms.wallet.callback.OnCompleteListener
    /* JADX INFO: renamed from: zza, reason: merged with bridge method [inline-methods] */
    public final synchronized void complete(PaymentDataRequestUpdate paymentDataRequestUpdate) {
        OnCompleteListener onCompleteListener = this.zza;
        zzj zzjVarZza = CallbackOutput.zza();
        CallbackOutput callbackOutput = zzjVarZza.zza;
        callbackOutput.zza = 2;
        callbackOutput.zzb = 1;
        byte[] bArrSerializeToBytes = SafeParcelableSerializer.serializeToBytes(paymentDataRequestUpdate);
        CallbackOutput callbackOutput2 = zzjVarZza.zza;
        callbackOutput2.zzc = bArrSerializeToBytes;
        onCompleteListener.complete(callbackOutput2);
    }
}
