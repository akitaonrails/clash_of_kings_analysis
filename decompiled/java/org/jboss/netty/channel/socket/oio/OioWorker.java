package org.jboss.netty.channel.socket.oio;

import java.io.OutputStream;
import java.net.SocketException;
import java.nio.channels.ClosedChannelException;
import java.util.regex.Pattern;
import org.jboss.netty.buffer.ChannelBuffer;
import org.jboss.netty.channel.ChannelFuture;
import org.jboss.netty.channel.Channels;

/* JADX INFO: loaded from: classes7.dex */
class OioWorker implements Runnable {
    private static final Pattern SOCKET_CLOSED_MESSAGE = Pattern.compile("^.*(?:Socket.*closed).*$", 2);
    private final OioSocketChannel channel;

    OioWorker(OioSocketChannel oioSocketChannel) {
        this.channel = oioSocketChannel;
    }

    /* JADX WARN: Removed duplicated region for block: B:39:0x0053 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:40:0x003a A[SYNTHETIC] */
    @Override // java.lang.Runnable
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void run() {
        /*
            r6 = this;
            org.jboss.netty.channel.socket.oio.OioSocketChannel r0 = r6.channel
            java.lang.Thread r1 = java.lang.Thread.currentThread()
            r0.workerThread = r1
            org.jboss.netty.channel.socket.oio.OioSocketChannel r0 = r6.channel
            java.io.PushbackInputStream r0 = r0.getInputStream()
        Le:
            org.jboss.netty.channel.socket.oio.OioSocketChannel r1 = r6.channel
            boolean r1 = r1.isOpen()
            if (r1 == 0) goto L72
            org.jboss.netty.channel.socket.oio.OioSocketChannel r1 = r6.channel
            java.lang.Object r1 = r1.interestOpsLock
            monitor-enter(r1)
        L1b:
            org.jboss.netty.channel.socket.oio.OioSocketChannel r2 = r6.channel     // Catch: java.lang.Throwable -> L6f
            boolean r2 = r2.isReadable()     // Catch: java.lang.Throwable -> L6f
            if (r2 != 0) goto L33
            org.jboss.netty.channel.socket.oio.OioSocketChannel r2 = r6.channel     // Catch: java.lang.InterruptedException -> L2b java.lang.Throwable -> L6f
            java.lang.Object r2 = r2.interestOpsLock     // Catch: java.lang.InterruptedException -> L2b java.lang.Throwable -> L6f
            r2.wait()     // Catch: java.lang.InterruptedException -> L2b java.lang.Throwable -> L6f
            goto L1b
        L2b:
            org.jboss.netty.channel.socket.oio.OioSocketChannel r2 = r6.channel     // Catch: java.lang.Throwable -> L6f
            boolean r2 = r2.isOpen()     // Catch: java.lang.Throwable -> L6f
            if (r2 != 0) goto L1b
        L33:
            monitor-exit(r1)     // Catch: java.lang.Throwable -> L6f
            int r1 = r0.available()     // Catch: java.lang.Throwable -> L5e
            if (r1 <= 0) goto L53
            byte[] r1 = new byte[r1]     // Catch: java.lang.Throwable -> L5e
            int r2 = r0.read(r1)     // Catch: java.lang.Throwable -> L5e
            org.jboss.netty.channel.socket.oio.OioSocketChannel r3 = r6.channel
            org.jboss.netty.channel.socket.SocketChannelConfig r4 = r3.getConfig()
            org.jboss.netty.buffer.ChannelBufferFactory r4 = r4.getBufferFactory()
            r5 = 0
            org.jboss.netty.buffer.ChannelBuffer r1 = r4.getBuffer(r1, r5, r2)
            org.jboss.netty.channel.Channels.fireMessageReceived(r3, r1)
            goto Le
        L53:
            int r1 = r0.read()     // Catch: java.lang.Throwable -> L5e
            if (r1 >= 0) goto L5a
            goto L72
        L5a:
            r0.unread(r1)     // Catch: java.lang.Throwable -> L5e
            goto Le
        L5e:
            r0 = move-exception
            org.jboss.netty.channel.socket.oio.OioSocketChannel r1 = r6.channel
            java.net.Socket r1 = r1.socket
            boolean r1 = r1.isClosed()
            if (r1 != 0) goto L72
            org.jboss.netty.channel.socket.oio.OioSocketChannel r1 = r6.channel
            org.jboss.netty.channel.Channels.fireExceptionCaught(r1, r0)
            goto L72
        L6f:
            r0 = move-exception
            monitor-exit(r1)     // Catch: java.lang.Throwable -> L6f
            throw r0
        L72:
            org.jboss.netty.channel.socket.oio.OioSocketChannel r0 = r6.channel
            r1 = 0
            r0.workerThread = r1
            org.jboss.netty.channel.socket.oio.OioSocketChannel r0 = r6.channel
            org.jboss.netty.channel.ChannelFuture r1 = org.jboss.netty.channel.Channels.succeededFuture(r0)
            close(r0, r1)
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: org.jboss.netty.channel.socket.oio.OioWorker.run():void");
    }

    static void write(OioSocketChannel oioSocketChannel, ChannelFuture channelFuture, Object obj) {
        OutputStream outputStream = oioSocketChannel.getOutputStream();
        if (outputStream == null) {
            ClosedChannelException closedChannelException = new ClosedChannelException();
            channelFuture.setFailure(closedChannelException);
            Channels.fireExceptionCaught(oioSocketChannel, closedChannelException);
            return;
        }
        try {
            ChannelBuffer channelBuffer = (ChannelBuffer) obj;
            int i = channelBuffer.readableBytes();
            synchronized (outputStream) {
                channelBuffer.getBytes(channelBuffer.readerIndex(), outputStream, i);
            }
            Channels.fireWriteComplete(oioSocketChannel, i);
            channelFuture.setSuccess();
        } catch (Throwable th) {
            th = th;
            if ((th instanceof SocketException) && SOCKET_CLOSED_MESSAGE.matcher(String.valueOf(th.getMessage())).matches()) {
                th = new ClosedChannelException();
            }
            channelFuture.setFailure(th);
            Channels.fireExceptionCaught(oioSocketChannel, th);
        }
    }

    static void setInterestOps(OioSocketChannel oioSocketChannel, ChannelFuture channelFuture, int i) {
        int interestOps = (i & (-5)) | (oioSocketChannel.getInterestOps() & 4);
        try {
            boolean z = false;
            if (oioSocketChannel.getInterestOps() != interestOps) {
                if ((interestOps & 1) != 0) {
                    oioSocketChannel.setInterestOpsNow(1);
                } else {
                    oioSocketChannel.setInterestOpsNow(0);
                }
                z = true;
            }
            channelFuture.setSuccess();
            if (z) {
                synchronized (oioSocketChannel.interestOpsLock) {
                    oioSocketChannel.setInterestOpsNow(interestOps);
                    Thread threadCurrentThread = Thread.currentThread();
                    Thread thread = oioSocketChannel.workerThread;
                    if (thread != null && threadCurrentThread != thread) {
                        thread.interrupt();
                    }
                }
                Channels.fireChannelInterestChanged(oioSocketChannel);
            }
        } catch (Throwable th) {
            channelFuture.setFailure(th);
            Channels.fireExceptionCaught(oioSocketChannel, th);
        }
    }

    static void close(OioSocketChannel oioSocketChannel, ChannelFuture channelFuture) {
        boolean zIsConnected = oioSocketChannel.isConnected();
        boolean zIsBound = oioSocketChannel.isBound();
        try {
            oioSocketChannel.socket.close();
            if (oioSocketChannel.setClosed()) {
                channelFuture.setSuccess();
                if (zIsConnected) {
                    Thread threadCurrentThread = Thread.currentThread();
                    Thread thread = oioSocketChannel.workerThread;
                    if (thread != null && threadCurrentThread != thread) {
                        thread.interrupt();
                    }
                    Channels.fireChannelDisconnected(oioSocketChannel);
                }
                if (zIsBound) {
                    Channels.fireChannelUnbound(oioSocketChannel);
                }
                Channels.fireChannelClosed(oioSocketChannel);
                return;
            }
            channelFuture.setSuccess();
        } catch (Throwable th) {
            channelFuture.setFailure(th);
            Channels.fireExceptionCaught(oioSocketChannel, th);
        }
    }
}
