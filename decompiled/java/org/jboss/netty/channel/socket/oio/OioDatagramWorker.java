package org.jboss.netty.channel.socket.oio;

import java.io.InterruptedIOException;
import java.net.DatagramPacket;
import java.net.MulticastSocket;
import java.net.SocketAddress;
import java.nio.ByteBuffer;
import org.jboss.netty.buffer.ChannelBuffer;
import org.jboss.netty.channel.ChannelFuture;
import org.jboss.netty.channel.Channels;

/* JADX INFO: loaded from: classes7.dex */
class OioDatagramWorker implements Runnable {
    private final OioDatagramChannel channel;

    OioDatagramWorker(OioDatagramChannel oioDatagramChannel) {
        this.channel = oioDatagramChannel;
    }

    @Override // java.lang.Runnable
    public void run() {
        this.channel.workerThread = Thread.currentThread();
        MulticastSocket multicastSocket = this.channel.socket;
        while (this.channel.isOpen()) {
            synchronized (this.channel.interestOpsLock) {
                while (!this.channel.isReadable()) {
                    try {
                        this.channel.interestOpsLock.wait();
                    } catch (InterruptedException unused) {
                        if (!this.channel.isOpen()) {
                            int iNextReceiveBufferSize = this.channel.getConfig().getReceiveBufferSizePredictor().nextReceiveBufferSize();
                            byte[] bArr = new byte[iNextReceiveBufferSize];
                            DatagramPacket datagramPacket = new DatagramPacket(bArr, iNextReceiveBufferSize);
                            multicastSocket.receive(datagramPacket);
                            OioDatagramChannel oioDatagramChannel = this.channel;
                            Channels.fireMessageReceived(oioDatagramChannel, oioDatagramChannel.getConfig().getBufferFactory().getBuffer(bArr, 0, datagramPacket.getLength()), datagramPacket.getSocketAddress());
                        }
                    }
                }
            }
            int iNextReceiveBufferSize2 = this.channel.getConfig().getReceiveBufferSizePredictor().nextReceiveBufferSize();
            byte[] bArr2 = new byte[iNextReceiveBufferSize2];
            DatagramPacket datagramPacket2 = new DatagramPacket(bArr2, iNextReceiveBufferSize2);
            try {
                multicastSocket.receive(datagramPacket2);
                OioDatagramChannel oioDatagramChannel2 = this.channel;
                Channels.fireMessageReceived(oioDatagramChannel2, oioDatagramChannel2.getConfig().getBufferFactory().getBuffer(bArr2, 0, datagramPacket2.getLength()), datagramPacket2.getSocketAddress());
            } catch (InterruptedIOException unused2) {
            } catch (Throwable th) {
                if (!this.channel.socket.isClosed()) {
                    Channels.fireExceptionCaught(this.channel, th);
                }
            }
        }
        this.channel.workerThread = null;
        OioDatagramChannel oioDatagramChannel3 = this.channel;
        close(oioDatagramChannel3, Channels.succeededFuture(oioDatagramChannel3));
    }

    static void write(OioDatagramChannel oioDatagramChannel, ChannelFuture channelFuture, Object obj, SocketAddress socketAddress) {
        DatagramPacket datagramPacket;
        try {
            ChannelBuffer channelBuffer = (ChannelBuffer) obj;
            int i = channelBuffer.readableBytes();
            ByteBuffer byteBuffer = channelBuffer.toByteBuffer();
            if (byteBuffer.hasArray()) {
                datagramPacket = new DatagramPacket(byteBuffer.array(), byteBuffer.arrayOffset(), i);
            } else {
                byte[] bArr = new byte[i];
                channelBuffer.getBytes(0, bArr);
                datagramPacket = new DatagramPacket(bArr, i);
            }
            if (socketAddress != null) {
                datagramPacket.setSocketAddress(socketAddress);
            }
            oioDatagramChannel.socket.send(datagramPacket);
            Channels.fireWriteComplete(oioDatagramChannel, i);
            channelFuture.setSuccess();
        } catch (Throwable th) {
            channelFuture.setFailure(th);
            Channels.fireExceptionCaught(oioDatagramChannel, th);
        }
    }

    static void setInterestOps(OioDatagramChannel oioDatagramChannel, ChannelFuture channelFuture, int i) {
        int interestOps = (i & (-5)) | (oioDatagramChannel.getInterestOps() & 4);
        try {
            boolean z = false;
            if (oioDatagramChannel.getInterestOps() != interestOps) {
                if ((interestOps & 1) != 0) {
                    oioDatagramChannel.setInterestOpsNow(1);
                } else {
                    oioDatagramChannel.setInterestOpsNow(0);
                }
                z = true;
            }
            channelFuture.setSuccess();
            if (z) {
                synchronized (oioDatagramChannel.interestOpsLock) {
                    oioDatagramChannel.setInterestOpsNow(interestOps);
                    Thread threadCurrentThread = Thread.currentThread();
                    Thread thread = oioDatagramChannel.workerThread;
                    if (thread != null && threadCurrentThread != thread) {
                        thread.interrupt();
                    }
                }
                Channels.fireChannelInterestChanged(oioDatagramChannel);
            }
        } catch (Throwable th) {
            channelFuture.setFailure(th);
            Channels.fireExceptionCaught(oioDatagramChannel, th);
        }
    }

    static void disconnect(OioDatagramChannel oioDatagramChannel, ChannelFuture channelFuture) {
        boolean zIsConnected = oioDatagramChannel.isConnected();
        try {
            oioDatagramChannel.socket.disconnect();
            channelFuture.setSuccess();
            if (zIsConnected) {
                Thread thread = oioDatagramChannel.workerThread;
                if (thread != null) {
                    try {
                        thread.setName("Old I/O datagram worker (" + oioDatagramChannel + ')');
                    } catch (SecurityException unused) {
                    }
                }
                Channels.fireChannelDisconnected(oioDatagramChannel);
            }
        } catch (Throwable th) {
            channelFuture.setFailure(th);
            Channels.fireExceptionCaught(oioDatagramChannel, th);
        }
    }

    static void close(OioDatagramChannel oioDatagramChannel, ChannelFuture channelFuture) {
        boolean zIsConnected = oioDatagramChannel.isConnected();
        boolean zIsBound = oioDatagramChannel.isBound();
        try {
            oioDatagramChannel.socket.close();
            if (oioDatagramChannel.setClosed()) {
                channelFuture.setSuccess();
                if (zIsConnected) {
                    Thread threadCurrentThread = Thread.currentThread();
                    Thread thread = oioDatagramChannel.workerThread;
                    if (thread != null && threadCurrentThread != thread) {
                        thread.interrupt();
                    }
                    Channels.fireChannelDisconnected(oioDatagramChannel);
                }
                if (zIsBound) {
                    Channels.fireChannelUnbound(oioDatagramChannel);
                }
                Channels.fireChannelClosed(oioDatagramChannel);
                return;
            }
            channelFuture.setSuccess();
        } catch (Throwable th) {
            channelFuture.setFailure(th);
            Channels.fireExceptionCaught(oioDatagramChannel, th);
        }
    }
}
