package net.aihelp.core.util.concurrent;

/* JADX INFO: loaded from: classes6.dex */
public class ApiExecutorFactory {
    public static ApiExecutor getHandlerExecutor() {
        return LazyHolder.HANDLER_EXECUTOR;
    }

    private static class LazyHolder {
        static final ApiExecutor HANDLER_EXECUTOR = new HandlerThreadExecutor("AIHelp-Worker-Thread");

        private LazyHolder() {
        }
    }
}
