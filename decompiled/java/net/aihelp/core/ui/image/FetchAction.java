package net.aihelp.core.ui.image;

import android.graphics.Bitmap;
import net.aihelp.core.ui.image.Picasso;

/* JADX INFO: loaded from: classes6.dex */
class FetchAction extends Action<Object> {
    private Callback callback;
    private final Object target;

    FetchAction(Picasso picasso, Request request, int i, int i2, Object obj, String str, Callback callback) {
        super(picasso, null, request, i, i2, 0, null, str, obj, false);
        this.target = new Object();
        this.callback = callback;
    }

    @Override // net.aihelp.core.ui.image.Action
    void complete(Bitmap bitmap, Picasso.LoadedFrom loadedFrom) {
        Callback callback = this.callback;
        if (callback != null) {
            callback.onSuccess();
        }
    }

    @Override // net.aihelp.core.ui.image.Action
    void error(Exception exc) {
        Callback callback = this.callback;
        if (callback != null) {
            callback.onError(exc);
        }
    }

    @Override // net.aihelp.core.ui.image.Action
    void cancel() {
        super.cancel();
        this.callback = null;
    }

    @Override // net.aihelp.core.ui.image.Action
    Object getTarget() {
        return this.target;
    }
}
