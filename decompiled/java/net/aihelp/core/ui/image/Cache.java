package net.aihelp.core.ui.image;

import android.graphics.Bitmap;

/* JADX INFO: loaded from: classes6.dex */
public interface Cache {
    public static final Cache NONE = new Cache() { // from class: net.aihelp.core.ui.image.Cache.1
        @Override // net.aihelp.core.ui.image.Cache
        public void clear() {
        }

        @Override // net.aihelp.core.ui.image.Cache
        public void clearKeyUri(String str) {
        }

        @Override // net.aihelp.core.ui.image.Cache
        public Bitmap get(String str) {
            return null;
        }

        @Override // net.aihelp.core.ui.image.Cache
        public int maxSize() {
            return 0;
        }

        @Override // net.aihelp.core.ui.image.Cache
        public void set(String str, Bitmap bitmap) {
        }

        @Override // net.aihelp.core.ui.image.Cache
        public int size() {
            return 0;
        }
    };

    void clear();

    void clearKeyUri(String str);

    Bitmap get(String str);

    int maxSize();

    void set(String str, Bitmap bitmap);

    int size();
}
