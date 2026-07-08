package net.aihelp.core.util.bus;

import android.os.Looper;

/* JADX INFO: loaded from: classes6.dex */
public interface MainThreadSupport {
    Poster createPoster(EventBus eventBus);

    boolean isMainThread();

    public static class AndroidHandlerMainThreadSupport implements MainThreadSupport {
        private final Looper looper;

        public AndroidHandlerMainThreadSupport(Looper looper) {
            this.looper = looper;
        }

        @Override // net.aihelp.core.util.bus.MainThreadSupport
        public boolean isMainThread() {
            return this.looper == Looper.myLooper();
        }

        @Override // net.aihelp.core.util.bus.MainThreadSupport
        public Poster createPoster(EventBus eventBus) {
            return new HandlerPoster(eventBus, this.looper, 10);
        }
    }
}
