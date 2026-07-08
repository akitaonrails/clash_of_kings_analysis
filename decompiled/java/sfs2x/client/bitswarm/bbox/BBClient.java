package sfs2x.client.bitswarm.bbox;

import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import com.amazonaws.services.s3.internal.Constants;
import com.facebook.internal.security.CertificateUtil;
import com.google.android.gms.fitness.FitnessStatusCodes;
import java.io.IOException;
import java.io.UnsupportedEncodingException;
import java.net.ConnectException;
import java.net.InetSocketAddress;
import java.net.URI;
import java.net.URISyntaxException;
import java.net.URLEncoder;
import java.util.HashMap;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.ScheduledThreadPoolExecutor;
import java.util.concurrent.TimeUnit;
import org.jboss.netty.bootstrap.ClientBootstrap;
import org.jboss.netty.buffer.ChannelBuffers;
import org.jboss.netty.channel.Channel;
import org.jboss.netty.channel.ChannelFuture;
import org.jboss.netty.channel.ChannelFutureListener;
import org.jboss.netty.channel.ChannelHandlerContext;
import org.jboss.netty.channel.ChannelPipeline;
import org.jboss.netty.channel.ChannelPipelineFactory;
import org.jboss.netty.channel.DefaultChannelPipeline;
import org.jboss.netty.channel.ExceptionEvent;
import org.jboss.netty.channel.MessageEvent;
import org.jboss.netty.channel.SimpleChannelUpstreamHandler;
import org.jboss.netty.channel.socket.nio.NioClientSocketChannelFactory;
import org.jboss.netty.handler.codec.http.DefaultHttpRequest;
import org.jboss.netty.handler.codec.http.HttpChunk;
import org.jboss.netty.handler.codec.http.HttpChunkAggregator;
import org.jboss.netty.handler.codec.http.HttpClientCodec;
import org.jboss.netty.handler.codec.http.HttpContentDecompressor;
import org.jboss.netty.handler.codec.http.HttpMethod;
import org.jboss.netty.handler.codec.http.HttpRequest;
import org.jboss.netty.handler.codec.http.HttpResponse;
import org.jboss.netty.handler.codec.http.HttpVersion;
import org.jboss.netty.util.CharsetUtil;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import sfs2x.client.bitswarm.BitSwarmClient;
import sfs2x.client.core.BaseEvent;
import sfs2x.client.core.EventDispatcher;
import sfs2x.client.core.IDispatchable;
import sfs2x.client.core.IEventListener;
import sfs2x.client.core.sockets.NettyTerminator;
import sfs2x.client.util.Base64;
import sfs2x.client.util.ByteArray;

/* JADX INFO: loaded from: classes7.dex */
public class BBClient implements IDispatchable {
    private final String BB_DEFAULT_HOST;
    private final int BB_DEFAULT_PORT;
    private final String BB_NULL;
    private final String BB_SERVLET;
    private final String CMD_CONNECT;
    private final String CMD_DATA;
    private final String CMD_POLL;
    private final int DEFAULT_POLL_SPEED;
    private final String ERR_INVALID_SESSION;
    private final int MAX_POLL_SPEED;
    private final int MIN_POLL_SPEED;
    private final int POLLING_TIMEOUT;
    private final String SEP;
    private final String SFS_HTTP;
    private String bbUrl;
    private BitSwarmClient bitswarm;
    private ClientBootstrap bootstrap;
    private Channel channel;
    private boolean debug;
    private EventDispatcher dispatcher;
    private String host;
    private boolean isConnected;
    private long lastPollingTime;
    private final Logger log;
    private final Runnable pollRunner;
    private final ScheduledExecutorService pollScheduler;
    private int pollSpeed;
    private int port;
    private String sessId;
    URI uri;

    private final class PollRunner implements Runnable {
        private PollRunner() {
        }

        /* synthetic */ PollRunner(BBClient bBClient, PollRunner pollRunner) {
            this();
        }

        @Override // java.lang.Runnable
        public void run() {
            BBClient.this.poll();
        }
    }

    private final class PollTimeOutMonitor implements Runnable {
        public PollTimeOutMonitor() {
            BBClient.this.lastPollingTime = System.currentTimeMillis();
        }

        @Override // java.lang.Runnable
        public void run() {
            if (System.currentTimeMillis() > BBClient.this.lastPollingTime + 45000) {
                HashMap map = new HashMap();
                map.put("reason", "unknown");
                BBClient.this.dispatchEvent(new BBEvent(BBEvent.DISCONNECT, map));
                BBClient.this.pollScheduler.shutdownNow();
            }
        }
    }

    public BBClient() {
        this.BB_DEFAULT_HOST = "localhost";
        this.BB_DEFAULT_PORT = 8080;
        this.BB_SERVLET = "BlueBox/BlueBox.do";
        this.BB_NULL = Constants.NULL_VERSION_ID;
        this.CMD_CONNECT = "connect";
        this.CMD_POLL = "poll";
        this.CMD_DATA = "data";
        this.ERR_INVALID_SESSION = "err01";
        this.SFS_HTTP = "sfsHttp";
        this.SEP = AESEncryptionHelper.SEPARATOR;
        this.MIN_POLL_SPEED = 50;
        this.MAX_POLL_SPEED = FitnessStatusCodes.NEEDS_OAUTH_PERMISSIONS;
        this.DEFAULT_POLL_SPEED = 300;
        this.POLLING_TIMEOUT = 45000;
        this.isConnected = false;
        this.host = "localhost";
        this.port = 8080;
        this.sessId = null;
        this.pollSpeed = 300;
        this.lastPollingTime = 0L;
        this.log = LoggerFactory.getLogger(getClass());
        this.pollScheduler = new ScheduledThreadPoolExecutor(3);
        this.pollRunner = new PollRunner(this, null);
    }

    private void init(BitSwarmClient bitSwarmClient, String str, int i, boolean z) {
        this.bitswarm = bitSwarmClient;
        this.host = str;
        this.port = i;
        setDebug(z);
        if (this.dispatcher == null) {
            this.dispatcher = new EventDispatcher(this);
        }
    }

    public BBClient(BitSwarmClient bitSwarmClient) {
        this();
        init(bitSwarmClient, "localhost", 8080, false);
    }

    public BBClient(String str, BitSwarmClient bitSwarmClient) {
        this();
        init(bitSwarmClient, str, 8080, false);
    }

    public BBClient(String str, int i, BitSwarmClient bitSwarmClient) {
        this();
        init(bitSwarmClient, str, i, false);
    }

    public BBClient(String str, int i, boolean z, BitSwarmClient bitSwarmClient) {
        this();
        init(bitSwarmClient, str, i, z);
    }

    public boolean isConnected() {
        return this.sessId != null;
    }

    public String getHost() {
        return this.host;
    }

    public int getPort() {
        return this.port;
    }

    public String getSessionId() {
        return this.sessId;
    }

    public void connect() {
        connect("127.0.0.1", 8080);
    }

    public void connect(String str) {
        connect(str, 8080);
    }

    public void connect(String str, int i) {
        if (this.isConnected) {
            this.log.warn("BB is already connected!");
            return;
        }
        this.host = str;
        this.port = i;
        this.bbUrl = "http://" + str + CertificateUtil.DELIMITER + i + "/BlueBox/BlueBox.do";
        try {
            this.uri = new URI(this.bbUrl);
            this.bootstrap = new ClientBootstrap(new NioClientSocketChannelFactory(Executors.newCachedThreadPool(), Executors.newCachedThreadPool()));
            this.bootstrap.setPipelineFactory(new HttpClientPipelineFactory((this.uri.getScheme() == null ? "http" : this.uri.getScheme()).equalsIgnoreCase("https")));
            sendRequest("connect");
        } catch (URISyntaxException unused) {
            this.log.warn("Wrong uri: " + this.bbUrl);
        }
    }

    public void send(ByteArray byteArray) {
        if (!this.isConnected) {
            this.log.warn("BB sending error: can't send data, BlueBox connection is not active");
        }
        try {
            sendRequest("data", byteArray);
        } catch (Exception e) {
            this.log.warn("BB sending error: " + e.getMessage());
        }
    }

    public void close(String str) {
        handleConnectionLost(true, str);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onHttpError(Throwable th, boolean z) {
        handleConnectionLost(z);
        HashMap map = new HashMap();
        map.put("message", th.getMessage());
        dispatchEvent(new BBEvent(BBEvent.IO_ERROR, map));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onHttpResponse(String str) {
        try {
            if (isDebug()) {
                this.log.info("[ BB-Receive ]: " + str);
            }
            String[] strArrSplit = str.split("\\|");
            if (strArrSplit.length < 2) {
                return;
            }
            String str2 = strArrSplit[0];
            String str3 = strArrSplit[1];
            if (str2.equals("connect")) {
                this.sessId = str3;
                this.isConnected = true;
                dispatchEvent(new BBEvent(BBEvent.CONNECT));
                this.pollScheduler.scheduleAtFixedRate(new PollTimeOutMonitor(), 0L, 45000L, TimeUnit.MILLISECONDS);
                pollNext();
                return;
            }
            if (str2.equals("poll")) {
                ByteArray byteArrayDecodeResponse = !str3.equals(Constants.NULL_VERSION_ID) ? decodeResponse(str3) : null;
                pollNext();
                if (byteArrayDecodeResponse != null) {
                    HashMap map = new HashMap();
                    map.put("data", byteArrayDecodeResponse);
                    dispatchEvent(new BBEvent(BBEvent.DATA, map));
                    return;
                }
                return;
            }
            if (str2.equals("err01")) {
                onHttpError(new Exception("Invalid BB session !"), false);
            }
        } catch (Exception e) {
            onHttpError(e, false);
        }
    }

    private void pollNext() {
        if (this.isConnected) {
            this.pollScheduler.schedule(this.pollRunner, getPollSpeed(), TimeUnit.MILLISECONDS);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void poll() {
        if (this.isConnected) {
            this.lastPollingTime = System.currentTimeMillis();
            sendRequest("poll");
        }
    }

    private void sendRequest(String str) {
        sendRequest(str, null);
    }

    private void sendRequest(final String str, final Object obj) {
        this.pollScheduler.submit(new Runnable() { // from class: sfs2x.client.bitswarm.bbox.BBClient.1
            @Override // java.lang.Runnable
            public void run() {
                BBClient.this.bootstrap.connect(new InetSocketAddress(BBClient.this.host, BBClient.this.port)).addListener(BBClient.this.new BBChannelFutureListener(BBClient.this.createRequest(str, obj)));
            }
        });
    }

    private final class BBChannelFutureListener implements ChannelFutureListener {
        private final HttpRequest request;

        public BBChannelFutureListener(HttpRequest httpRequest) {
            this.request = httpRequest;
        }

        @Override // org.jboss.netty.channel.ChannelFutureListener
        public void operationComplete(ChannelFuture channelFuture) throws Exception {
            BBClient.this.channel = channelFuture.getChannel();
            BBClient.this.channel.write(this.request);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public HttpRequest createRequest(String str, Object obj) {
        String strEncodeRequest = encodeRequest(str, obj);
        DefaultHttpRequest defaultHttpRequest = new DefaultHttpRequest(HttpVersion.HTTP_1_1, HttpMethod.POST, this.uri.toASCIIString());
        defaultHttpRequest.setHeader("Host", String.valueOf(this.host) + CertificateUtil.DELIMITER + this.port);
        defaultHttpRequest.setHeader("Connection", "close");
        defaultHttpRequest.setHeader("Content-Type", "application/x-www-form-urlencoded");
        defaultHttpRequest.setHeader("Accept-Encoding", "gzip");
        byte[] bytes = new byte[0];
        try {
            bytes = ("sfsHttp=" + strEncodeRequest).getBytes("UTF-8");
        } catch (UnsupportedEncodingException e) {
            this.log.warn("Unsupported encoding: " + e.getLocalizedMessage());
        }
        defaultHttpRequest.setContent(ChannelBuffers.copiedBuffer(bytes));
        defaultHttpRequest.setHeader("Content-Length", Integer.valueOf(bytes.length));
        return defaultHttpRequest;
    }

    private void handleConnectionLost(boolean z) {
        handleConnectionLost(z, null);
    }

    private void handleConnectionLost(boolean z, String str) {
        try {
            if (this.isConnected) {
                this.isConnected = false;
                this.sessId = null;
                this.pollScheduler.shutdownNow();
                this.channel.close();
                this.channel = null;
                if (z) {
                    HashMap map = new HashMap();
                    map.put("reason", str);
                    dispatchEvent(new BBEvent(BBEvent.DISCONNECT, map));
                }
            }
        } finally {
            new NettyTerminator(this.bootstrap);
        }
    }

    private String encodeRequest(String str, Object obj) {
        String str2 = Constants.NULL_VERSION_ID;
        if (str == null) {
            str = Constants.NULL_VERSION_ID;
        }
        if (obj == null) {
            obj = Constants.NULL_VERSION_ID;
        } else if (obj instanceof ByteArray) {
            obj = toBase64String(((ByteArray) obj).getBytes());
        }
        StringBuilder sb = new StringBuilder("");
        String str3 = this.sessId;
        if (str3 != null) {
            str2 = str3;
        }
        sb.append(str2);
        sb.append(AESEncryptionHelper.SEPARATOR);
        sb.append(str);
        sb.append(AESEncryptionHelper.SEPARATOR);
        sb.append(obj);
        try {
            return URLEncoder.encode(sb.toString(), "UTF-8");
        } catch (UnsupportedEncodingException unused) {
            throw new RuntimeException("Unable to encode BlueBox Message. Missing UTF-8 support!");
        }
    }

    private String toBase64String(byte[] bArr) {
        return Base64.encodeBytes(bArr);
    }

    private byte[] fromBase64String(String str) throws IOException {
        return Base64.decode(str);
    }

    private ByteArray decodeResponse(String str) throws IOException {
        return new ByteArray(fromBase64String(str));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void dispatchEvent(BaseEvent baseEvent) {
        this.dispatcher.dispatchEvent(baseEvent);
    }

    public boolean isDebug() {
        return this.debug;
    }

    public void setDebug(boolean z) {
        this.debug = z;
    }

    public void setPollSpeed(int i) {
        if (i < 50 || i > 5000) {
            i = 300;
        }
        this.pollSpeed = i;
    }

    public int getPollSpeed() {
        return this.pollSpeed;
    }

    @Override // sfs2x.client.core.IDispatchable, sfs2x.client.ISmartFox
    public EventDispatcher getDispatcher() {
        return this.dispatcher;
    }

    @Override // sfs2x.client.core.IDispatchable
    public void addEventListener(String str, IEventListener iEventListener) {
        this.dispatcher.addEventListener(str, iEventListener);
    }

    private class HttpClientPipelineFactory implements ChannelPipelineFactory {
        private final boolean ssl;

        public HttpClientPipelineFactory(boolean z) {
            this.ssl = z;
        }

        @Override // org.jboss.netty.channel.ChannelPipelineFactory
        public ChannelPipeline getPipeline() throws Exception {
            DefaultChannelPipeline defaultChannelPipeline = new DefaultChannelPipeline();
            defaultChannelPipeline.addLast("codec", new HttpClientCodec());
            defaultChannelPipeline.addLast("inflater", new HttpContentDecompressor());
            defaultChannelPipeline.addLast("aggregator", new HttpChunkAggregator(1048576));
            defaultChannelPipeline.addLast("handler", new HttpResponseHandler(BBClient.this, null));
            return defaultChannelPipeline;
        }
    }

    private class HttpResponseHandler extends SimpleChannelUpstreamHandler {
        private boolean readingChunks;

        private HttpResponseHandler() {
        }

        /* synthetic */ HttpResponseHandler(BBClient bBClient, HttpResponseHandler httpResponseHandler) {
            this();
        }

        @Override // org.jboss.netty.channel.SimpleChannelUpstreamHandler
        public void exceptionCaught(ChannelHandlerContext channelHandlerContext, ExceptionEvent exceptionEvent) throws Exception {
            if (exceptionEvent.getCause() instanceof ConnectException) {
                if (BBClient.this.bitswarm == null || BBClient.this.bitswarm.getSfs().isConnecting()) {
                    BBClient.this.onHttpError(exceptionEvent.getCause(), true);
                } else {
                    BBClient.this.onHttpError(exceptionEvent.getCause(), false);
                }
            }
        }

        @Override // org.jboss.netty.channel.SimpleChannelUpstreamHandler
        public void messageReceived(ChannelHandlerContext channelHandlerContext, MessageEvent messageEvent) throws Exception {
            if (!this.readingChunks) {
                HttpResponse httpResponse = (HttpResponse) messageEvent.getMessage();
                if (httpResponse.getStatus().getCode() == 200 && httpResponse.isChunked()) {
                    this.readingChunks = true;
                    return;
                } else {
                    BBClient.this.onHttpResponse(httpResponse.getContent().toString(CharsetUtil.UTF_8));
                    return;
                }
            }
            if (((HttpChunk) messageEvent.getMessage()).isLast()) {
                this.readingChunks = false;
            }
        }
    }
}
