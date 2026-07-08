package com.parse;

import android.content.Context;
import android.content.pm.ResolveInfo;
import android.os.Bundle;
import bolts.Continuation;
import bolts.Task;
import com.parse.ParsePlugins;
import com.parse.http.ParseNetworkInterceptor;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.RandomAccessFile;
import java.io.UnsupportedEncodingException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Set;
import java.util.concurrent.Executor;

/* JADX INFO: loaded from: classes5.dex */
public class Parse {
    public static final int LOG_LEVEL_DEBUG = 3;
    public static final int LOG_LEVEL_ERROR = 6;
    public static final int LOG_LEVEL_INFO = 4;
    public static final int LOG_LEVEL_NONE = Integer.MAX_VALUE;
    public static final int LOG_LEVEL_VERBOSE = 2;
    public static final int LOG_LEVEL_WARNING = 5;
    private static final String PARSE_APPLICATION_ID = "com.parse.APPLICATION_ID";
    private static final String PARSE_CLIENT_KEY = "com.parse.CLIENT_KEY";
    static ParseEventuallyQueue eventuallyQueue;
    private static List<ParseNetworkInterceptor> interceptors;
    private static boolean isLocalDatastoreEnabled;
    private static OfflineStore offlineStore;
    private static final Object MUTEX = new Object();
    private static final Object MUTEX_CALLBACKS = new Object();
    private static Set<ParseCallbacks> callbacks = new HashSet();

    interface ParseCallbacks {
        void onParseInitialized();
    }

    public static void enableLocalDatastore(Context context) {
        if (isInitialized()) {
            throw new IllegalStateException("`Parse#enableLocalDatastore(Context)` must be invoked before `Parse#initialize(Context)`");
        }
        isLocalDatastoreEnabled = true;
    }

    static void disableLocalDatastore() {
        setLocalDatastore(null);
        ParseCorePlugins.getInstance().reset();
    }

    static OfflineStore getLocalDatastore() {
        return offlineStore;
    }

    static void setLocalDatastore(OfflineStore offlineStore2) {
        isLocalDatastoreEnabled = offlineStore2 != null;
        offlineStore = offlineStore2;
    }

    static boolean isLocalDatastoreEnabled() {
        return isLocalDatastoreEnabled;
    }

    public static void initialize(Context context) {
        Bundle applicationMetadata = ManifestInfo.getApplicationMetadata(context.getApplicationContext());
        if (applicationMetadata != null) {
            String string = applicationMetadata.getString(PARSE_APPLICATION_ID);
            String string2 = applicationMetadata.getString(PARSE_CLIENT_KEY);
            if (string == null) {
                throw new RuntimeException("ApplicationId not defined. You must provide ApplicationId in AndroidManifest.xml.\n<meta-data\n    android:name=\"com.parse.APPLICATION_ID\"\n    android:value=\"<Your Application Id>\" />");
            }
            if (string2 == null) {
                throw new RuntimeException("ClientKey not defined. You must provide ClientKey in AndroidManifest.xml.\n<meta-data\n    android:name=\"com.parse.CLIENT_KEY\"\n    android:value=\"<Your Client Key>\" />");
            }
            initialize(context, string, string2);
            return;
        }
        throw new RuntimeException("Can't get Application Metadata");
    }

    /* JADX WARN: Type inference failed for: r1v1, types: [com.parse.Parse$1] */
    public static void initialize(Context context, String str, String str2) {
        ParsePlugins.Android.initialize(context, str, str2);
        Context applicationContext = context.getApplicationContext();
        ParseHttpClient.setKeepAlive(true);
        ParseHttpClient.setMaxConnections(20);
        if (interceptors != null) {
            initializeParseHttpClientsWithParseNetworkInterceptors();
        }
        ParseObject.registerParseSubclasses();
        if (isLocalDatastoreEnabled()) {
            offlineStore = new OfflineStore(context);
        } else {
            ParseKeyValueCache.initialize(context);
        }
        checkCacheApplicationId();
        new Thread("Parse.initialize Disk Check & Starting Command Cache") { // from class: com.parse.Parse.1
            @Override // java.lang.Thread, java.lang.Runnable
            public void run() {
                Parse.getEventuallyQueue();
            }
        }.start();
        ParseFieldOperations.registerDefaultDecoders();
        if (!allParsePushIntentReceiversInternal()) {
            throw new SecurityException("To prevent external tampering to your app's notifications, all receivers registered to handle the following actions must have their exported attributes set to false: com.parse.push.intent.RECEIVE, com.parse.push.intent.OPEN, com.parse.push.intent.DELETE");
        }
        GcmRegistrar.getInstance().registerAsync().continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.Parse.3
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                return ParseUser.getCurrentUserAsync().makeVoid();
            }
        }).continueWith((Continuation<TContinuationResult, TContinuationResult>) new Continuation<Void, Void>() { // from class: com.parse.Parse.2
            @Override // bolts.Continuation
            public Void then(Task<Void> task) throws Exception {
                ParseConfig.getCurrentConfig();
                return null;
            }
        }, (Executor) Task.BACKGROUND_EXECUTOR);
        if (ManifestInfo.getPushType() == PushType.PPNS) {
            PushService.startServiceIfRequired(applicationContext);
        }
        dispatchOnParseInitialized();
        synchronized (MUTEX_CALLBACKS) {
            callbacks = null;
        }
    }

    static void destroy() {
        ParseEventuallyQueue parseEventuallyQueue;
        synchronized (MUTEX) {
            parseEventuallyQueue = eventuallyQueue;
            eventuallyQueue = null;
        }
        if (parseEventuallyQueue != null) {
            parseEventuallyQueue.onDestroy();
        }
        ParseCorePlugins.getInstance().reset();
        ParsePlugins.reset();
    }

    static boolean isInitialized() {
        return ParsePlugins.get() != null;
    }

    static Context getApplicationContext() {
        checkContext();
        return ParsePlugins.Android.get().applicationContext();
    }

    private static boolean allParsePushIntentReceiversInternal() {
        Iterator<ResolveInfo> it = ManifestInfo.getIntentReceivers(ParsePushBroadcastReceiver.ACTION_PUSH_RECEIVE, ParsePushBroadcastReceiver.ACTION_PUSH_DELETE, ParsePushBroadcastReceiver.ACTION_PUSH_OPEN).iterator();
        while (it.hasNext()) {
            if (it.next().activityInfo.exported) {
                return false;
            }
        }
        return true;
    }

    @Deprecated
    static File getParseDir() {
        return ParsePlugins.get().getParseDir();
    }

    static File getParseCacheDir() {
        return ParsePlugins.get().getCacheDir();
    }

    static File getParseCacheDir(String str) {
        File file;
        synchronized (MUTEX) {
            file = new File(getParseCacheDir(), str);
            if (!file.exists()) {
                file.mkdirs();
            }
        }
        return file;
    }

    static File getParseFilesDir() {
        return ParsePlugins.get().getFilesDir();
    }

    static File getParseFilesDir(String str) {
        File file;
        synchronized (MUTEX) {
            file = new File(getParseFilesDir(), str);
            if (!file.exists()) {
                file.mkdirs();
            }
        }
        return file;
    }

    static void checkCacheApplicationId() {
        boolean zEquals;
        synchronized (MUTEX) {
            String strApplicationId = ParsePlugins.get().applicationId();
            if (strApplicationId != null) {
                File parseCacheDir = getParseCacheDir();
                File file = new File(parseCacheDir, "applicationId");
                if (file.exists()) {
                    try {
                        RandomAccessFile randomAccessFile = new RandomAccessFile(file, "r");
                        byte[] bArr = new byte[(int) randomAccessFile.length()];
                        randomAccessFile.readFully(bArr);
                        randomAccessFile.close();
                        zEquals = new String(bArr, "UTF-8").equals(strApplicationId);
                    } catch (FileNotFoundException | IOException unused) {
                        zEquals = false;
                    }
                    if (!zEquals) {
                        try {
                            ParseFileUtils.deleteDirectory(parseCacheDir);
                        } catch (IOException unused2) {
                        }
                    }
                }
                try {
                    FileOutputStream fileOutputStream = new FileOutputStream(new File(parseCacheDir, "applicationId"));
                    fileOutputStream.write(strApplicationId.getBytes("UTF-8"));
                    fileOutputStream.close();
                } catch (FileNotFoundException | UnsupportedEncodingException | IOException unused3) {
                }
            }
        }
    }

    static ParseEventuallyQueue getEventuallyQueue() {
        ParseEventuallyQueue parseEventuallyQueue;
        Context contextApplicationContext = ParsePlugins.Android.get().applicationContext();
        synchronized (MUTEX) {
            boolean zIsLocalDatastoreEnabled = isLocalDatastoreEnabled();
            ParseEventuallyQueue parseEventuallyQueue2 = eventuallyQueue;
            if (parseEventuallyQueue2 == null || ((zIsLocalDatastoreEnabled && (parseEventuallyQueue2 instanceof ParseCommandCache)) || (!zIsLocalDatastoreEnabled && (parseEventuallyQueue2 instanceof ParsePinningEventuallyQueue)))) {
                checkContext();
                ParseHttpClient parseHttpClientRestClient = ParsePlugins.get().restClient();
                eventuallyQueue = zIsLocalDatastoreEnabled ? new ParsePinningEventuallyQueue(contextApplicationContext, parseHttpClientRestClient) : new ParseCommandCache(contextApplicationContext, parseHttpClientRestClient);
                if (zIsLocalDatastoreEnabled && ParseCommandCache.getPendingCount() > 0) {
                    new ParseCommandCache(contextApplicationContext, parseHttpClientRestClient);
                }
            }
            parseEventuallyQueue = eventuallyQueue;
        }
        return parseEventuallyQueue;
    }

    static void checkInit() {
        if (ParsePlugins.get() == null) {
            throw new RuntimeException("You must call Parse.initialize(Context) before using the Parse library.");
        }
        if (ParsePlugins.get().applicationId() == null) {
            throw new RuntimeException("applicationId is null. You must call Parse.initialize(Context) before using the Parse library.");
        }
        if (ParsePlugins.get().clientKey() == null) {
            throw new RuntimeException("clientKey is null. You must call Parse.initialize(Context) before using the Parse library.");
        }
    }

    static void checkContext() {
        if (ParsePlugins.Android.get().applicationContext() == null) {
            throw new RuntimeException("applicationContext is null. You must call Parse.initialize(Context) before using the Parse library.");
        }
    }

    static boolean hasPermission(String str) {
        return getApplicationContext().checkCallingOrSelfPermission(str) == 0;
    }

    static void requirePermission(String str) {
        if (hasPermission(str)) {
            return;
        }
        throw new IllegalStateException("To use this functionality, add this to your AndroidManifest.xml:\n<uses-permission android:name=\"" + str + "\" />");
    }

    static void registerParseCallbacks(ParseCallbacks parseCallbacks) {
        if (isInitialized()) {
            throw new IllegalStateException("You must register callbacks before Parse.initialize(Context)");
        }
        synchronized (MUTEX_CALLBACKS) {
            Set<ParseCallbacks> set = callbacks;
            if (set == null) {
                return;
            }
            set.add(parseCallbacks);
        }
    }

    static void unregisterParseCallbacks(ParseCallbacks parseCallbacks) {
        synchronized (MUTEX_CALLBACKS) {
            Set<ParseCallbacks> set = callbacks;
            if (set == null) {
                return;
            }
            set.remove(parseCallbacks);
        }
    }

    private static void dispatchOnParseInitialized() {
        ParseCallbacks[] parseCallbacksArrCollectParseCallbacks = collectParseCallbacks();
        if (parseCallbacksArrCollectParseCallbacks != null) {
            for (ParseCallbacks parseCallbacks : parseCallbacksArrCollectParseCallbacks) {
                parseCallbacks.onParseInitialized();
            }
        }
    }

    private static ParseCallbacks[] collectParseCallbacks() {
        synchronized (MUTEX_CALLBACKS) {
            Set<ParseCallbacks> set = callbacks;
            if (set == null) {
                return null;
            }
            ParseCallbacks[] parseCallbacksArr = new ParseCallbacks[set.size()];
            if (callbacks.size() > 0) {
                parseCallbacksArr = (ParseCallbacks[]) callbacks.toArray(parseCallbacksArr);
            }
            return parseCallbacksArr;
        }
    }

    public static void setLogLevel(int i) {
        PLog.setLogLevel(i);
    }

    public static int getLogLevel() {
        return PLog.getLogLevel();
    }

    private Parse() {
        throw new AssertionError();
    }

    private static void initializeParseHttpClientsWithParseNetworkInterceptors() {
        if (interceptors == null) {
            return;
        }
        ArrayList<ParseHttpClient> arrayList = new ArrayList();
        arrayList.add(ParsePlugins.get().restClient());
        arrayList.add(ParseCorePlugins.getInstance().getFileController().awsClient());
        for (ParseHttpClient parseHttpClient : arrayList) {
            parseHttpClient.addInternalInterceptor(new ParseDecompressInterceptor());
            Iterator<ParseNetworkInterceptor> it = interceptors.iterator();
            while (it.hasNext()) {
                parseHttpClient.addExternalInterceptor(it.next());
            }
        }
        interceptors = null;
    }

    public static void addParseNetworkInterceptor(ParseNetworkInterceptor parseNetworkInterceptor) {
        if (isInitialized()) {
            throw new IllegalStateException("`Parse#addParseNetworkInterceptor(ParseNetworkInterceptor)` must be invoked before `Parse#initialize(Context)`");
        }
        if (interceptors == null) {
            interceptors = new ArrayList();
        }
        interceptors.add(parseNetworkInterceptor);
    }

    public static void removeParseNetworkInterceptor(ParseNetworkInterceptor parseNetworkInterceptor) {
        if (isInitialized()) {
            throw new IllegalStateException("`Parse#addParseNetworkInterceptor(ParseNetworkInterceptor)` must be invoked before `Parse#initialize(Context)`");
        }
        List<ParseNetworkInterceptor> list = interceptors;
        if (list == null) {
            return;
        }
        list.remove(parseNetworkInterceptor);
    }

    static String externalVersionName() {
        return "a1.11.0";
    }
}
