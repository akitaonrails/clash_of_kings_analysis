package net.aihelp.core.util.permission;

/* JADX INFO: loaded from: classes6.dex */
public interface IPermissionCallback {
    void onPermissionDenied();

    void onPermissionIgnored();

    void onPermissionRational();
}
