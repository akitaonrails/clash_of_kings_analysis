package org.java_websocket;

import com.elex.chatservice.util.LogUtil;
import java.net.InetSocketAddress;
import java.nio.ByteBuffer;
import java.nio.channels.ByteChannel;
import java.nio.channels.SelectionKey;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.Iterator;
import java.util.List;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.LinkedBlockingQueue;
import javax.net.ssl.SSLSession;
import org.java_websocket.drafts.Draft;
import org.java_websocket.drafts.Draft_6455;
import org.java_websocket.enums.CloseHandshakeType;
import org.java_websocket.enums.HandshakeState;
import org.java_websocket.enums.Opcode;
import org.java_websocket.enums.ReadyState;
import org.java_websocket.enums.Role;
import org.java_websocket.exceptions.IncompleteHandshakeException;
import org.java_websocket.exceptions.InvalidDataException;
import org.java_websocket.exceptions.InvalidHandshakeException;
import org.java_websocket.exceptions.LimitExceededException;
import org.java_websocket.exceptions.WebsocketNotConnectedException;
import org.java_websocket.framing.Framedata;
import org.java_websocket.framing.PingFrame;
import org.java_websocket.handshake.ClientHandshake;
import org.java_websocket.handshake.ClientHandshakeBuilder;
import org.java_websocket.handshake.Handshakedata;
import org.java_websocket.handshake.ServerHandshake;
import org.java_websocket.interfaces.ISSLChannel;
import org.java_websocket.protocols.IProtocol;
import org.java_websocket.server.WebSocketServer;
import org.java_websocket.util.Charsetfunctions;

/* JADX INFO: loaded from: classes7.dex */
public class WebSocketImpl implements WebSocket {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    public static final int DEFAULT_PORT = 80;
    public static final int DEFAULT_WSS_PORT = 443;
    private Object attachment;
    private ByteChannel channel;
    private Integer closecode;
    private Boolean closedremotely;
    private String closemessage;
    private Draft draft;
    private boolean flushandclosestate;
    private ClientHandshake handshakerequest;
    public final BlockingQueue<ByteBuffer> inQueue;
    private SelectionKey key;
    private List<Draft> knownDrafts;
    private long lastPong;
    public final BlockingQueue<ByteBuffer> outQueue;
    private volatile ReadyState readyState;
    private String resourceDescriptor;
    private Role role;
    private final Object synchronizeWriteObject;
    private ByteBuffer tmpHandshakeBytes;
    private WebSocketServer.WebSocketWorker workerThread;
    private final WebSocketListener wsl;

    /* JADX WARN: 'this' call moved to the top of the method (can break code semantics) */
    public WebSocketImpl(WebSocketListener webSocketListener, List<Draft> list) {
        this(webSocketListener, (Draft) null);
        this.role = Role.SERVER;
        if (list == null || list.isEmpty()) {
            ArrayList arrayList = new ArrayList();
            this.knownDrafts = arrayList;
            arrayList.add(new Draft_6455());
            return;
        }
        this.knownDrafts = list;
    }

    public WebSocketImpl(WebSocketListener webSocketListener, Draft draft) {
        this.flushandclosestate = false;
        this.readyState = ReadyState.NOT_YET_CONNECTED;
        this.draft = null;
        this.tmpHandshakeBytes = ByteBuffer.allocate(0);
        this.handshakerequest = null;
        this.closemessage = null;
        this.closecode = null;
        this.closedremotely = null;
        this.resourceDescriptor = null;
        this.lastPong = System.nanoTime();
        this.synchronizeWriteObject = new Object();
        if (webSocketListener == null || (draft == null && this.role == Role.SERVER)) {
            throw new IllegalArgumentException("parameters must not be null");
        }
        this.outQueue = new LinkedBlockingQueue();
        this.inQueue = new LinkedBlockingQueue();
        this.wsl = webSocketListener;
        this.role = Role.CLIENT;
        if (draft != null) {
            this.draft = draft.copyInstance();
        }
    }

    public void decode(ByteBuffer byteBuffer) throws Throwable {
        LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "process({}): ({})", Integer.valueOf(byteBuffer.remaining()), byteBuffer.remaining() > 1000 ? "too big to display" : new String(byteBuffer.array(), byteBuffer.position(), byteBuffer.remaining()));
        if (this.readyState != ReadyState.NOT_YET_CONNECTED) {
            if (this.readyState == ReadyState.OPEN) {
                decodeFrames(byteBuffer);
            }
        } else {
            if (!decodeHandshake(byteBuffer) || isClosing() || isClosed()) {
                return;
            }
            if (byteBuffer.hasRemaining()) {
                decodeFrames(byteBuffer);
            } else if (this.tmpHandshakeBytes.hasRemaining()) {
                decodeFrames(this.tmpHandshakeBytes);
            }
        }
    }

    private boolean decodeHandshake(ByteBuffer byteBuffer) {
        ByteBuffer byteBuffer2;
        Handshakedata handshakedataTranslateHandshake;
        if (this.tmpHandshakeBytes.capacity() == 0) {
            byteBuffer2 = byteBuffer;
        } else {
            if (this.tmpHandshakeBytes.remaining() < byteBuffer.remaining()) {
                ByteBuffer byteBufferAllocate = ByteBuffer.allocate(this.tmpHandshakeBytes.capacity() + byteBuffer.remaining());
                this.tmpHandshakeBytes.flip();
                byteBufferAllocate.put(this.tmpHandshakeBytes);
                this.tmpHandshakeBytes = byteBufferAllocate;
            }
            this.tmpHandshakeBytes.put(byteBuffer);
            this.tmpHandshakeBytes.flip();
            byteBuffer2 = this.tmpHandshakeBytes;
        }
        byteBuffer2.mark();
        try {
            try {
            } catch (IncompleteHandshakeException e) {
                if (this.tmpHandshakeBytes.capacity() == 0) {
                    byteBuffer2.reset();
                    int preferredSize = e.getPreferredSize();
                    if (preferredSize == 0) {
                        preferredSize = byteBuffer2.capacity() + 16;
                    }
                    ByteBuffer byteBufferAllocate2 = ByteBuffer.allocate(preferredSize);
                    this.tmpHandshakeBytes = byteBufferAllocate2;
                    byteBufferAllocate2.put(byteBuffer);
                } else {
                    ByteBuffer byteBuffer3 = this.tmpHandshakeBytes;
                    byteBuffer3.position(byteBuffer3.limit());
                    ByteBuffer byteBuffer4 = this.tmpHandshakeBytes;
                    byteBuffer4.limit(byteBuffer4.capacity());
                }
            }
        } catch (InvalidHandshakeException e2) {
            LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "Closing due to invalid handshake", e2);
            close(e2);
        }
        if (this.role != Role.SERVER) {
            if (this.role == Role.CLIENT) {
                this.draft.setParseMode(this.role);
                Handshakedata handshakedataTranslateHandshake2 = this.draft.translateHandshake(byteBuffer2);
                if (!(handshakedataTranslateHandshake2 instanceof ServerHandshake)) {
                    LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "Closing due to protocol error: wrong http function");
                    flushAndClose(1002, "wrong http function", false);
                    return false;
                }
                ServerHandshake serverHandshake = (ServerHandshake) handshakedataTranslateHandshake2;
                if (this.draft.acceptHandshakeAsClient(this.handshakerequest, serverHandshake) == HandshakeState.MATCHED) {
                    try {
                        this.wsl.onWebsocketHandshakeReceivedAsClient(this, this.handshakerequest, serverHandshake);
                        open(serverHandshake);
                        return true;
                    } catch (RuntimeException e3) {
                        LogUtil.printVariables(6, LogUtil.TAG_WS_STATUS, "Closing since client was never connected", e3);
                        this.wsl.onWebsocketError(this, e3);
                        flushAndClose(-1, e3.getMessage(), false);
                        return false;
                    } catch (InvalidDataException e4) {
                        LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "Closing due to invalid data exception. Possible handshake rejection", e4);
                        flushAndClose(e4.getCloseCode(), e4.getMessage(), false);
                        return false;
                    }
                }
                LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "Closing due to protocol error: draft {} refuses handshake", this.draft);
                close(1002, "draft " + this.draft + " refuses handshake");
            }
            return false;
        }
        Draft draft = this.draft;
        if (draft != null) {
            Handshakedata handshakedataTranslateHandshake3 = draft.translateHandshake(byteBuffer2);
            if (!(handshakedataTranslateHandshake3 instanceof ClientHandshake)) {
                LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "Closing due to protocol error: wrong http function");
                flushAndClose(1002, "wrong http function", false);
                return false;
            }
            ClientHandshake clientHandshake = (ClientHandshake) handshakedataTranslateHandshake3;
            if (this.draft.acceptHandshakeAsServer(clientHandshake) == HandshakeState.MATCHED) {
                open(clientHandshake);
                return true;
            }
            LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "Closing due to protocol error: the handshake did finally not match");
            close(1002, "the handshake did finally not match");
            return false;
        }
        Iterator<Draft> it = this.knownDrafts.iterator();
        while (it.hasNext()) {
            Draft draftCopyInstance = it.next().copyInstance();
            try {
                draftCopyInstance.setParseMode(this.role);
                byteBuffer2.reset();
                handshakedataTranslateHandshake = draftCopyInstance.translateHandshake(byteBuffer2);
            } catch (InvalidHandshakeException unused) {
            }
            if (!(handshakedataTranslateHandshake instanceof ClientHandshake)) {
                LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "Closing due to wrong handshake");
                closeConnectionDueToWrongHandshake(new InvalidDataException(1002, "wrong http function"));
                return false;
            }
            ClientHandshake clientHandshake2 = (ClientHandshake) handshakedataTranslateHandshake;
            if (draftCopyInstance.acceptHandshakeAsServer(clientHandshake2) == HandshakeState.MATCHED) {
                this.resourceDescriptor = clientHandshake2.getResourceDescriptor();
                try {
                    write(draftCopyInstance.createHandshake(draftCopyInstance.postProcessHandshakeResponseAsServer(clientHandshake2, this.wsl.onWebsocketHandshakeReceivedAsServer(this, draftCopyInstance, clientHandshake2))));
                    this.draft = draftCopyInstance;
                    open(clientHandshake2);
                    return true;
                } catch (RuntimeException e5) {
                    LogUtil.printVariables(6, LogUtil.TAG_WS_STATUS, "Closing due to internal server error", e5);
                    this.wsl.onWebsocketError(this, e5);
                    closeConnectionDueToInternalServerError(e5);
                    return false;
                } catch (InvalidDataException e6) {
                    LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "Closing due to wrong handshake. Possible handshake rejection", e6);
                    closeConnectionDueToWrongHandshake(e6);
                    return false;
                }
            }
        }
        if (this.draft == null) {
            LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "Closing due to protocol error: no draft matches");
            closeConnectionDueToWrongHandshake(new InvalidDataException(1002, "no draft matches"));
        }
        return false;
    }

    private void decodeFrames(ByteBuffer byteBuffer) throws Throwable {
        try {
            for (Framedata framedata : this.draft.translateFrame(byteBuffer)) {
                LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "matched frame: {}", framedata);
                this.draft.processFrame(this, framedata);
            }
        } catch (LinkageError e) {
            e = e;
            LogUtil.printVariables(6, LogUtil.TAG_WS_STATUS, "Got fatal error during frame processing");
            throw e;
        } catch (ThreadDeath e2) {
            e = e2;
            LogUtil.printVariables(6, LogUtil.TAG_WS_STATUS, "Got fatal error during frame processing");
            throw e;
        } catch (VirtualMachineError e3) {
            e = e3;
            LogUtil.printVariables(6, LogUtil.TAG_WS_STATUS, "Got fatal error during frame processing");
            throw e;
        } catch (Error e4) {
            LogUtil.printVariables(6, LogUtil.TAG_WS_STATUS, "Closing web socket due to an error during frame processing");
            this.wsl.onWebsocketError(this, new Exception(e4));
            close(1011, "Got error " + e4.getClass().getName());
        } catch (LimitExceededException e5) {
            if (e5.getLimit() == Integer.MAX_VALUE) {
                LogUtil.printVariables(6, LogUtil.TAG_WS_STATUS, "Closing due to invalid size of frame", e5);
                this.wsl.onWebsocketError(this, e5);
            }
            close(e5);
        } catch (InvalidDataException e6) {
            LogUtil.printVariables(6, LogUtil.TAG_WS_STATUS, "Closing due to invalid data in frame", e6);
            this.wsl.onWebsocketError(this, e6);
            close(e6);
        }
    }

    private void closeConnectionDueToWrongHandshake(InvalidDataException invalidDataException) {
        write(generateHttpResponseDueToError(404));
        flushAndClose(invalidDataException.getCloseCode(), invalidDataException.getMessage(), false);
    }

    private void closeConnectionDueToInternalServerError(RuntimeException runtimeException) {
        write(generateHttpResponseDueToError(500));
        flushAndClose(-1, runtimeException.getMessage(), false);
    }

    private ByteBuffer generateHttpResponseDueToError(int i) {
        String str;
        if (i == 404) {
            str = "404 WebSocket Upgrade Failure";
        } else {
            str = "500 Internal Server Error";
        }
        return ByteBuffer.wrap(Charsetfunctions.asciiBytes("HTTP/1.1 " + str + "\r\nContent-Type: text/html\r\nServer: TooTallNate Java-WebSocket\r\nContent-Length: " + (str.length() + 48) + "\r\n\r\n<html><head></head><body><h1>" + str + "</h1></body></html>"));
    }

    /* JADX WARN: Removed duplicated region for block: B:23:0x0040 A[Catch: InvalidDataException -> 0x0052, all -> 0x008e, TRY_LEAVE, TryCatch #1 {InvalidDataException -> 0x0052, blocks: (B:17:0x002e, B:21:0x003a, B:23:0x0040, B:20:0x0035), top: B:43:0x002e, outer: #2 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public synchronized void close(int r8, java.lang.String r9, boolean r10) {
        /*
            r7 = this;
            monitor-enter(r7)
            org.java_websocket.enums.ReadyState r0 = r7.readyState     // Catch: java.lang.Throwable -> L8e
            org.java_websocket.enums.ReadyState r1 = org.java_websocket.enums.ReadyState.CLOSING     // Catch: java.lang.Throwable -> L8e
            if (r0 == r1) goto L8c
            org.java_websocket.enums.ReadyState r0 = r7.readyState     // Catch: java.lang.Throwable -> L8e
            org.java_websocket.enums.ReadyState r1 = org.java_websocket.enums.ReadyState.CLOSED     // Catch: java.lang.Throwable -> L8e
            if (r0 == r1) goto L8c
            org.java_websocket.enums.ReadyState r0 = r7.readyState     // Catch: java.lang.Throwable -> L8e
            org.java_websocket.enums.ReadyState r1 = org.java_websocket.enums.ReadyState.OPEN     // Catch: java.lang.Throwable -> L8e
            r2 = 1
            r3 = 0
            if (r0 != r1) goto L70
            r0 = 1006(0x3ee, float:1.41E-42)
            if (r8 != r0) goto L22
            org.java_websocket.enums.ReadyState r10 = org.java_websocket.enums.ReadyState.CLOSING     // Catch: java.lang.Throwable -> L8e
            r7.readyState = r10     // Catch: java.lang.Throwable -> L8e
            r7.flushAndClose(r8, r9, r3)     // Catch: java.lang.Throwable -> L8e
            monitor-exit(r7)
            return
        L22:
            org.java_websocket.drafts.Draft r1 = r7.draft     // Catch: java.lang.Throwable -> L8e
            org.java_websocket.enums.CloseHandshakeType r1 = r1.getCloseHandshakeType()     // Catch: java.lang.Throwable -> L8e
            org.java_websocket.enums.CloseHandshakeType r4 = org.java_websocket.enums.CloseHandshakeType.NONE     // Catch: java.lang.Throwable -> L8e
            if (r1 == r4) goto L6c
            if (r10 != 0) goto L3a
            org.java_websocket.WebSocketListener r1 = r7.wsl     // Catch: java.lang.RuntimeException -> L34 org.java_websocket.exceptions.InvalidDataException -> L52 java.lang.Throwable -> L8e
            r1.onWebsocketCloseInitiated(r7, r8, r9)     // Catch: java.lang.RuntimeException -> L34 org.java_websocket.exceptions.InvalidDataException -> L52 java.lang.Throwable -> L8e
            goto L3a
        L34:
            r1 = move-exception
            org.java_websocket.WebSocketListener r4 = r7.wsl     // Catch: org.java_websocket.exceptions.InvalidDataException -> L52 java.lang.Throwable -> L8e
            r4.onWebsocketError(r7, r1)     // Catch: org.java_websocket.exceptions.InvalidDataException -> L52 java.lang.Throwable -> L8e
        L3a:
            boolean r1 = r7.isOpen()     // Catch: org.java_websocket.exceptions.InvalidDataException -> L52 java.lang.Throwable -> L8e
            if (r1 == 0) goto L6c
            org.java_websocket.framing.CloseFrame r1 = new org.java_websocket.framing.CloseFrame     // Catch: org.java_websocket.exceptions.InvalidDataException -> L52 java.lang.Throwable -> L8e
            r1.<init>()     // Catch: org.java_websocket.exceptions.InvalidDataException -> L52 java.lang.Throwable -> L8e
            r1.setReason(r9)     // Catch: org.java_websocket.exceptions.InvalidDataException -> L52 java.lang.Throwable -> L8e
            r1.setCode(r8)     // Catch: org.java_websocket.exceptions.InvalidDataException -> L52 java.lang.Throwable -> L8e
            r1.isValid()     // Catch: org.java_websocket.exceptions.InvalidDataException -> L52 java.lang.Throwable -> L8e
            r7.sendFrame(r1)     // Catch: org.java_websocket.exceptions.InvalidDataException -> L52 java.lang.Throwable -> L8e
            goto L6c
        L52:
            r1 = move-exception
            java.lang.String r4 = "chatservice.websocket.status"
            r5 = 2
            java.lang.Object[] r5 = new java.lang.Object[r5]     // Catch: java.lang.Throwable -> L8e
            java.lang.String r6 = "generated frame is invalid"
            r5[r3] = r6     // Catch: java.lang.Throwable -> L8e
            r5[r2] = r1     // Catch: java.lang.Throwable -> L8e
            r2 = 6
            com.elex.chatservice.util.LogUtil.printVariables(r2, r4, r5)     // Catch: java.lang.Throwable -> L8e
            org.java_websocket.WebSocketListener r2 = r7.wsl     // Catch: java.lang.Throwable -> L8e
            r2.onWebsocketError(r7, r1)     // Catch: java.lang.Throwable -> L8e
            java.lang.String r1 = "generated frame is invalid"
            r7.flushAndClose(r0, r1, r3)     // Catch: java.lang.Throwable -> L8e
        L6c:
            r7.flushAndClose(r8, r9, r10)     // Catch: java.lang.Throwable -> L8e
            goto L83
        L70:
            r0 = -3
            if (r8 != r0) goto L77
            r7.flushAndClose(r0, r9, r2)     // Catch: java.lang.Throwable -> L8e
            goto L83
        L77:
            r0 = 1002(0x3ea, float:1.404E-42)
            if (r8 != r0) goto L7f
            r7.flushAndClose(r8, r9, r10)     // Catch: java.lang.Throwable -> L8e
            goto L83
        L7f:
            r8 = -1
            r7.flushAndClose(r8, r9, r3)     // Catch: java.lang.Throwable -> L8e
        L83:
            org.java_websocket.enums.ReadyState r8 = org.java_websocket.enums.ReadyState.CLOSING     // Catch: java.lang.Throwable -> L8e
            r7.readyState = r8     // Catch: java.lang.Throwable -> L8e
            r8 = 0
            r7.tmpHandshakeBytes = r8     // Catch: java.lang.Throwable -> L8e
            monitor-exit(r7)
            return
        L8c:
            monitor-exit(r7)
            return
        L8e:
            r8 = move-exception
            monitor-exit(r7)     // Catch: java.lang.Throwable -> L8e
            throw r8
        */
        throw new UnsupportedOperationException("Method not decompiled: org.java_websocket.WebSocketImpl.close(int, java.lang.String, boolean):void");
    }

    @Override // org.java_websocket.WebSocket
    public void close(int i, String str) {
        close(i, str, false);
    }

    /* JADX WARN: Removed duplicated region for block: B:32:0x006e A[Catch: all -> 0x007a, TryCatch #2 {, blocks: (B:3:0x0001, B:7:0x0009, B:11:0x0013, B:12:0x0017, B:14:0x001b, B:15:0x001e, B:17:0x0022, B:26:0x005e, B:30:0x006a, B:32:0x006e, B:33:0x0071, B:29:0x0065, B:20:0x0027, B:22:0x0030, B:24:0x003c, B:25:0x004b), top: B:43:0x0001, inners: #0, #1 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public synchronized void closeConnection(int r7, java.lang.String r8, boolean r9) {
        /*
            r6 = this;
            monitor-enter(r6)
            org.java_websocket.enums.ReadyState r0 = r6.readyState     // Catch: java.lang.Throwable -> L7a
            org.java_websocket.enums.ReadyState r1 = org.java_websocket.enums.ReadyState.CLOSED     // Catch: java.lang.Throwable -> L7a
            if (r0 != r1) goto L9
            monitor-exit(r6)
            return
        L9:
            org.java_websocket.enums.ReadyState r0 = r6.readyState     // Catch: java.lang.Throwable -> L7a
            org.java_websocket.enums.ReadyState r1 = org.java_websocket.enums.ReadyState.OPEN     // Catch: java.lang.Throwable -> L7a
            if (r0 != r1) goto L17
            r0 = 1006(0x3ee, float:1.41E-42)
            if (r7 != r0) goto L17
            org.java_websocket.enums.ReadyState r0 = org.java_websocket.enums.ReadyState.CLOSING     // Catch: java.lang.Throwable -> L7a
            r6.readyState = r0     // Catch: java.lang.Throwable -> L7a
        L17:
            java.nio.channels.SelectionKey r0 = r6.key     // Catch: java.lang.Throwable -> L7a
            if (r0 == 0) goto L1e
            r0.cancel()     // Catch: java.lang.Throwable -> L7a
        L1e:
            java.nio.channels.ByteChannel r0 = r6.channel     // Catch: java.lang.Throwable -> L7a
            if (r0 == 0) goto L5e
            r0.close()     // Catch: java.io.IOException -> L26 java.lang.Throwable -> L7a
            goto L5e
        L26:
            r0 = move-exception
            java.lang.String r1 = r0.getMessage()     // Catch: java.lang.Throwable -> L7a
            r2 = 1
            r3 = 0
            r4 = 2
            if (r1 == 0) goto L4b
            java.lang.String r1 = r0.getMessage()     // Catch: java.lang.Throwable -> L7a
            java.lang.String r5 = "Broken pipe"
            boolean r1 = r1.equals(r5)     // Catch: java.lang.Throwable -> L7a
            if (r1 == 0) goto L4b
            java.lang.String r1 = "chatservice.websocket.status"
            java.lang.Object[] r4 = new java.lang.Object[r4]     // Catch: java.lang.Throwable -> L7a
            java.lang.String r5 = "Caught IOException: Broken pipe during closeConnection()"
            r4[r3] = r5     // Catch: java.lang.Throwable -> L7a
            r4[r2] = r0     // Catch: java.lang.Throwable -> L7a
            r0 = 4
            com.elex.chatservice.util.LogUtil.printVariables(r0, r1, r4)     // Catch: java.lang.Throwable -> L7a
            goto L5e
        L4b:
            java.lang.String r1 = "chatservice.websocket.status"
            java.lang.Object[] r4 = new java.lang.Object[r4]     // Catch: java.lang.Throwable -> L7a
            java.lang.String r5 = "Exception during channel.close()"
            r4[r3] = r5     // Catch: java.lang.Throwable -> L7a
            r4[r2] = r0     // Catch: java.lang.Throwable -> L7a
            r2 = 6
            com.elex.chatservice.util.LogUtil.printVariables(r2, r1, r4)     // Catch: java.lang.Throwable -> L7a
            org.java_websocket.WebSocketListener r1 = r6.wsl     // Catch: java.lang.Throwable -> L7a
            r1.onWebsocketError(r6, r0)     // Catch: java.lang.Throwable -> L7a
        L5e:
            org.java_websocket.WebSocketListener r0 = r6.wsl     // Catch: java.lang.RuntimeException -> L64 java.lang.Throwable -> L7a
            r0.onWebsocketClose(r6, r7, r8, r9)     // Catch: java.lang.RuntimeException -> L64 java.lang.Throwable -> L7a
            goto L6a
        L64:
            r7 = move-exception
            org.java_websocket.WebSocketListener r8 = r6.wsl     // Catch: java.lang.Throwable -> L7a
            r8.onWebsocketError(r6, r7)     // Catch: java.lang.Throwable -> L7a
        L6a:
            org.java_websocket.drafts.Draft r7 = r6.draft     // Catch: java.lang.Throwable -> L7a
            if (r7 == 0) goto L71
            r7.reset()     // Catch: java.lang.Throwable -> L7a
        L71:
            r7 = 0
            r6.handshakerequest = r7     // Catch: java.lang.Throwable -> L7a
            org.java_websocket.enums.ReadyState r7 = org.java_websocket.enums.ReadyState.CLOSED     // Catch: java.lang.Throwable -> L7a
            r6.readyState = r7     // Catch: java.lang.Throwable -> L7a
            monitor-exit(r6)
            return
        L7a:
            r7 = move-exception
            monitor-exit(r6)     // Catch: java.lang.Throwable -> L7a
            throw r7
        */
        throw new UnsupportedOperationException("Method not decompiled: org.java_websocket.WebSocketImpl.closeConnection(int, java.lang.String, boolean):void");
    }

    protected void closeConnection(int i, boolean z) {
        closeConnection(i, "", z);
    }

    public void closeConnection() {
        if (this.closedremotely == null) {
            throw new IllegalStateException("this method must be used in conjunction with flushAndClose");
        }
        closeConnection(this.closecode.intValue(), this.closemessage, this.closedremotely.booleanValue());
    }

    @Override // org.java_websocket.WebSocket
    public void closeConnection(int i, String str) {
        closeConnection(i, str, false);
    }

    public synchronized void flushAndClose(int i, String str, boolean z) {
        if (this.flushandclosestate) {
            return;
        }
        this.closecode = Integer.valueOf(i);
        this.closemessage = str;
        this.closedremotely = Boolean.valueOf(z);
        this.flushandclosestate = true;
        this.wsl.onWriteDemand(this);
        try {
            this.wsl.onWebsocketClosing(this, i, str, z);
        } catch (RuntimeException e) {
            LogUtil.printVariables(6, LogUtil.TAG_WS_STATUS, "Exception in onWebsocketClosing", e);
            this.wsl.onWebsocketError(this, e);
        }
        Draft draft = this.draft;
        if (draft != null) {
            draft.reset();
        }
        this.handshakerequest = null;
    }

    public void eot() {
        if (this.readyState == ReadyState.NOT_YET_CONNECTED) {
            closeConnection(-1, true);
            return;
        }
        if (this.flushandclosestate) {
            closeConnection(this.closecode.intValue(), this.closemessage, this.closedremotely.booleanValue());
            return;
        }
        if (this.draft.getCloseHandshakeType() == CloseHandshakeType.NONE) {
            closeConnection(1000, true);
            return;
        }
        if (this.draft.getCloseHandshakeType() == CloseHandshakeType.ONEWAY) {
            if (this.role == Role.SERVER) {
                closeConnection(1006, true);
                return;
            } else {
                closeConnection(1000, true);
                return;
            }
        }
        closeConnection(1006, true);
    }

    @Override // org.java_websocket.WebSocket
    public void close(int i) {
        close(i, "", false);
    }

    public void close(InvalidDataException invalidDataException) {
        close(invalidDataException.getCloseCode(), invalidDataException.getMessage(), false);
    }

    @Override // org.java_websocket.WebSocket
    public void send(String str) {
        if (str == null) {
            throw new IllegalArgumentException("Cannot send 'null' data to a WebSocketImpl.");
        }
        send(this.draft.createFrames(str, this.role == Role.CLIENT));
    }

    @Override // org.java_websocket.WebSocket
    public void send(ByteBuffer byteBuffer) {
        if (byteBuffer == null) {
            throw new IllegalArgumentException("Cannot send 'null' data to a WebSocketImpl.");
        }
        send(this.draft.createFrames(byteBuffer, this.role == Role.CLIENT));
    }

    @Override // org.java_websocket.WebSocket
    public void send(byte[] bArr) {
        send(ByteBuffer.wrap(bArr));
    }

    private void send(Collection<Framedata> collection) {
        if (!isOpen()) {
            throw new WebsocketNotConnectedException();
        }
        if (collection == null) {
            throw new IllegalArgumentException();
        }
        ArrayList arrayList = new ArrayList();
        for (Framedata framedata : collection) {
            LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "send frame: {}", framedata);
            arrayList.add(this.draft.createBinaryFrame(framedata));
        }
        write(arrayList);
    }

    @Override // org.java_websocket.WebSocket
    public void sendFragmentedFrame(Opcode opcode, ByteBuffer byteBuffer, boolean z) {
        send(this.draft.continuousFrame(opcode, byteBuffer, z));
    }

    @Override // org.java_websocket.WebSocket
    public void sendFrame(Collection<Framedata> collection) {
        send(collection);
    }

    @Override // org.java_websocket.WebSocket
    public void sendFrame(Framedata framedata) {
        send(Collections.singletonList(framedata));
    }

    @Override // org.java_websocket.WebSocket
    public void sendPing() throws NullPointerException {
        PingFrame pingFrameOnPreparePing = this.wsl.onPreparePing(this);
        if (pingFrameOnPreparePing == null) {
            throw new NullPointerException("onPreparePing(WebSocket) returned null. PingFrame to sent can't be null.");
        }
        sendFrame(pingFrameOnPreparePing);
    }

    @Override // org.java_websocket.WebSocket
    public boolean hasBufferedData() {
        return !this.outQueue.isEmpty();
    }

    public void startHandshake(ClientHandshakeBuilder clientHandshakeBuilder) throws InvalidHandshakeException {
        this.handshakerequest = this.draft.postProcessHandshakeRequestAsClient(clientHandshakeBuilder);
        this.resourceDescriptor = clientHandshakeBuilder.getResourceDescriptor();
        try {
            this.wsl.onWebsocketHandshakeSentAsClient(this, this.handshakerequest);
            write(this.draft.createHandshake(this.handshakerequest));
        } catch (RuntimeException e) {
            LogUtil.printVariables(6, LogUtil.TAG_WS_STATUS, "Exception in startHandshake", e);
            this.wsl.onWebsocketError(this, e);
            throw new InvalidHandshakeException("rejected because of " + e);
        } catch (InvalidDataException unused) {
            throw new InvalidHandshakeException("Handshake data rejected by client.");
        }
    }

    private void write(ByteBuffer byteBuffer) {
        LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "write({}): {}", Integer.valueOf(byteBuffer.remaining()), byteBuffer.remaining() > 1000 ? "too big to display" : new String(byteBuffer.array()));
        this.outQueue.add(byteBuffer);
        this.wsl.onWriteDemand(this);
    }

    private void write(List<ByteBuffer> list) {
        synchronized (this.synchronizeWriteObject) {
            Iterator<ByteBuffer> it = list.iterator();
            while (it.hasNext()) {
                write(it.next());
            }
        }
    }

    private void open(Handshakedata handshakedata) {
        LogUtil.printVariables(4, LogUtil.TAG_WS_STATUS, "open using draft: {}", this.draft);
        this.readyState = ReadyState.OPEN;
        updateLastPong();
        try {
            this.wsl.onWebsocketOpen(this, handshakedata);
        } catch (RuntimeException e) {
            this.wsl.onWebsocketError(this, e);
        }
    }

    @Override // org.java_websocket.WebSocket
    public boolean isOpen() {
        return this.readyState == ReadyState.OPEN;
    }

    @Override // org.java_websocket.WebSocket
    public boolean isClosing() {
        return this.readyState == ReadyState.CLOSING;
    }

    @Override // org.java_websocket.WebSocket
    public boolean isFlushAndClose() {
        return this.flushandclosestate;
    }

    @Override // org.java_websocket.WebSocket
    public boolean isClosed() {
        return this.readyState == ReadyState.CLOSED;
    }

    @Override // org.java_websocket.WebSocket
    public ReadyState getReadyState() {
        return this.readyState;
    }

    public void setSelectionKey(SelectionKey selectionKey) {
        this.key = selectionKey;
    }

    public SelectionKey getSelectionKey() {
        return this.key;
    }

    public String toString() {
        return super.toString();
    }

    @Override // org.java_websocket.WebSocket
    public InetSocketAddress getRemoteSocketAddress() {
        return this.wsl.getRemoteSocketAddress(this);
    }

    @Override // org.java_websocket.WebSocket
    public InetSocketAddress getLocalSocketAddress() {
        return this.wsl.getLocalSocketAddress(this);
    }

    @Override // org.java_websocket.WebSocket
    public Draft getDraft() {
        return this.draft;
    }

    @Override // org.java_websocket.WebSocket
    public void close() {
        close(1000);
    }

    @Override // org.java_websocket.WebSocket
    public String getResourceDescriptor() {
        return this.resourceDescriptor;
    }

    long getLastPong() {
        return this.lastPong;
    }

    public void updateLastPong() {
        this.lastPong = System.nanoTime();
    }

    public WebSocketListener getWebSocketListener() {
        return this.wsl;
    }

    @Override // org.java_websocket.WebSocket
    public <T> T getAttachment() {
        return (T) this.attachment;
    }

    @Override // org.java_websocket.WebSocket
    public boolean hasSSLSupport() {
        return this.channel instanceof ISSLChannel;
    }

    @Override // org.java_websocket.WebSocket
    public SSLSession getSSLSession() {
        if (!hasSSLSupport()) {
            throw new IllegalArgumentException("This websocket uses ws instead of wss. No SSLSession available.");
        }
        return ((ISSLChannel) this.channel).getSSLEngine().getSession();
    }

    @Override // org.java_websocket.WebSocket
    public IProtocol getProtocol() {
        Draft draft = this.draft;
        if (draft == null) {
            return null;
        }
        if (!(draft instanceof Draft_6455)) {
            throw new IllegalArgumentException("This draft does not support Sec-WebSocket-Protocol");
        }
        return ((Draft_6455) draft).getProtocol();
    }

    @Override // org.java_websocket.WebSocket
    public <T> void setAttachment(T t) {
        this.attachment = t;
    }

    public ByteChannel getChannel() {
        return this.channel;
    }

    public void setChannel(ByteChannel byteChannel) {
        this.channel = byteChannel;
    }

    public WebSocketServer.WebSocketWorker getWorkerThread() {
        return this.workerThread;
    }

    public void setWorkerThread(WebSocketServer.WebSocketWorker webSocketWorker) {
        this.workerThread = webSocketWorker;
    }
}
