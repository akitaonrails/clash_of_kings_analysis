package net.aihelp.core.net.mqtt.tansport;

import java.io.EOFException;
import java.io.IOException;
import java.net.SocketAddress;
import java.nio.channels.ReadableByteChannel;
import java.nio.channels.WritableByteChannel;
import java.util.LinkedList;
import java.util.concurrent.Executor;
import java.util.concurrent.atomic.AtomicBoolean;
import net.aihelp.core.net.mqtt.hawtdispatch.CustomDispatchSource;
import net.aihelp.core.net.mqtt.hawtdispatch.Dispatch;
import net.aihelp.core.net.mqtt.hawtdispatch.DispatchQueue;
import net.aihelp.core.net.mqtt.hawtdispatch.EventAggregators;
import net.aihelp.core.net.mqtt.hawtdispatch.Retained;
import net.aihelp.core.net.mqtt.hawtdispatch.Task;
import net.aihelp.core.net.mqtt.hawtdispatch.TaskWrapper;

/* JADX INFO: loaded from: classes6.dex */
public class PipeTransport implements Transport {
    private static final Object EOF_TOKEN = new Object();
    private boolean connected;
    private DispatchQueue dispatchQueue;
    private CustomDispatchSource<Object, LinkedList<Object>> dispatchSource;
    private TransportListener listener;
    private boolean marshal;
    private String name;
    PipeTransport peer;
    private ProtocolCodec protocolCodec;
    private SocketAddress remoteAddress;
    private final PipeTransportServer server;
    private boolean trace;
    private AtomicBoolean stopping = new AtomicBoolean();
    private long writeCounter = 0;
    private long readCounter = 0;
    int outbound = 0;
    int maxOutbound = 100;

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public Executor getBlockingExecutor() {
        return null;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public ReadableByteChannel getReadChannel() {
        return null;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public WritableByteChannel getWriteChannel() {
        return null;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public boolean isClosed() {
        return false;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public void setBlockingExecutor(Executor executor) {
    }

    static /* synthetic */ long access$308(PipeTransport pipeTransport) {
        long j = pipeTransport.readCounter;
        pipeTransport.readCounter = 1 + j;
        return j;
    }

    public PipeTransport(PipeTransportServer pipeTransportServer) {
        this.server = pipeTransportServer;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public DispatchQueue getDispatchQueue() {
        return this.dispatchQueue;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public void setDispatchQueue(DispatchQueue dispatchQueue) {
        this.dispatchQueue = dispatchQueue;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    @Deprecated
    public void start(Runnable runnable) {
        start((Task) new TaskWrapper(runnable));
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public void start(Task task) {
        if (this.dispatchQueue == null) {
            throw new IllegalArgumentException("dispatchQueue is not set");
        }
        this.server.dispatchQueue.execute((Task) new AnonymousClass1(task));
    }

    /* JADX INFO: renamed from: net.aihelp.core.net.mqtt.tansport.PipeTransport$1, reason: invalid class name */
    class AnonymousClass1 extends Task {
        final /* synthetic */ Task val$onCompleted;

        AnonymousClass1(Task task) {
            this.val$onCompleted = task;
        }

        @Override // net.aihelp.core.net.mqtt.hawtdispatch.Task, java.lang.Runnable
        public void run() {
            PipeTransport.this.dispatchSource = Dispatch.createSource(EventAggregators.linkedList(), PipeTransport.this.dispatchQueue);
            PipeTransport.this.dispatchSource.setEventHandler(new Task() { // from class: net.aihelp.core.net.mqtt.tansport.PipeTransport.1.1
                @Override // net.aihelp.core.net.mqtt.hawtdispatch.Task, java.lang.Runnable
                public void run() {
                    try {
                        final LinkedList linkedList = (LinkedList) PipeTransport.this.dispatchSource.getData();
                        for (Object obj : linkedList) {
                            if (obj == PipeTransport.EOF_TOKEN) {
                                throw new EOFException();
                            }
                            PipeTransport.access$308(PipeTransport.this);
                            PipeTransport.this.listener.onTransportCommand(obj);
                        }
                        PipeTransport.this.peer.dispatchQueue.execute(new Task() { // from class: net.aihelp.core.net.mqtt.tansport.PipeTransport.1.1.1
                            @Override // net.aihelp.core.net.mqtt.hawtdispatch.Task, java.lang.Runnable
                            public void run() {
                                PipeTransport.this.outbound -= linkedList.size();
                                PipeTransport.this.drainInbound();
                            }
                        });
                    } catch (IOException e) {
                        PipeTransport.this.listener.onTransportFailure(e);
                    }
                }
            });
            if (PipeTransport.this.peer.dispatchSource != null) {
                PipeTransport.this.fireConnected();
                PipeTransport.this.peer.fireConnected();
            }
            Task task = this.val$onCompleted;
            if (task != null) {
                task.run();
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void fireConnected() {
        this.dispatchQueue.execute(new Task() { // from class: net.aihelp.core.net.mqtt.tansport.PipeTransport.2
            @Override // net.aihelp.core.net.mqtt.hawtdispatch.Task, java.lang.Runnable
            public void run() {
                PipeTransport.this.connected = true;
                PipeTransport.this.dispatchSource.resume();
                PipeTransport.this.listener.onTransportConnected();
                PipeTransport.this.drainInbound();
            }
        });
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public void flush() {
        this.listener.onRefill();
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    @Deprecated
    public void stop(Runnable runnable) {
        stop((Task) new TaskWrapper(runnable));
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public void stop(Task task) {
        if (this.connected) {
            this.peer.dispatchSource.merge(EOF_TOKEN);
        }
        CustomDispatchSource<Object, LinkedList<Object>> customDispatchSource = this.dispatchSource;
        if (customDispatchSource != null) {
            customDispatchSource.setCancelHandler(task);
            this.dispatchSource.cancel();
        }
        setDispatchQueue(null);
    }

    static final class OneWay {
        final Object command;
        final Retained retained;

        public OneWay(Object obj, Retained retained) {
            this.command = obj;
            this.retained = retained;
        }
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public boolean full() {
        return this.outbound >= this.maxOutbound;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public boolean offer(Object obj) {
        if (!this.connected || full()) {
            return false;
        }
        transmit(obj);
        return true;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public void drainInbound() {
        if (full()) {
            return;
        }
        this.listener.onRefill();
    }

    private void transmit(Object obj) {
        this.writeCounter++;
        this.outbound++;
        this.peer.dispatchSource.merge(obj);
    }

    public long getWriteCounter() {
        return this.writeCounter;
    }

    public long getReadCounter() {
        return this.readCounter;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public SocketAddress getLocalAddress() {
        return this.remoteAddress;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public SocketAddress getRemoteAddress() {
        return this.remoteAddress;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public void suspendRead() {
        this.dispatchSource.suspend();
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public void resumeRead() {
        this.dispatchSource.resume();
    }

    public void setRemoteAddress(final String str) {
        this.remoteAddress = new SocketAddress() { // from class: net.aihelp.core.net.mqtt.tansport.PipeTransport.3
            public String toString() {
                return str;
            }
        };
        if (this.name == null) {
            this.name = str;
        }
    }

    public void setName(String str) {
        this.name = str;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public TransportListener getTransportListener() {
        return this.listener;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public void setTransportListener(TransportListener transportListener) {
        this.listener = transportListener;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public ProtocolCodec getProtocolCodec() {
        return this.protocolCodec;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public void setProtocolCodec(ProtocolCodec protocolCodec) {
        this.protocolCodec = protocolCodec;
    }

    public boolean isTrace() {
        return this.trace;
    }

    public void setTrace(boolean z) {
        this.trace = z;
    }

    public boolean isMarshal() {
        return this.marshal;
    }

    public void setMarshal(boolean z) {
        this.marshal = z;
    }

    @Override // net.aihelp.core.net.mqtt.tansport.Transport
    public boolean isConnected() {
        return !this.stopping.get();
    }
}
