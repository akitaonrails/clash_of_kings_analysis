package org.jboss.netty.handler.codec.serialization;

import com.facebook.internal.FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0;
import java.io.ObjectOutputStream;
import java.io.OutputStream;
import java.util.concurrent.atomic.AtomicReference;
import org.jboss.netty.buffer.ChannelBuffer;
import org.jboss.netty.buffer.ChannelBufferOutputStream;
import org.jboss.netty.buffer.ChannelBuffers;
import org.jboss.netty.channel.Channel;
import org.jboss.netty.channel.ChannelHandlerContext;
import org.jboss.netty.handler.codec.oneone.OneToOneEncoder;

/* JADX INFO: loaded from: classes7.dex */
public class CompatibleObjectEncoder extends OneToOneEncoder {
    private final AtomicReference<ChannelBuffer> buffer;
    private volatile ObjectOutputStream oout;
    private final int resetInterval;
    private int writtenObjects;

    public CompatibleObjectEncoder() {
        this(16);
    }

    public CompatibleObjectEncoder(int i) {
        this.buffer = new AtomicReference<>();
        if (i < 0) {
            throw new IllegalArgumentException("resetInterval: " + i);
        }
        this.resetInterval = i;
    }

    protected ObjectOutputStream newObjectOutputStream(OutputStream outputStream) throws Exception {
        return new ObjectOutputStream(outputStream);
    }

    @Override // org.jboss.netty.handler.codec.oneone.OneToOneEncoder
    protected Object encode(ChannelHandlerContext channelHandlerContext, Channel channel, Object obj) throws Exception {
        ChannelBuffer channelBufferBuffer = buffer(channelHandlerContext);
        ObjectOutputStream objectOutputStream = this.oout;
        int i = this.resetInterval;
        if (i != 0) {
            int i2 = this.writtenObjects + 1;
            this.writtenObjects = i2;
            if (i2 % i == 0) {
                objectOutputStream.reset();
                channelBufferBuffer.discardReadBytes();
            }
        }
        objectOutputStream.writeObject(obj);
        objectOutputStream.flush();
        return channelBufferBuffer.readBytes(channelBufferBuffer.readableBytes());
    }

    private ChannelBuffer buffer(ChannelHandlerContext channelHandlerContext) throws Exception {
        ChannelBuffer channelBuffer = this.buffer.get();
        if (channelBuffer != null) {
            return channelBuffer;
        }
        ChannelBuffer channelBufferDynamicBuffer = ChannelBuffers.dynamicBuffer(channelHandlerContext.getChannel().getConfig().getBufferFactory());
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.buffer, null, channelBufferDynamicBuffer)) {
            try {
                this.oout = newObjectOutputStream(new ChannelBufferOutputStream(channelBufferDynamicBuffer));
                return channelBufferDynamicBuffer;
            } catch (Throwable th) {
                this.oout = null;
                throw th;
            }
        }
        return this.buffer.get();
    }
}
