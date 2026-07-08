package net.aihelp.core.ui.image;

import android.graphics.Bitmap;
import net.aihelp.core.ui.image.Picasso;

/* JADX INFO: loaded from: classes6.dex */
class GetAction extends Action<Void> {
    @Override // net.aihelp.core.ui.image.Action
    void complete(Bitmap bitmap, Picasso.LoadedFrom loadedFrom) {
    }

    @Override // net.aihelp.core.ui.image.Action
    public void error(Exception exc) {
    }

    GetAction(Picasso picasso, Request request, int i, int i2, Object obj, String str) {
        super(picasso, null, request, i, i2, 0, null, str, obj, false);
    }
}
