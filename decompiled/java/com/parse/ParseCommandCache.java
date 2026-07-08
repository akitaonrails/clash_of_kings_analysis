package com.parse;

import android.content.Context;
import android.content.Intent;
import bolts.Capture;
import bolts.Continuation;
import bolts.Task;
import com.parse.ConnectivityNotifier;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.io.UnsupportedEncodingException;
import java.util.Arrays;
import java.util.HashMap;
import java.util.concurrent.Callable;
import java.util.concurrent.Executor;
import java.util.logging.Level;
import java.util.logging.Logger;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class ParseCommandCache extends ParseEventuallyQueue {
    private static final String TAG = "com.parse.ParseCommandCache";
    private static int filenameCounter;
    private static final Object lock = new Object();
    private File cachePath;
    private final ParseHttpClient httpClient;
    private Logger log;
    ConnectivityNotifier notifier;
    private boolean running;
    private final Object runningLock;
    private boolean shouldStop;
    private boolean unprocessedCommandsExist;
    private int timeoutMaxRetries = 5;
    private double timeoutRetryWaitSeconds = 600.0d;
    private int maxCacheSizeBytes = 10485760;
    private HashMap<File, Task<JSONObject>.TaskCompletionSource> pendingTasks = new HashMap<>();
    ConnectivityNotifier.ConnectivityListener listener = new ConnectivityNotifier.ConnectivityListener() { // from class: com.parse.ParseCommandCache.1
        @Override // com.parse.ConnectivityNotifier.ConnectivityListener
        public void networkConnectivityStatusChanged(Context context, Intent intent) {
            final boolean booleanExtra = intent.getBooleanExtra("noConnectivity", false);
            final boolean zIsConnected = ConnectivityNotifier.isConnected(context);
            Task.call(new Callable<Void>() { // from class: com.parse.ParseCommandCache.1.1
                @Override // java.util.concurrent.Callable
                public Void call() throws Exception {
                    if (booleanExtra) {
                        ParseCommandCache.this.setConnected(false);
                        return null;
                    }
                    ParseCommandCache.this.setConnected(zIsConnected);
                    return null;
                }
            }, ParseExecutors.io());
        }
    };

    private static File getCacheDir() {
        File file = new File(Parse.getParseDir(), "CommandCache");
        file.mkdirs();
        return file;
    }

    public static int getPendingCount() {
        int length;
        synchronized (lock) {
            String[] list = getCacheDir().list();
            length = list == null ? 0 : list.length;
        }
        return length;
    }

    public ParseCommandCache(Context context, ParseHttpClient parseHttpClient) {
        setConnected(false);
        this.shouldStop = false;
        this.running = false;
        this.runningLock = new Object();
        this.httpClient = parseHttpClient;
        this.log = Logger.getLogger(TAG);
        this.cachePath = getCacheDir();
        if (Parse.hasPermission("android.permission.ACCESS_NETWORK_STATE")) {
            setConnected(ConnectivityNotifier.isConnected(context));
            ConnectivityNotifier notifier = ConnectivityNotifier.getNotifier(context);
            this.notifier = notifier;
            notifier.addListener(this.listener);
            resume();
        }
    }

    @Override // com.parse.ParseEventuallyQueue
    public void onDestroy() {
        this.notifier.removeListener(this.listener);
    }

    public void setTimeoutMaxRetries(int i) {
        synchronized (lock) {
            this.timeoutMaxRetries = i;
        }
    }

    @Override // com.parse.ParseEventuallyQueue
    public void setTimeoutRetryWaitSeconds(double d) {
        synchronized (lock) {
            this.timeoutRetryWaitSeconds = d;
        }
    }

    @Override // com.parse.ParseEventuallyQueue
    public void setMaxCacheSizeBytes(int i) {
        synchronized (lock) {
            this.maxCacheSizeBytes = i;
        }
    }

    /* JADX WARN: Type inference failed for: r1v2, types: [com.parse.ParseCommandCache$2] */
    @Override // com.parse.ParseEventuallyQueue
    public void resume() {
        synchronized (this.runningLock) {
            if (!this.running) {
                new Thread("ParseCommandCache.runLoop()") { // from class: com.parse.ParseCommandCache.2
                    @Override // java.lang.Thread, java.lang.Runnable
                    public void run() {
                        ParseCommandCache.this.runLoop();
                    }
                }.start();
                try {
                    this.runningLock.wait();
                } catch (InterruptedException unused) {
                    Object obj = lock;
                    synchronized (obj) {
                        this.shouldStop = true;
                        obj.notifyAll();
                    }
                }
            }
        }
    }

    @Override // com.parse.ParseEventuallyQueue
    public void pause() {
        synchronized (this.runningLock) {
            if (this.running) {
                Object obj = lock;
                synchronized (obj) {
                    this.shouldStop = true;
                    obj.notifyAll();
                }
            }
            while (this.running) {
                try {
                    this.runningLock.wait();
                } catch (InterruptedException unused) {
                }
            }
        }
    }

    private void removeFile(File file) {
        synchronized (lock) {
            this.pendingTasks.remove(file);
            try {
                commandFromJSON(ParseFileUtils.readFileToJSONObject(file)).releaseLocalIds();
            } catch (Exception unused) {
            }
            ParseFileUtils.deleteQuietly(file);
        }
    }

    @Override // com.parse.ParseEventuallyQueue
    void simulateReboot() {
        synchronized (lock) {
            this.pendingTasks.clear();
        }
    }

    @Override // com.parse.ParseEventuallyQueue
    void fakeObjectUpdate() {
        notifyTestHelper(3);
        notifyTestHelper(1);
        notifyTestHelper(5);
    }

    @Override // com.parse.ParseEventuallyQueue
    public Task<JSONObject> enqueueEventuallyAsync(ParseRESTCommand parseRESTCommand, ParseObject parseObject) {
        return enqueueEventuallyAsync(parseRESTCommand, false, parseObject);
    }

    private Task<JSONObject> enqueueEventuallyAsync(ParseRESTCommand parseRESTCommand, boolean z, ParseObject parseObject) {
        Object obj;
        Parse.requirePermission("android.permission.ACCESS_NETWORK_STATE");
        Task<JSONObject>.TaskCompletionSource taskCompletionSourceCreate = Task.create();
        if (parseObject != null) {
            try {
                if (parseObject.getObjectId() == null) {
                    parseRESTCommand.setLocalId(parseObject.getOrCreateLocalId());
                }
            } catch (UnsupportedEncodingException e) {
                if (5 >= Parse.getLogLevel()) {
                    this.log.log(Level.WARNING, "UTF-8 isn't supported.  This shouldn't happen.", (Throwable) e);
                }
                notifyTestHelper(4);
                return Task.forResult(null);
            }
        }
        byte[] bytes = parseRESTCommand.toJSONObject().toString().getBytes("UTF-8");
        if (bytes.length > this.maxCacheSizeBytes) {
            if (5 >= Parse.getLogLevel()) {
                this.log.warning("Unable to save command for later because it's too big.");
            }
            notifyTestHelper(4);
            return Task.forResult(null);
        }
        synchronized (lock) {
            try {
                try {
                    String[] list = this.cachePath.list();
                    if (list != null) {
                        Arrays.sort(list);
                        int length = 0;
                        for (String str : list) {
                            length += (int) new File(this.cachePath, str).length();
                        }
                        int length2 = length + bytes.length;
                        if (length2 > this.maxCacheSizeBytes) {
                            if (z) {
                                if (5 >= Parse.getLogLevel()) {
                                    this.log.warning("Unable to save command for later because storage is full.");
                                }
                                return Task.forResult(null);
                            }
                            if (5 >= Parse.getLogLevel()) {
                                this.log.warning("Deleting old commands to make room in command cache.");
                            }
                            for (int i = 0; length2 > this.maxCacheSizeBytes && i < list.length; i++) {
                                File file = new File(this.cachePath, list[i]);
                                length2 -= (int) file.length();
                                removeFile(file);
                            }
                        }
                    }
                    String hexString = Long.toHexString(System.currentTimeMillis());
                    if (hexString.length() < 16) {
                        char[] cArr = new char[16 - hexString.length()];
                        Arrays.fill(cArr, '0');
                        hexString = new String(cArr) + hexString;
                    }
                    int i2 = filenameCounter;
                    filenameCounter = i2 + 1;
                    String hexString2 = Integer.toHexString(i2);
                    if (hexString2.length() < 8) {
                        char[] cArr2 = new char[8 - hexString2.length()];
                        Arrays.fill(cArr2, '0');
                        hexString2 = new String(cArr2) + hexString2;
                    }
                    File fileCreateTempFile = File.createTempFile("CachedCommand_" + hexString + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + hexString2 + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR, "", this.cachePath);
                    this.pendingTasks.put(fileCreateTempFile, taskCompletionSourceCreate);
                    parseRESTCommand.retainLocalIds();
                    ParseFileUtils.writeByteArrayToFile(fileCreateTempFile, bytes);
                    notifyTestHelper(3);
                    this.unprocessedCommandsExist = true;
                    obj = lock;
                } catch (IOException e2) {
                    if (5 >= Parse.getLogLevel()) {
                        this.log.log(Level.WARNING, "Unable to save command for later.", (Throwable) e2);
                    }
                    obj = lock;
                }
                obj.notifyAll();
                return taskCompletionSourceCreate.getTask();
            } finally {
                lock.notifyAll();
            }
        }
    }

    @Override // com.parse.ParseEventuallyQueue
    public int pendingCount() {
        return getPendingCount();
    }

    @Override // com.parse.ParseEventuallyQueue
    public void clear() {
        synchronized (lock) {
            File[] fileArrListFiles = this.cachePath.listFiles();
            if (fileArrListFiles == null) {
                return;
            }
            for (File file : fileArrListFiles) {
                removeFile(file);
            }
            this.pendingTasks.clear();
        }
    }

    @Override // com.parse.ParseEventuallyQueue
    public void setConnected(boolean z) {
        Object obj = lock;
        synchronized (obj) {
            if (isConnected() != z && z) {
                obj.notifyAll();
            }
            super.setConnected(z);
        }
    }

    private <T> T waitForTaskWithoutLock(Task<T> task) throws ParseException {
        T t;
        synchronized (lock) {
            final Capture capture = new Capture(false);
            task.continueWith((Continuation<T, TContinuationResult>) new Continuation<T, Void>() { // from class: com.parse.ParseCommandCache.3
                @Override // bolts.Continuation
                public Void then(Task<T> task2) throws Exception {
                    capture.set(true);
                    synchronized (ParseCommandCache.lock) {
                        ParseCommandCache.lock.notifyAll();
                    }
                    return null;
                }
            }, (Executor) Task.BACKGROUND_EXECUTOR);
            while (!((Boolean) capture.get()).booleanValue()) {
                try {
                    lock.wait();
                } catch (InterruptedException unused) {
                    this.shouldStop = true;
                }
            }
            t = (T) ParseTaskUtils.wait(task);
        }
        return t;
    }

    private void maybeRunAllCommandsNow(int i) {
        String[] strArr;
        Task taskForResult;
        synchronized (lock) {
            boolean z = false;
            this.unprocessedCommandsExist = false;
            if (isConnected()) {
                String[] list = this.cachePath.list();
                if (list != null && list.length != 0) {
                    Arrays.sort(list);
                    int length = list.length;
                    int i2 = 0;
                    while (i2 < length) {
                        File file = new File(this.cachePath, list[i2]);
                        try {
                            try {
                                JSONObject fileToJSONObject = ParseFileUtils.readFileToJSONObject(file);
                                final Task<JSONObject>.TaskCompletionSource taskCompletionSource = this.pendingTasks.containsKey(file) ? this.pendingTasks.get(file) : null;
                                try {
                                    final ParseRESTCommand parseRESTCommandCommandFromJSON = commandFromJSON(fileToJSONObject);
                                    boolean z2 = true;
                                    if (parseRESTCommandCommandFromJSON == null) {
                                        try {
                                            taskForResult = Task.forResult(null);
                                            if (taskCompletionSource != null) {
                                                taskCompletionSource.setResult(null);
                                            }
                                            notifyTestHelper(8);
                                        } catch (ParseException e) {
                                            if (e.getCode() != 100) {
                                                strArr = list;
                                                if (6 >= Parse.getLogLevel()) {
                                                    this.log.log(Level.SEVERE, "Failed to run command.", (Throwable) e);
                                                }
                                                removeFile(file);
                                                notifyTestHelper(2, e);
                                            } else if (i > 0) {
                                                if (4 >= Parse.getLogLevel()) {
                                                    this.log.info("Network timeout in command cache. Waiting for " + this.timeoutRetryWaitSeconds + " seconds and then retrying " + i + " times.");
                                                }
                                                long jCurrentTimeMillis = System.currentTimeMillis();
                                                long j = ((long) (this.timeoutRetryWaitSeconds * 1000.0d)) + jCurrentTimeMillis;
                                                while (jCurrentTimeMillis < j) {
                                                    if (!isConnected() || this.shouldStop) {
                                                        if (4 >= Parse.getLogLevel()) {
                                                            this.log.info("Aborting wait because runEventually thread should stop.");
                                                        }
                                                        return;
                                                    }
                                                    try {
                                                        lock.wait(j - jCurrentTimeMillis);
                                                    } catch (InterruptedException unused) {
                                                        this.shouldStop = z2;
                                                    }
                                                    jCurrentTimeMillis = System.currentTimeMillis();
                                                    String[] strArr2 = list;
                                                    double d = this.timeoutRetryWaitSeconds;
                                                    if (jCurrentTimeMillis < j - ((long) (d * 1000.0d))) {
                                                        jCurrentTimeMillis = j - ((long) (d * 1000.0d));
                                                    }
                                                    list = strArr2;
                                                    z2 = true;
                                                }
                                                strArr = list;
                                                maybeRunAllCommandsNow(i - 1);
                                                z = false;
                                            } else {
                                                strArr = list;
                                                setConnected(z);
                                                notifyTestHelper(7);
                                            }
                                        }
                                    } else {
                                        taskForResult = parseRESTCommandCommandFromJSON.executeAsync(this.httpClient).continueWithTask(new Continuation<JSONObject, Task<JSONObject>>() { // from class: com.parse.ParseCommandCache.4
                                            /* JADX WARN: Can't rename method to resolve collision */
                                            @Override // bolts.Continuation
                                            public Task<JSONObject> then(Task<JSONObject> task) throws Exception {
                                                String strOptString;
                                                Task.TaskCompletionSource taskCompletionSource2;
                                                String localId = parseRESTCommandCommandFromJSON.getLocalId();
                                                Exception error = task.getError();
                                                if (error != null) {
                                                    if ((!(error instanceof ParseException) || ((ParseException) error).getCode() != 100) && (taskCompletionSource2 = taskCompletionSource) != null) {
                                                        taskCompletionSource2.setError(error);
                                                    }
                                                    return task;
                                                }
                                                JSONObject result = task.getResult();
                                                Task.TaskCompletionSource taskCompletionSource3 = taskCompletionSource;
                                                if (taskCompletionSource3 != null) {
                                                    taskCompletionSource3.setResult(result);
                                                } else if (localId != null && (strOptString = result.optString("objectId", null)) != null) {
                                                    ParseCorePlugins.getInstance().getLocalIdManager().setObjectId(localId, strOptString);
                                                }
                                                return task;
                                            }
                                        });
                                    }
                                    waitForTaskWithoutLock(taskForResult);
                                    if (taskCompletionSource != null) {
                                        waitForTaskWithoutLock(taskCompletionSource.getTask());
                                    }
                                    removeFile(file);
                                    notifyTestHelper(1);
                                    strArr = list;
                                } catch (JSONException e2) {
                                    strArr = list;
                                    if (6 >= Parse.getLogLevel()) {
                                        this.log.log(Level.SEVERE, "Unable to create ParseCommand from JSON.", (Throwable) e2);
                                    }
                                    removeFile(file);
                                }
                            } catch (JSONException e3) {
                                strArr = list;
                                if (6 >= Parse.getLogLevel()) {
                                    this.log.log(Level.SEVERE, "Error parsing JSON found in cache.", (Throwable) e3);
                                }
                                removeFile(file);
                            }
                        } catch (FileNotFoundException e4) {
                            strArr = list;
                            if (6 >= Parse.getLogLevel()) {
                                this.log.log(Level.SEVERE, "File disappeared from cache while being read.", (Throwable) e4);
                            }
                        } catch (IOException e5) {
                            strArr = list;
                            if (6 >= Parse.getLogLevel()) {
                                this.log.log(Level.SEVERE, "Unable to read contents of file in cache.", (Throwable) e5);
                            }
                            removeFile(file);
                        }
                        i2++;
                        list = strArr;
                    }
                }
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void runLoop() {
        boolean z;
        boolean z2;
        if (4 >= Parse.getLogLevel()) {
            this.log.info("Parse command cache has started processing queued commands.");
        }
        synchronized (this.runningLock) {
            if (this.running) {
                return;
            }
            this.running = true;
            this.runningLock.notifyAll();
            synchronized (lock) {
                z = (this.shouldStop || Thread.interrupted()) ? false : true;
            }
            while (z) {
                Object obj = lock;
                synchronized (obj) {
                    try {
                        try {
                            maybeRunAllCommandsNow(this.timeoutMaxRetries);
                            if (!this.shouldStop) {
                                try {
                                    if (!this.unprocessedCommandsExist) {
                                        obj.wait();
                                    }
                                } catch (InterruptedException unused) {
                                    this.shouldStop = true;
                                }
                            }
                        } catch (Exception e) {
                            if (6 >= Parse.getLogLevel()) {
                                this.log.log(Level.SEVERE, "saveEventually thread had an error.", (Throwable) e);
                            }
                        }
                        z2 = !this.shouldStop;
                    } finally {
                    }
                }
                z = z2;
            }
            synchronized (this.runningLock) {
                this.running = false;
                this.runningLock.notifyAll();
            }
            if (4 >= Parse.getLogLevel()) {
                this.log.info("saveEventually thread has stopped processing commands.");
            }
        }
    }
}
