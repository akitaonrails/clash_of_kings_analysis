package sfs2x.client.bitswarm;

import com.smartfoxserver.v2.exceptions.SFSException;
import java.util.HashMap;
import java.util.Map;
import java.util.Timer;
import java.util.TimerTask;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import sfs2x.client.SmartFox;
import sfs2x.client.bitswarm.bbox.BBClient;
import sfs2x.client.bitswarm.bbox.BBEvent;
import sfs2x.client.controllers.ExtensionController;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.BaseEvent;
import sfs2x.client.core.EventDispatcher;
import sfs2x.client.core.IDispatchable;
import sfs2x.client.core.IEventListener;
import sfs2x.client.core.sockets.ISocketLayer;
import sfs2x.client.core.sockets.SocketEvent;
import sfs2x.client.core.sockets.TCPSocketLayer;
import sfs2x.client.util.ByteArray;
import sfs2x.client.util.CryptoKey;

/* JADX INFO: loaded from: classes7.dex */
public class BitSwarmClient implements IDispatchable {
    private boolean attemptingReconnection;
    private BBClient bbClient;
    private boolean bbConnected;
    private int compressionThreshold;
    private ConnectionMode connectionMode;
    private Map<Integer, IController> controllers;
    private boolean controllersInited;
    private CryptoKey cryptoKey;
    private String disconnectionReason;
    private EventDispatcher dispatcher;
    private ExtensionController extController;
    private long firstReconnAttempt;
    private IOHandler ioHandler;
    private String lastIpAddress;
    private int lastTcpPort;
    private Logger log;
    private int maxMessageSize;
    private int reconnCounter;
    private int reconnectionDelayMillis;
    private int reconnectionSeconds;
    private SmartFox sfs;
    private ISocketLayer socket;
    private SystemController sysController;
    private IUDPManager udpManager;
    private boolean useBlueBox;

    public BitSwarmClient() {
        this(null);
    }

    public BitSwarmClient(SmartFox smartFox) {
        this.socket = null;
        this.controllers = new HashMap();
        this.compressionThreshold = 2000000;
        this.maxMessageSize = 10000;
        this.reconnectionDelayMillis = 1000;
        this.reconnectionSeconds = 0;
        this.controllersInited = false;
        this.useBlueBox = false;
        this.firstReconnAttempt = -1L;
        this.reconnCounter = 1;
        this.sfs = smartFox;
        this.log = LoggerFactory.getLogger(getClass());
        this.dispatcher = new EventDispatcher(this);
    }

    public void forceBlueBox(boolean z) throws SFSException {
        if (!this.bbConnected) {
            this.useBlueBox = z;
            return;
        }
        throw new SFSException("You can't change the BlueBox mode while the connection is running");
    }

    public void enableBlueBoxDebug(boolean z) {
        this.bbClient.setDebug(z);
    }

    public void init() {
        if (!this.controllersInited) {
            initControllers();
            this.controllersInited = true;
        }
        if (this.socket != null) {
            return;
        }
        TCPSocketLayer tCPSocketLayer = new TCPSocketLayer();
        this.socket = tCPSocketLayer;
        tCPSocketLayer.addEventListener(SocketEvent.OnConnect, new IEventListener() { // from class: sfs2x.client.bitswarm.BitSwarmClient.1
            @Override // sfs2x.client.core.IEventListener
            public void dispatch(BaseEvent baseEvent) {
                BitSwarmClient.this.onSocketConnect();
            }
        });
        this.socket.addEventListener(SocketEvent.OnDisconnect, new IEventListener() { // from class: sfs2x.client.bitswarm.BitSwarmClient.2
            @Override // sfs2x.client.core.IEventListener
            public void dispatch(BaseEvent baseEvent) {
                BitSwarmClient.this.onSocketClose();
            }
        });
        this.socket.addEventListener(SocketEvent.OnData, new IEventListener() { // from class: sfs2x.client.bitswarm.BitSwarmClient.3
            @Override // sfs2x.client.core.IEventListener
            public void dispatch(BaseEvent baseEvent) throws SFSException {
                BitSwarmClient.this.onSocketData(new ByteArray((byte[]) baseEvent.getArguments().get("data")));
            }
        });
        this.socket.addEventListener(SocketEvent.OnError, new IEventListener() { // from class: sfs2x.client.bitswarm.BitSwarmClient.4
            @Override // sfs2x.client.core.IEventListener
            public void dispatch(BaseEvent baseEvent) {
                BitSwarmClient.this.onSocketError((String) baseEvent.getArguments().get("message"));
            }
        });
        BBClient bBClient = new BBClient(this);
        this.bbClient = bBClient;
        bBClient.addEventListener(BBEvent.CONNECT, new IEventListener() { // from class: sfs2x.client.bitswarm.BitSwarmClient.5
            @Override // sfs2x.client.core.IEventListener
            public void dispatch(BaseEvent baseEvent) throws SFSException {
                BitSwarmClient.this.onBBConnect(baseEvent);
            }
        });
        this.bbClient.addEventListener(BBEvent.DATA, new IEventListener() { // from class: sfs2x.client.bitswarm.BitSwarmClient.6
            @Override // sfs2x.client.core.IEventListener
            public void dispatch(BaseEvent baseEvent) throws SFSException {
                BitSwarmClient.this.onBBData(baseEvent);
            }
        });
        this.bbClient.addEventListener(BBEvent.DISCONNECT, new IEventListener() { // from class: sfs2x.client.bitswarm.BitSwarmClient.7
            @Override // sfs2x.client.core.IEventListener
            public void dispatch(BaseEvent baseEvent) throws SFSException {
                BitSwarmClient.this.onBBDisconnect(baseEvent);
            }
        });
        this.bbClient.addEventListener(BBEvent.IO_ERROR, new IEventListener() { // from class: sfs2x.client.bitswarm.BitSwarmClient.8
            @Override // sfs2x.client.core.IEventListener
            public void dispatch(BaseEvent baseEvent) throws SFSException {
                BitSwarmClient.this.onBBError(baseEvent);
            }
        });
        this.bbClient.addEventListener(BBEvent.SECURITY_ERROR, new IEventListener() { // from class: sfs2x.client.bitswarm.BitSwarmClient.9
            @Override // sfs2x.client.core.IEventListener
            public void dispatch(BaseEvent baseEvent) throws SFSException {
                BitSwarmClient.this.onBBError(baseEvent);
            }
        });
    }

    public void destroy() {
        this.socket.getDispatcher().removeAll();
        if (this.socket.isConnected()) {
            this.socket.disconnect();
        }
        this.socket = null;
    }

    public IController getController(int i) {
        return this.controllers.get(Integer.valueOf(i));
    }

    public String getConnectionIp() {
        if (!isConnected()) {
            return "Not Connected";
        }
        return this.lastIpAddress;
    }

    public int getConnectionPort() {
        if (isConnected()) {
            return this.lastTcpPort;
        }
        return -1;
    }

    private void addController(int i, IController iController) {
        if (iController == null) {
            throw new IllegalArgumentException("Controller is null, it can't be added.");
        }
        if (this.controllers.containsKey(Integer.valueOf(i))) {
            throw new IllegalArgumentException("A controller with id: " + i + " already exists! Controller can't be added: " + iController);
        }
        this.controllers.put(Integer.valueOf(i), iController);
    }

    public void connect() {
        connect("127.0.0.1", 9339);
    }

    public void connect(String str, int i) {
        this.lastIpAddress = str;
        this.lastTcpPort = i;
        if (this.useBlueBox) {
            this.bbClient.setPollSpeed(this.sfs.getConfig() != null ? this.sfs.getConfig().getBboxPollingRate() : 750);
            BBClient bBClient = this.bbClient;
            if (this.sfs.getConfig() != null) {
                i = this.sfs.getConfig().getHttpPort();
            }
            bBClient.connect(str, i);
            this.connectionMode = ConnectionMode.HTTP;
            return;
        }
        this.socket.connect(str, i);
        this.connectionMode = ConnectionMode.SOCKET;
    }

    public void send(IMessage iMessage) throws SFSException {
        this.ioHandler.getCodec().onPacketWrite(iMessage);
    }

    public void disconnect() {
        disconnect(null);
    }

    public void disconnect(String str) {
        this.disconnectionReason = str;
        if (this.useBlueBox) {
            this.bbClient.close(str);
            return;
        }
        this.socket.disconnect(str);
        IUDPManager iUDPManager = this.udpManager;
        if (iUDPManager != null) {
            iUDPManager.disconnect();
        }
    }

    public void stopReconnection() {
        this.attemptingReconnection = false;
        this.firstReconnAttempt = -1L;
        if (this.socket.isConnected()) {
            this.socket.disconnect();
        }
    }

    private void executeDisconnection() {
        BitSwarmEvent bitSwarmEvent = new BitSwarmEvent(BitSwarmEvent.DISCONNECT);
        HashMap map = new HashMap();
        String str = this.disconnectionReason;
        if (str == null) {
            str = "unknown";
        }
        map.put("reason", str);
        bitSwarmEvent.setArguments(map);
        dispatchEvent(bitSwarmEvent);
        this.disconnectionReason = null;
    }

    private void initControllers() {
        this.sysController = new SystemController(this);
        this.extController = new ExtensionController(this);
        addController(0, this.sysController);
        addController(1, this.extController);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onSocketConnect() {
        BitSwarmEvent bitSwarmEvent = new BitSwarmEvent("connect");
        HashMap map = new HashMap();
        map.put("success", true);
        map.put("isReconnection", Boolean.valueOf(this.attemptingReconnection));
        bitSwarmEvent.setArguments(map);
        dispatchEvent(bitSwarmEvent);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public synchronized void onSocketClose() {
        boolean z = this.sfs.getReconnectionSeconds() == 0;
        if (this.disconnectionReason != null || z) {
            this.firstReconnAttempt = -1L;
            executeDisconnection();
        } else if (this.attemptingReconnection) {
            reconnect();
        } else {
            this.attemptingReconnection = true;
            this.firstReconnAttempt = System.currentTimeMillis();
            this.reconnCounter = 1;
            dispatchEvent(new BitSwarmEvent(BitSwarmEvent.RECONNECTION_TRY));
            reconnect();
        }
    }

    private void reconnect() {
        if (this.attemptingReconnection) {
            long reconnectionSeconds = (this.firstReconnAttempt + (this.sfs.getReconnectionSeconds() * 1000)) - System.currentTimeMillis();
            if (reconnectionSeconds > 0) {
                this.log.info("Reconnection attempt:" + this.reconnCounter + " - time left:" + (reconnectionSeconds / 1000), " sec.");
                try {
                    Thread.sleep(this.reconnectionDelayMillis);
                } catch (InterruptedException unused) {
                }
                connect(this.lastIpAddress, this.lastTcpPort);
                this.reconnCounter++;
                return;
            }
            BitSwarmEvent bitSwarmEvent = new BitSwarmEvent(BitSwarmEvent.DISCONNECT);
            HashMap map = new HashMap();
            map.put("reason", "unknown");
            bitSwarmEvent.setArguments(map);
            dispatchEvent(bitSwarmEvent);
        }
    }

    void retryConnection(int i) {
        final Timer timer = new Timer();
        timer.schedule(new TimerTask() { // from class: sfs2x.client.bitswarm.BitSwarmClient.10
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                BitSwarmClient.this.socket.connect(BitSwarmClient.this.lastIpAddress, BitSwarmClient.this.lastTcpPort);
                timer.cancel();
            }
        }, 100L);
    }

    void dispatchEvent(BitSwarmEvent bitSwarmEvent) {
        this.dispatcher.dispatchEvent(bitSwarmEvent);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onSocketData(ByteArray byteArray) throws SFSException {
        try {
            this.ioHandler.onDataRead(byteArray);
        } catch (Exception e) {
            this.log.error("## SocketDataError: " + e.getMessage());
            BitSwarmEvent bitSwarmEvent = new BitSwarmEvent(BitSwarmEvent.DATA_ERROR);
            HashMap map = new HashMap();
            map.put("message", e.toString());
            bitSwarmEvent.setArguments(map);
            dispatchEvent(bitSwarmEvent);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onSocketError(String str) {
        if (this.attemptingReconnection) {
            reconnect();
            return;
        }
        HashMap map = new HashMap();
        map.put("message", str);
        BitSwarmEvent bitSwarmEvent = new BitSwarmEvent(BitSwarmEvent.IO_ERROR);
        bitSwarmEvent.setArguments(map);
        this.disconnectionReason = null;
        dispatchEvent(bitSwarmEvent);
    }

    public void killConnection() {
        if (this.useBlueBox) {
            return;
        }
        this.socket.kill();
    }

    public long getNextUdpPacketId() {
        return this.udpManager.getNextUdpPacketId();
    }

    public IUDPManager getUdpManager() {
        return this.udpManager;
    }

    public void setUdpManager(IUDPManager iUDPManager) {
        this.udpManager = iUDPManager;
    }

    public CryptoKey getCryptoKey() {
        return this.cryptoKey;
    }

    public void setCryptoKey(CryptoKey cryptoKey) {
        this.cryptoKey = cryptoKey;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onBBConnect(BaseEvent baseEvent) {
        this.bbConnected = true;
        HashMap map = new HashMap();
        map.put("success", true);
        map.put("isReconnection", false);
        BitSwarmEvent bitSwarmEvent = new BitSwarmEvent("connect");
        bitSwarmEvent.setArguments(map);
        dispatchEvent(bitSwarmEvent);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onBBData(BaseEvent baseEvent) throws SFSException {
        this.ioHandler.onDataRead((ByteArray) ((BBEvent) baseEvent).getArguments().get("data"));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onBBDisconnect(BaseEvent baseEvent) {
        this.bbConnected = false;
        this.useBlueBox = false;
        if (this.disconnectionReason != null) {
            this.disconnectionReason = null;
        }
        dispatchEvent(new BitSwarmEvent(BitSwarmEvent.DISCONNECT, baseEvent.getArguments()));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onBBError(BaseEvent baseEvent) {
        BBEvent bBEvent = (BBEvent) baseEvent;
        this.log.error("## BlueBox Error: " + ((String) bBEvent.getArguments().get("message")));
        BitSwarmEvent bitSwarmEvent = new BitSwarmEvent(BitSwarmEvent.IO_ERROR);
        HashMap map = new HashMap();
        map.put("message", bBEvent.getArguments().get("message"));
        bitSwarmEvent.setArguments(map);
        dispatchEvent(bitSwarmEvent);
    }

    public ConnectionMode getConnectionMode() {
        return this.connectionMode;
    }

    public boolean getUseBlueBox() {
        return this.useBlueBox;
    }

    public boolean isDebug() {
        SmartFox smartFox = this.sfs;
        return smartFox == null || smartFox.isDebug();
    }

    public SmartFox getSfs() {
        return this.sfs;
    }

    public boolean isConnected() {
        if (this.useBlueBox) {
            return this.bbConnected;
        }
        ISocketLayer iSocketLayer = this.socket;
        if (iSocketLayer == null) {
            return false;
        }
        return iSocketLayer.isConnected();
    }

    public IOHandler getIoHandler() {
        return this.ioHandler;
    }

    public void setIoHandler(IOHandler iOHandler) {
        if (this.ioHandler != null) {
            throw new IllegalStateException("IOHandler is already set!");
        }
        this.ioHandler = iOHandler;
    }

    public int getCompressionThreshold() {
        return this.compressionThreshold;
    }

    public void setCompressionThreshold(int i) {
        if (i > 100) {
            this.compressionThreshold = i;
            return;
        }
        throw new IllegalArgumentException("Compression threshold cannot be < 100 bytes.");
    }

    public int getMaxMessageSize() {
        return this.maxMessageSize;
    }

    public void setMaxMessageSize(int i) {
        this.maxMessageSize = i;
    }

    public int getReconnectionDelayMillis() {
        return this.reconnectionDelayMillis;
    }

    public void setReconnectionDelayMillis(int i) {
        this.reconnectionDelayMillis = i;
    }

    public SystemController getSysController() {
        return this.sysController;
    }

    public ExtensionController getExtController() {
        return this.extController;
    }

    public ISocketLayer getSocket() {
        return this.socket;
    }

    public BBClient getHttpClient() {
        return this.bbClient;
    }

    public boolean isReconnecting() {
        return this.attemptingReconnection;
    }

    public void setReconnecting(boolean z) {
        this.attemptingReconnection = z;
    }

    public int getReconnectionSeconds() {
        int i = this.reconnectionSeconds;
        if (i < 0) {
            return 0;
        }
        return i;
    }

    public void setReconnectionSeconds(int i) {
        this.reconnectionSeconds = i;
    }

    public void setAttemptingReconnection(boolean z) {
        this.attemptingReconnection = z;
    }

    @Override // sfs2x.client.core.IDispatchable, sfs2x.client.ISmartFox
    public EventDispatcher getDispatcher() {
        return this.dispatcher;
    }

    @Override // sfs2x.client.core.IDispatchable
    public void addEventListener(String str, IEventListener iEventListener) {
        this.dispatcher.addEventListener(str, iEventListener);
    }
}
