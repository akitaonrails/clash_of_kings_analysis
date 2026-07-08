package org.hcg.IF.permission;

/* JADX INFO: loaded from: classes7.dex */
public interface PermissionRequestListener {
    void onRequestDenied();

    void onRequestDeniedAndNeverAskAgain();

    void onRequestSucess();
}
