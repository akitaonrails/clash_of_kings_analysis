package net.aihelp.core.ui.image;

/* JADX INFO: loaded from: classes6.dex */
public interface Callback {

    public static class EmptyCallback implements Callback {
        @Override // net.aihelp.core.ui.image.Callback
        public void onError(Exception exc) {
        }

        @Override // net.aihelp.core.ui.image.Callback
        public void onSuccess() {
        }
    }

    void onError(Exception exc);

    void onSuccess();
}
