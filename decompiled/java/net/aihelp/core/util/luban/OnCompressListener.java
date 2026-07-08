package net.aihelp.core.util.luban;

import java.io.File;

/* JADX INFO: loaded from: classes6.dex */
public interface OnCompressListener {
    void onError(Throwable th);

    void onStart();

    void onSuccess(File file);
}
