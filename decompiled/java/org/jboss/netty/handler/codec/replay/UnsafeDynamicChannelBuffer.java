package org.jboss.netty.handler.codec.replay;

import org.jboss.netty.buffer.ChannelBufferFactory;
import org.jboss.netty.buffer.DynamicChannelBuffer;

/* JADX INFO: loaded from: classes7.dex */
class UnsafeDynamicChannelBuffer extends DynamicChannelBuffer {
    @Override // org.jboss.netty.buffer.AbstractChannelBuffer
    protected void checkReadableBytes(int i) {
    }

    UnsafeDynamicChannelBuffer(ChannelBufferFactory channelBufferFactory) {
        super(channelBufferFactory.getDefaultOrder(), 256, channelBufferFactory);
    }
}
