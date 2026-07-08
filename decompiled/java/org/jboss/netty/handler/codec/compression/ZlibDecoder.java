package org.jboss.netty.handler.codec.compression;

import org.jboss.netty.buffer.ChannelBuffer;
import org.jboss.netty.buffer.ChannelBuffers;
import org.jboss.netty.channel.Channel;
import org.jboss.netty.channel.ChannelHandlerContext;
import org.jboss.netty.handler.codec.oneone.OneToOneDecoder;
import org.jboss.netty.util.internal.jzlib.JZlib;
import org.jboss.netty.util.internal.jzlib.ZStream;

/* JADX INFO: loaded from: classes7.dex */
public class ZlibDecoder extends OneToOneDecoder {
    private volatile boolean finished;
    private final ZStream z;

    public ZlibDecoder() {
        this(ZlibWrapper.ZLIB);
    }

    public ZlibDecoder(ZlibWrapper zlibWrapper) {
        ZStream zStream = new ZStream();
        this.z = zStream;
        if (zlibWrapper == null) {
            throw new NullPointerException("wrapper");
        }
        synchronized (zStream) {
            int iInflateInit = zStream.inflateInit(ZlibUtil.convertWrapperType(zlibWrapper));
            if (iInflateInit != 0) {
                ZlibUtil.fail(zStream, "initialization failure", iInflateInit);
            }
        }
    }

    public ZlibDecoder(byte[] bArr) {
        ZStream zStream = new ZStream();
        this.z = zStream;
        if (bArr == null) {
            throw new NullPointerException("dictionary");
        }
        synchronized (zStream) {
            int iInflateInit = zStream.inflateInit(JZlib.W_ZLIB);
            if (iInflateInit != 0) {
                ZlibUtil.fail(zStream, "initialization failure", iInflateInit);
            } else {
                int iInflateSetDictionary = zStream.inflateSetDictionary(bArr, bArr.length);
                if (iInflateSetDictionary != 0) {
                    ZlibUtil.fail(zStream, "failed to set the dictionary", iInflateSetDictionary);
                }
            }
        }
    }

    public boolean isClosed() {
        return this.finished;
    }

    @Override // org.jboss.netty.handler.codec.oneone.OneToOneDecoder
    protected Object decode(ChannelHandlerContext channelHandlerContext, Channel channel, Object obj) throws Exception {
        if (!(obj instanceof ChannelBuffer) || this.finished) {
            return obj;
        }
        synchronized (this.z) {
            try {
                ChannelBuffer channelBuffer = (ChannelBuffer) obj;
                int i = channelBuffer.readableBytes();
                byte[] bArr = new byte[i];
                channelBuffer.readBytes(bArr);
                this.z.next_in = bArr;
                this.z.next_in_index = 0;
                this.z.avail_in = i;
                int i2 = i << 1;
                byte[] bArr2 = new byte[i2];
                ChannelBuffer channelBufferDynamicBuffer = ChannelBuffers.dynamicBuffer(channelBuffer.order(), i2, channelHandlerContext.getChannel().getConfig().getBufferFactory());
                this.z.next_out = bArr2;
                this.z.next_out_index = 0;
                this.z.avail_out = i2;
                do {
                    int iInflate = this.z.inflate(2);
                    if (iInflate == -5 || iInflate == 0 || iInflate == 1) {
                        channelBufferDynamicBuffer.writeBytes(bArr2, 0, this.z.next_out_index);
                        this.z.next_out_index = 0;
                        this.z.avail_out = i2;
                        if (iInflate == 1) {
                            this.finished = true;
                            this.z.inflateEnd();
                        }
                    } else {
                        ZlibUtil.fail(this.z, "decompression failure", iInflate);
                    }
                } while (this.z.avail_in > 0);
                if (channelBufferDynamicBuffer.writerIndex() != 0) {
                    return channelBufferDynamicBuffer;
                }
                return null;
            } finally {
                this.z.next_in = null;
                this.z.next_out = null;
            }
        }
    }
}
