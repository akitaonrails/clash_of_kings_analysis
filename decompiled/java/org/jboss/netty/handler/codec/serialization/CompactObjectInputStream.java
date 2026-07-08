package org.jboss.netty.handler.codec.serialization;

import java.io.EOFException;
import java.io.IOException;
import java.io.InputStream;
import java.io.ObjectInputStream;
import java.io.ObjectStreamClass;
import java.io.StreamCorruptedException;

/* JADX INFO: loaded from: classes7.dex */
class CompactObjectInputStream extends ObjectInputStream {
    private final ClassLoader classLoader;

    CompactObjectInputStream(InputStream inputStream) throws IOException {
        this(inputStream, null);
    }

    CompactObjectInputStream(InputStream inputStream, ClassLoader classLoader) throws IOException {
        super(inputStream);
        this.classLoader = classLoader;
    }

    @Override // java.io.ObjectInputStream
    protected void readStreamHeader() throws IOException {
        int i = readByte() & 255;
        if (i == 5) {
            return;
        }
        throw new StreamCorruptedException("Unsupported version: " + i);
    }

    @Override // java.io.ObjectInputStream
    protected ObjectStreamClass readClassDescriptor() throws IOException, ClassNotFoundException {
        int i = read();
        if (i < 0) {
            throw new EOFException();
        }
        if (i == 0) {
            return super.readClassDescriptor();
        }
        if (i == 1) {
            return ObjectStreamClass.lookup(loadClass(readUTF()));
        }
        throw new StreamCorruptedException("Unexpected class descriptor type: " + i);
    }

    @Override // java.io.ObjectInputStream
    protected Class<?> resolveClass(ObjectStreamClass objectStreamClass) throws IOException, ClassNotFoundException {
        try {
            return loadClass(objectStreamClass.getName());
        } catch (ClassNotFoundException unused) {
            return super.resolveClass(objectStreamClass);
        }
    }

    protected Class<?> loadClass(String str) throws ClassNotFoundException {
        ClassLoader contextClassLoader = this.classLoader;
        if (contextClassLoader == null) {
            contextClassLoader = Thread.currentThread().getContextClassLoader();
        }
        if (contextClassLoader != null) {
            return contextClassLoader.loadClass(str);
        }
        return Class.forName(str);
    }
}
