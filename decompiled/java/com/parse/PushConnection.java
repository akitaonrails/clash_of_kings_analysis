package com.parse;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.Bundle;
import android.os.Looper;
import android.os.SystemClock;
import bolts.Continuation;
import bolts.Task;
import com.parse.ConnectivityNotifier;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Set;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicLong;
import java.util.concurrent.locks.Condition;
import java.util.concurrent.locks.Lock;
import java.util.concurrent.locks.ReentrantLock;
import javax.net.ssl.SSLSocket;
import javax.net.ssl.SSLSocketFactory;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;
import org.json.JSONException;
import org.json.JSONObject;
import org.json.JSONTokener;

/* JADX INFO: loaded from: classes5.dex */
class PushConnection {
    private static final int CONNECT_TIMEOUT_MS = 40000;
    private static final boolean ENABLE_QUICK_ACK_CHECK = true;
    static boolean ENABLE_RETRY_DELAY = true;
    static long KEEP_ALIVE_ACK_INTERVAL = 60000;
    static long KEEP_ALIVE_INTERVAL = 900000;
    private static final long MAX_RETRY_DELAY_MS = 300000;
    private static final long MIN_RETRY_DELAY_MS = 15000;
    private static final double RETRY_MULT_FACTOR_MAX = 2.0d;
    private static final double RETRY_MULT_FACTOR_MIN = 1.5d;
    private static final String TAG = "com.parse.PushConnection";
    private static List<StateTransitionListener> stateTransitionListeners;
    private final Context context;
    private final EventSet eventSet;
    private final ExecutorService executor;
    private final String host;
    private final AtomicLong lastReadTime;
    private final int port;

    private enum Event {
        START,
        STOP,
        CONNECTIVITY_CHANGED,
        KEEP_ALIVE_ERROR,
        READ_ERROR
    }

    public interface StateTransitionListener {
        void onStateChange(PushConnection pushConnection, State state, State state2);
    }

    public PushConnection(Context context, String str, int i) {
        this.context = context.getApplicationContext();
        this.host = str;
        this.port = i;
        ExecutorService executorServiceNewSingleThreadExecutor = Executors.newSingleThreadExecutor();
        this.executor = executorServiceNewSingleThreadExecutor;
        this.eventSet = new EventSet();
        this.lastReadTime = new AtomicLong();
        WaitStartState waitStartState = new WaitStartState();
        dispatchOnStateChange(this, null, waitStartState);
        executorServiceNewSingleThreadExecutor.execute(waitStartState);
    }

    public synchronized void start() {
        this.eventSet.signalEvent(Event.START);
    }

    public synchronized void stop() {
        this.eventSet.signalEvent(Event.STOP);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static boolean writeLine(Socket socket, String str) {
        if (Thread.currentThread() == Looper.getMainLooper().getThread()) {
            throw new Error("Wrote to push socket on main thread.");
        }
        try {
            OutputStream outputStream = socket.getOutputStream();
            outputStream.write((str + "\n").getBytes("UTF-8"));
            outputStream.flush();
            return true;
        } catch (IOException e) {
            PLog.v(TAG, "PushConnection write failed: " + str + " due to exception: " + e);
            return false;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void closeSocket(Socket socket) {
        try {
            if (!(socket instanceof SSLSocket)) {
                socket.shutdownInput();
            }
            socket.close();
        } catch (IOException unused) {
        }
    }

    public static void registerStateTransitionListener(StateTransitionListener stateTransitionListener) {
        synchronized (PushConnection.class) {
            if (stateTransitionListeners == null) {
                stateTransitionListeners = new ArrayList();
            }
            if (!stateTransitionListeners.contains(stateTransitionListener)) {
                stateTransitionListeners.add(stateTransitionListener);
            }
        }
    }

    public static void unregisterStateTransitionListener(StateTransitionListener stateTransitionListener) {
        synchronized (PushConnection.class) {
            List<StateTransitionListener> list = stateTransitionListeners;
            if (list == null) {
                return;
            }
            list.remove(stateTransitionListener);
            if (stateTransitionListeners.size() == 0) {
                stateTransitionListeners = null;
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void dispatchOnStateChange(PushConnection pushConnection, State state, State state2) {
        synchronized (PushConnection.class) {
            List<StateTransitionListener> list = stateTransitionListeners;
            if (list != null) {
                Iterator<StateTransitionListener> it = list.iterator();
                while (it.hasNext()) {
                    it.next().onStateChange(pushConnection, state, state2);
                }
            }
        }
    }

    static JSONObject makeHandshake(String str, String str2, String str3, String str4, boolean z) throws JSONException {
        return new JSONObject().put("oauth_key", str).put("v", str2).put("installation_id", str3).putOpt("last", str4).put("ack_keep_alive", z);
    }

    public abstract class State implements Runnable {
        public boolean isTerminal() {
            return false;
        }

        public abstract State runState();

        public State() {
        }

        @Override // java.lang.Runnable
        public void run() {
            State stateRunState = runState();
            PushConnection.dispatchOnStateChange(PushConnection.this, this, stateRunState);
            if (isTerminal()) {
                PLog.i(PushConnection.TAG, this + " finished and is the terminal state. Thread exiting.");
                PushConnection.this.executor.shutdown();
                return;
            }
            if (stateRunState != null) {
                PLog.i(PushConnection.TAG, "PushConnection transitioning from " + this + " to " + stateRunState);
                PushConnection.this.executor.execute(stateRunState);
                return;
            }
            throw new NullPointerException(this + " tried to transition to null state.");
        }
    }

    public class WaitStartState extends State {
        public WaitStartState() {
            super();
        }

        @Override // com.parse.PushConnection.State
        public State runState() {
            Set<Event> setAwait = PushConnection.this.eventSet.await(Event.START, Event.STOP);
            if (setAwait.contains(Event.STOP)) {
                return PushConnection.this.new StoppedState();
            }
            if (setAwait.contains(Event.START)) {
                return PushConnection.this.new ConnectState(0L);
            }
            return null;
        }
    }

    public class ConnectState extends State {
        private long lastDelay;

        public ConnectState(long j) {
            super();
            this.lastDelay = j;
        }

        @Override // com.parse.PushConnection.State
        public State runState() {
            Socket socketCreateSocket;
            boolean zSendHandshake;
            Object e = null;
            try {
                if (!"push.parse.com".equals(PushConnection.this.host)) {
                    socketCreateSocket = new Socket();
                } else {
                    socketCreateSocket = SSLSocketFactory.getDefault().createSocket();
                }
            } catch (IOException | SecurityException e2) {
                socketCreateSocket = null;
                e = e2;
            }
            try {
                socketCreateSocket.connect(new InetSocketAddress(PushConnection.this.host, PushConnection.this.port), PushConnection.CONNECT_TIMEOUT_MS);
                socketCreateSocket.setKeepAlive(true);
                socketCreateSocket.setTcpNoDelay(true);
                zSendHandshake = sendHandshake(socketCreateSocket);
            } catch (IOException e3) {
                e = e3;
                zSendHandshake = false;
            } catch (SecurityException e4) {
                e = e4;
                zSendHandshake = false;
            }
            if (e != null) {
                PLog.i(PushConnection.TAG, "Failed to connect to push server due to " + e);
            }
            if (!zSendHandshake) {
                PushConnection.closeSocket(socketCreateSocket);
                return PushConnection.this.new WaitRetryState(nextDelay());
            }
            return PushConnection.this.new ConnectedState(socketCreateSocket);
        }

        private boolean sendHandshake(Socket socket) {
            try {
                return PushConnection.writeLine(socket, PushConnection.makeHandshake(ParsePlugins.get().applicationId(), Parse.externalVersionName(), ParsePlugins.get().installationId().get(), PushRouter.getInstance().getLastReceivedTimestamp(), true).toString());
            } catch (JSONException e) {
                PLog.e(PushConnection.TAG, "Unexpected JSONException serializing push handshake", e);
                return false;
            }
        }

        private long nextDelay() {
            return Math.min(Math.max(PushConnection.MIN_RETRY_DELAY_MS, (long) (this.lastDelay * ((Math.random() * 0.5d) + PushConnection.RETRY_MULT_FACTOR_MIN))), 300000L);
        }
    }

    public class ConnectedState extends State {
        private final Socket socket;

        public ConnectedState(Socket socket) {
            super();
            this.socket = socket;
        }

        /* JADX WARN: Multi-variable type inference failed */
        @Override // com.parse.PushConnection.State
        public State runState() {
            State stoppedState = null;
            ReachabilityMonitor reachabilityMonitor = new ReachabilityMonitor();
            KeepAliveMonitor keepAliveMonitor = PushConnection.this.new KeepAliveMonitor(this.socket, PushConnection.KEEP_ALIVE_INTERVAL);
            ReaderThread readerThread = PushConnection.this.new ReaderThread(this.socket);
            reachabilityMonitor.register();
            keepAliveMonitor.register();
            readerThread.start();
            while (stoppedState == null) {
                Set<Event> setAwait = PushConnection.this.eventSet.await(Event.STOP, Event.CONNECTIVITY_CHANGED, Event.KEEP_ALIVE_ERROR, Event.READ_ERROR);
                if (setAwait.contains(Event.STOP)) {
                    stoppedState = PushConnection.this.new StoppedState();
                } else if (setAwait.contains(Event.READ_ERROR) || setAwait.contains(Event.KEEP_ALIVE_ERROR) || setAwait.contains(Event.CONNECTIVITY_CHANGED)) {
                    PLog.i(PushConnection.TAG, "Retrying due to " + setAwait);
                    stoppedState = PushConnection.this.new WaitRetryState(0L);
                }
            }
            reachabilityMonitor.unregister();
            keepAliveMonitor.unregister();
            readerThread.stopReading();
            PushConnection.closeSocket(this.socket);
            PushConnection.this.eventSet.removeEvents(Event.CONNECTIVITY_CHANGED, Event.KEEP_ALIVE_ERROR, Event.READ_ERROR);
            return stoppedState;
        }
    }

    public class WaitRetryState extends State {
        private long delay;

        public WaitRetryState(long j) {
            super();
            this.delay = j;
        }

        @Override // com.parse.PushConnection.State
        public State runState() {
            PushConnection.this.eventSet.removeEvents(Event.START);
            long j = this.delay;
            if (!PushConnection.ENABLE_RETRY_DELAY) {
                j = 0;
            }
            Set<Event> setTimedAwait = PushConnection.this.eventSet.timedAwait(j, Event.STOP, Event.START);
            if (setTimedAwait.contains(Event.STOP)) {
                return PushConnection.this.new StoppedState();
            }
            if (setTimedAwait.contains(Event.START)) {
                return PushConnection.this.new ConnectState(0L);
            }
            return PushConnection.this.new ConnectState(this.delay);
        }
    }

    public class StoppedState extends State {
        @Override // com.parse.PushConnection.State
        public boolean isTerminal() {
            return true;
        }

        @Override // com.parse.PushConnection.State
        public State runState() {
            return null;
        }

        public StoppedState() {
            super();
        }
    }

    private class ReachabilityMonitor {
        private ConnectivityNotifier.ConnectivityListener listener;
        private boolean unregistered;

        private ReachabilityMonitor() {
        }

        public void register() {
            this.listener = new ConnectivityNotifier.ConnectivityListener() { // from class: com.parse.PushConnection.ReachabilityMonitor.1
                @Override // com.parse.ConnectivityNotifier.ConnectivityListener
                public void networkConnectivityStatusChanged(Context context, Intent intent) {
                    synchronized (ReachabilityMonitor.this) {
                        if (!ReachabilityMonitor.this.unregistered) {
                            Bundle extras = intent.getExtras();
                            StringBuilder sb = new StringBuilder("{");
                            boolean z = true;
                            for (String str : extras.keySet()) {
                                if (!z) {
                                    sb.append(", ");
                                }
                                sb.append(str);
                                sb.append("=");
                                sb.append(extras.get(str));
                                z = false;
                            }
                            sb.append("}");
                            PLog.i(PushConnection.TAG, "Connectivity State Changed: intent=" + intent + " extras=" + sb.toString());
                            PushConnection.this.eventSet.signalEvent(Event.CONNECTIVITY_CHANGED);
                        }
                    }
                }
            };
            ConnectivityNotifier.getNotifier(PushConnection.this.context).addListener(this.listener);
        }

        public void unregister() {
            ConnectivityNotifier.getNotifier(PushConnection.this.context).removeListener(this.listener);
            synchronized (this) {
                this.unregistered = true;
            }
        }
    }

    private class KeepAliveMonitor {
        private PendingIntent broadcast;
        private final long interval;
        private Task<Void> keepAliveTask;
        private AlarmManager manager;
        private BroadcastReceiver readReceiver;
        private final Socket socket;
        private boolean unregistered;
        private BroadcastReceiver writeReceiver;

        public KeepAliveMonitor(Socket socket, long j) {
            this.socket = socket;
            this.interval = j;
        }

        public void register() {
            String packageName = PushConnection.this.context.getPackageName();
            final Intent intent = new Intent("com.parse.PushConnection.readKeepAlive");
            intent.setPackage(packageName);
            intent.addCategory(packageName);
            Intent intent2 = new Intent("com.parse.PushConnection.writeKeepAlive");
            intent2.setPackage(packageName);
            intent2.addCategory(packageName);
            this.manager = (AlarmManager) PushConnection.this.context.getSystemService(androidx.core.app.NotificationCompat.CATEGORY_ALARM);
            PendingIntent broadcast = PendingIntent.getBroadcast(PushConnection.this.context, 0, intent, 0);
            if (broadcast != null) {
                this.manager.cancel(broadcast);
                broadcast.cancel();
            } else {
                PLog.e(PushConnection.TAG, "oldReadBroadcast was null");
            }
            PendingIntent broadcast2 = PendingIntent.getBroadcast(PushConnection.this.context, 0, intent2, 0);
            this.broadcast = broadcast2;
            this.manager.cancel(broadcast2);
            long jElapsedRealtime = SystemClock.elapsedRealtime();
            long j = this.interval;
            this.manager.setInexactRepeating(2, jElapsedRealtime + (j / 4), j, this.broadcast);
            this.readReceiver = new BroadcastReceiver() { // from class: com.parse.PushConnection.KeepAliveMonitor.1
                @Override // android.content.BroadcastReceiver
                public void onReceive(Context context, Intent intent3) {
                    long jElapsedRealtime2 = SystemClock.elapsedRealtime() - PushConnection.this.lastReadTime.get();
                    if (jElapsedRealtime2 > PushConnection.KEEP_ALIVE_ACK_INTERVAL * 2) {
                        PLog.v(PushConnection.TAG, "Keep alive failure: last read was " + jElapsedRealtime2 + " ms ago.");
                        KeepAliveMonitor.this.signalKeepAliveFailure();
                    }
                }
            };
            this.writeReceiver = new BroadcastReceiver() { // from class: com.parse.PushConnection.KeepAliveMonitor.2
                @Override // android.content.BroadcastReceiver
                public void onReceive(Context context, Intent intent3) {
                    final ParseWakeLock parseWakeLockAcquireNewWakeLock = ParseWakeLock.acquireNewWakeLock(PushConnection.this.context, 1, "push-keep-alive", 20000L);
                    if (KeepAliveMonitor.this.keepAliveTask == null) {
                        KeepAliveMonitor.this.keepAliveTask = Task.forResult(null);
                    }
                    KeepAliveMonitor keepAliveMonitor = KeepAliveMonitor.this;
                    keepAliveMonitor.keepAliveTask = keepAliveMonitor.keepAliveTask.continueWith(new Continuation<Void, Void>() { // from class: com.parse.PushConnection.KeepAliveMonitor.2.1
                        @Override // bolts.Continuation
                        public Void then(Task<Void> task) {
                            if (!PushConnection.writeLine(KeepAliveMonitor.this.socket, "{}")) {
                                KeepAliveMonitor.this.signalKeepAliveFailure();
                            }
                            try {
                                Thread.sleep(2500L);
                            } catch (InterruptedException unused) {
                            }
                            if (SystemClock.elapsedRealtime() - PushConnection.this.lastReadTime.get() > 5000) {
                                KeepAliveMonitor.this.manager.set(2, SystemClock.elapsedRealtime() + PushConnection.KEEP_ALIVE_ACK_INTERVAL, PendingIntent.getBroadcast(PushConnection.this.context, System.identityHashCode(this), intent, 1342177280));
                            } else {
                                PLog.v(PushConnection.TAG, "Keep alive ack was received quickly.");
                            }
                            parseWakeLockAcquireNewWakeLock.release();
                            return null;
                        }
                    }, ParseRESTCommand.NETWORK_EXECUTOR);
                }
            };
            IntentFilter intentFilter = new IntentFilter("com.parse.PushConnection.readKeepAlive");
            intentFilter.addCategory(packageName);
            PushConnection.this.context.registerReceiver(this.readReceiver, intentFilter);
            IntentFilter intentFilter2 = new IntentFilter("com.parse.PushConnection.writeKeepAlive");
            intentFilter2.addCategory(packageName);
            PushConnection.this.context.registerReceiver(this.writeReceiver, intentFilter2);
        }

        /* JADX INFO: Access modifiers changed from: private */
        public synchronized void signalKeepAliveFailure() {
            if (!this.unregistered) {
                PushConnection.this.eventSet.signalEvent(Event.KEEP_ALIVE_ERROR);
            }
        }

        public void unregister() {
            Context applicationContext = Parse.getApplicationContext();
            applicationContext.unregisterReceiver(this.readReceiver);
            applicationContext.unregisterReceiver(this.writeReceiver);
            this.manager.cancel(this.broadcast);
            this.broadcast.cancel();
            synchronized (this) {
                this.unregistered = true;
            }
        }
    }

    private class ReaderThread extends Thread {
        private final Socket socket;
        private boolean stopped = false;

        public ReaderThread(Socket socket) {
            this.socket = socket;
        }

        @Override // java.lang.Thread, java.lang.Runnable
        public void run() throws Throwable {
            BufferedReader bufferedReader;
            Throwable th;
            InputStream inputStream;
            BufferedReader bufferedReader2 = null;
            try {
                inputStream = this.socket.getInputStream();
                if (inputStream != null) {
                    try {
                        bufferedReader = new BufferedReader(new InputStreamReader(inputStream));
                        try {
                            runReaderLoop(bufferedReader);
                        } catch (IOException unused) {
                        } catch (Throwable th2) {
                            th = th2;
                            ParseIOUtils.closeQuietly(bufferedReader);
                            ParseIOUtils.closeQuietly(inputStream);
                            throw th;
                        }
                        bufferedReader2 = bufferedReader;
                    } catch (IOException unused2) {
                    } catch (Throwable th3) {
                        bufferedReader = null;
                        th = th3;
                    }
                }
            } catch (IOException unused3) {
                inputStream = null;
            } catch (Throwable th4) {
                bufferedReader = null;
                th = th4;
                inputStream = null;
            }
            ParseIOUtils.closeQuietly(bufferedReader2);
            ParseIOUtils.closeQuietly(inputStream);
            synchronized (this) {
                if (!this.stopped) {
                    PushConnection.this.eventSet.signalEvent(Event.READ_ERROR);
                }
            }
        }

        private void runReaderLoop(BufferedReader bufferedReader) {
            String line;
            while (true) {
                JSONObject jSONObject = null;
                try {
                    line = bufferedReader.readLine();
                    try {
                        PushConnection.this.lastReadTime.set(SystemClock.elapsedRealtime());
                    } catch (IOException unused) {
                    }
                } catch (IOException unused2) {
                    line = null;
                }
                if (line == null) {
                    return;
                }
                try {
                    jSONObject = new JSONObject(new JSONTokener(line));
                } catch (JSONException e) {
                    PLog.e(PushConnection.TAG, "bad json: " + line, e);
                }
                if (jSONObject != null) {
                    PushConnection.handlePush(jSONObject);
                }
                synchronized (this) {
                    if (this.stopped) {
                        return;
                    }
                }
            }
        }

        public void stopReading() {
            synchronized (this) {
                this.stopped = true;
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void handlePush(JSONObject jSONObject) {
        PushRouter.getInstance().handlePush(jSONObject.optString("push_id", null), jSONObject.optString(RtspHeaders.Values.TIME, null), jSONObject.optString("channel", null), jSONObject.optJSONObject("data"));
    }

    private static class EventSet {
        private final Condition condition;
        private final Lock lock;
        private final HashSet<Event> signaledEvents;

        private EventSet() {
            ReentrantLock reentrantLock = new ReentrantLock();
            this.lock = reentrantLock;
            this.condition = reentrantLock.newCondition();
            this.signaledEvents = new HashSet<>();
        }

        public void signalEvent(Event event) {
            this.lock.lock();
            try {
                this.signaledEvents.add(event);
                this.condition.signalAll();
            } finally {
                this.lock.unlock();
            }
        }

        public void removeEvents(Event... eventArr) {
            this.lock.lock();
            try {
                for (Event event : eventArr) {
                    this.signaledEvents.remove(event);
                }
            } finally {
                this.lock.unlock();
            }
        }

        public Set<Event> await(Event... eventArr) {
            return timedAwait(Long.MAX_VALUE, eventArr);
        }

        public Set<Event> timedAwait(long j, Event... eventArr) {
            HashSet hashSet;
            Collections.emptySet();
            HashSet hashSet2 = new HashSet(Arrays.asList(eventArr));
            long jElapsedRealtime = SystemClock.elapsedRealtime();
            boolean z = j == Long.MAX_VALUE;
            this.lock.lock();
            while (true) {
                try {
                    long jElapsedRealtime2 = SystemClock.elapsedRealtime() - jElapsedRealtime;
                    hashSet = new HashSet(hashSet2);
                    hashSet.retainAll(this.signaledEvents);
                    this.signaledEvents.removeAll(hashSet2);
                    if (hashSet.size() != 0 || (!z && jElapsedRealtime2 >= j)) {
                        break;
                    }
                    if (z) {
                        this.condition.awaitUninterruptibly();
                    } else {
                        try {
                            this.condition.await(j - jElapsedRealtime2, TimeUnit.MILLISECONDS);
                        } catch (InterruptedException unused) {
                        }
                    }
                } finally {
                    this.lock.unlock();
                }
            }
            return hashSet;
        }
    }
}
