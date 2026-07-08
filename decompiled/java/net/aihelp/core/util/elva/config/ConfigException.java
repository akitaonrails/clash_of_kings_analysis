package net.aihelp.core.util.elva.config;

/* JADX INFO: loaded from: classes6.dex */
public class ConfigException extends Exception {
    private static final long serialVersionUID = 7;

    public ConfigException() {
        super("Configuration failed");
    }

    public ConfigException(String str) {
        super(str);
    }

    public ConfigException(String str, Throwable th) {
        super(str, th);
    }

    public ConfigException(Throwable th) {
        super(th);
    }

    public ConfigException(Object obj) {
        this();
        if (obj instanceof Throwable) {
            initCause((Throwable) obj);
        } else {
            initCause(new Exception(obj.toString()));
        }
    }
}
