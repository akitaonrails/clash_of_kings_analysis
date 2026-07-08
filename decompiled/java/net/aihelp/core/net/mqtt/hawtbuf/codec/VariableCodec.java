package net.aihelp.core.net.mqtt.hawtbuf.codec;

/* JADX INFO: loaded from: classes6.dex */
public abstract class VariableCodec<T> implements Codec<T> {
    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public int getFixedSize() {
        return -1;
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public boolean isDeepCopySupported() {
        return false;
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public boolean isEstimatedSizeSupported() {
        return false;
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public T deepCopy(T t) {
        throw new UnsupportedOperationException();
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public int estimatedSize(T t) {
        throw new UnsupportedOperationException();
    }
}
