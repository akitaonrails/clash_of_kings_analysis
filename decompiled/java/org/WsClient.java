package org;

import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.elex.chatservice.controller.ChatDot;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.LogController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.ndk.ECGNativeJniWrapper;
import com.elex.chatservice.net.IWebSocketStatusListener;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.LogUtil;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.net.URI;
import java.net.URISyntaxException;
import java.nio.ByteBuffer;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.TimerTask;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import java.util.zip.GZIPInputStream;
import org.apache.commons.lang3.StringUtils;
import org.java_websocket.WebSocket;
import org.java_websocket.client.WebSocketClient;
import org.java_websocket.drafts.Draft;
import org.java_websocket.drafts.Draft_6455;
import org.java_websocket.framing.Framedata;
import org.java_websocket.framing.PingFrame;
import org.java_websocket.handshake.ServerHandshake;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public class WsClient extends WebSocketClient {
    private static final String TAG = "WsClient";
    private static long connectStartTime = -1;
    private static volatile boolean dot = false;
    private String clientID;
    private ScheduledExecutorService heartbeatService;
    public boolean isClose;
    public boolean isOpen;
    private int pingCnt;
    private int pongCnt;
    private IWebSocketStatusListener statusListener;
    private WebSocketManager webSocketManager;

    public void destroy() {
    }

    public WsClient(String str, Map<String, String> map, WebSocketManager webSocketManager, IWebSocketStatusListener iWebSocketStatusListener) throws URISyntaxException {
        super(new URI(str), new Draft_6455(), map, 1000);
        this.isOpen = false;
        this.isClose = false;
        this.pingCnt = 0;
        this.pongCnt = 0;
        this.webSocketManager = webSocketManager;
        this.statusListener = iWebSocketStatusListener;
    }

    public WsClient(String str, Map<String, String> map, WebSocketManager webSocketManager, IWebSocketStatusListener iWebSocketStatusListener, Draft draft) throws URISyntaxException {
        super(new URI(str), draft, map, 1000);
        this.isOpen = false;
        this.isClose = false;
        this.pingCnt = 0;
        this.pongCnt = 0;
        this.webSocketManager = webSocketManager;
        this.statusListener = iWebSocketStatusListener;
    }

    private void startKeepAlive() {
        if (this.heartbeatService != null) {
            return;
        }
        this.heartbeatService = Executors.newSingleThreadScheduledExecutor(ThreadFactoryUtils.threadFactory("WsClient-Heartbeat"));
        this.heartbeatService.scheduleWithFixedDelay(new TimerTask() { // from class: org.WsClient.1
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                try {
                    WsClient.this.sendKeepAlive();
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        }, 10000L, 15000L, TimeUnit.MILLISECONDS);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void sendKeepAlive() {
        if (isOpen()) {
            this.pingCnt++;
            LogUtil.printVariables(2, LogUtil.TAG_WS_SEND, "ping " + this.pingCnt);
            PingFrame pingFrame = new PingFrame();
            pingFrame.setFin(true);
            sendFrame(pingFrame);
        }
    }

    @Override // org.java_websocket.client.WebSocketClient
    public void connect() {
        connectStartTime = System.currentTimeMillis();
        try {
            HashMap map = new HashMap();
            map.put(RtspHeaders.Values.TIME, Long.valueOf(TimeManager.getInstance().getCurrentTimeMS()));
            ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_SOCKET_CONNECT_BEGIN, map);
        } catch (Exception unused) {
        }
        super.connect();
    }

    @Override // org.java_websocket.WebSocketAdapter, org.java_websocket.WebSocketListener
    public void onWebsocketPong(WebSocket webSocket, Framedata framedata) {
        super.onWebsocketPong(webSocket, framedata);
        this.pongCnt++;
        LogUtil.printVariables(2, LogUtil.TAG_WS_RECIEVE, "pong " + this.pongCnt);
    }

    @Override // org.java_websocket.client.WebSocketClient
    public void onOpen(ServerHandshake serverHandshake) {
        this.isOpen = true;
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "Connected");
        try {
            this.statusListener.onConsoleOutput("Connected");
            this.webSocketManager.resetReconnectInterval();
            this.webSocketManager.onOpen();
            startKeepAlive();
            LogController.getInstance().event("WSClientOpen");
            if (connectStartTime > 0 && !dot) {
                ChatDot.chatDotWebsocket(this.uri, System.currentTimeMillis() - connectStartTime, null);
                dot = true;
            }
            HashMap map = new HashMap();
            map.put(RtspHeaders.Values.TIME, Long.valueOf(TimeManager.getInstance().getCurrentTimeMS()));
            ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_SOCKET_CONNECT_SUCCESS, map);
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    @Override // org.java_websocket.client.WebSocketClient
    public void onMessage(ByteBuffer byteBuffer) {
        ByteArrayInputStream byteArrayInputStream = new ByteArrayInputStream(byteBuffer.array());
        ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
        try {
            GZIPInputStream gZIPInputStream = new GZIPInputStream(byteArrayInputStream);
            byte[] bArr = new byte[1024];
            while (true) {
                int i = gZIPInputStream.read(bArr);
                if (i != -1) {
                    byteArrayOutputStream.write(bArr, 0, i);
                } else {
                    gZIPInputStream.close();
                    byteArrayOutputStream.close();
                    onMessage(byteArrayOutputStream.toString());
                    return;
                }
            }
        } catch (IOException e) {
            LogUtil.printException(e);
        }
    }

    @Override // org.java_websocket.client.WebSocketClient
    public void onMessage(String str) {
        try {
            this.webSocketManager.handleMessage(str);
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    @Override // org.java_websocket.client.WebSocketClient
    public void onClose(int i, String str, boolean z) {
        this.isClose = true;
        this.isOpen = false;
        WebSocketManager.latestDisconnectTime = TimeManager.getInstance().getCurrentTimeMS();
        String str2 = String.format(Locale.US, "WSClient.onClose Code:%d Reason:%s Remote:%b", Integer.valueOf(i), str, Boolean.valueOf(z));
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, str2);
        this.statusListener.onConsoleOutput(str2);
        LogUtil.trackMessage(str2);
        try {
            HashMap map = new HashMap();
            map.put(RtspHeaders.Values.TIME, Long.valueOf(TimeManager.getInstance().getCurrentTimeMS()));
            map.put("message", str2);
            ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_SOCKET_CONNECT_CLOSE, map);
        } catch (Exception unused) {
        }
        this.webSocketManager.handleDisconnect();
        this.webSocketManager.onConnectError();
        HashMap map2 = new HashMap();
        map2.put(AuthorizationResponseParser.CODE, i + "");
        map2.put("reason", str);
        if (ChatServiceController.hostActivity != null) {
            map2.put("net", com.elex.optc.log.Utils.getAPNType(ChatServiceController.hostActivity.getApplicationContext()) + "");
        }
        LogController.getInstance().event("WSClientClose", map2);
    }

    @Override // org.java_websocket.client.WebSocketClient
    public void onError(Exception exc) {
        this.isClose = true;
        this.isOpen = false;
        LogUtil.printException(exc);
        LogUtil.printVariablesWithFuctionName(5, LogUtil.TAG_WS_STATUS, "error", exc.getMessage());
        this.statusListener.onConsoleOutput("Error:" + exc.getMessage());
        LogUtil.trackMessage("WSClient.onError msg:" + exc.getMessage());
        try {
            HashMap map = new HashMap();
            map.put(RtspHeaders.Values.TIME, Long.valueOf(TimeManager.getInstance().getCurrentTimeMS()));
            map.put("message", exc.getMessage());
            ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_SOCKET_CONNECT_ERROR, map);
        } catch (Exception unused) {
        }
        this.webSocketManager.onConnectError();
        HashMap map2 = new HashMap();
        map2.put("msg", exc.getMessage());
        map2.put("cause", exc.getCause() + "");
        if (ChatServiceController.hostActivity != null) {
            map2.put("net", com.elex.optc.log.Utils.getAPNType(ChatServiceController.hostActivity.getApplicationContext()) + "");
        }
        LogController.getInstance().event("WSClientError", map2);
        if (connectStartTime <= 0 || dot) {
            return;
        }
        ChatDot.chatDotWebsocket(this.uri, System.currentTimeMillis() - connectStartTime, exc.getMessage());
        dot = true;
    }

    private String getClientID(JSONObject jSONObject) {
        try {
            return jSONObject.getString("server") + jSONObject.getString("clientid");
        } catch (Exception e) {
            LogUtil.printException(e);
            return null;
        }
    }

    public boolean isMyMessage(JSONObject jSONObject) {
        return StringUtils.isNotEmpty(this.clientID) && !this.clientID.equals(getClientID(jSONObject));
    }

    public void setClientID(JSONObject jSONObject) {
        this.clientID = getClientID(jSONObject);
    }

    private void resetClientID() {
        this.clientID = null;
    }
}
