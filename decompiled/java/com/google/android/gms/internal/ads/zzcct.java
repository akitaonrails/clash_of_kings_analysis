package com.google.android.gms.internal.ads;

import android.os.IInterface;
import android.os.RemoteException;
import com.google.android.gms.dynamic.IObjectWrapper;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads-lite@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public interface zzcct extends IInterface {
    IObjectWrapper zze(IObjectWrapper iObjectWrapper, IObjectWrapper iObjectWrapper2, String str, IObjectWrapper iObjectWrapper3) throws RemoteException;

    void zzf(IObjectWrapper iObjectWrapper, zzccx zzccxVar, zzccq zzccqVar) throws RemoteException;

    void zzg(zzbxr zzbxrVar) throws RemoteException;

    void zzh(List list, IObjectWrapper iObjectWrapper, zzbxi zzbxiVar) throws RemoteException;

    void zzi(List list, IObjectWrapper iObjectWrapper, zzbxi zzbxiVar) throws RemoteException;

    void zzj(IObjectWrapper iObjectWrapper) throws RemoteException;

    void zzk(IObjectWrapper iObjectWrapper) throws RemoteException;

    void zzl(List list, IObjectWrapper iObjectWrapper, zzbxi zzbxiVar) throws RemoteException;

    void zzm(List list, IObjectWrapper iObjectWrapper, zzbxi zzbxiVar) throws RemoteException;
}
