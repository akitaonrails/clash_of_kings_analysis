package com.google.android.gms.internal.p000authapi;

import android.app.PendingIntent;
import android.os.IInterface;
import android.os.RemoteException;
import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-auth@@20.4.1 */
/* JADX INFO: loaded from: classes4.dex */
public interface zbab extends IInterface {
    void zbb(Status status, PendingIntent pendingIntent) throws RemoteException;
}
