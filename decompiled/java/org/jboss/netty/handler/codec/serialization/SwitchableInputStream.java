package org.jboss.netty.handler.codec.serialization;

import java.io.FilterInputStream;
import java.io.InputStream;

/* JADX INFO: loaded from: classes7.dex */
final class SwitchableInputStream extends FilterInputStream {
    SwitchableInputStream() {
        super(null);
    }

    void switchStream(InputStream inputStream) {
        this.in = inputStream;
    }
}
