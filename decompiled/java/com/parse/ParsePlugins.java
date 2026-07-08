package com.parse;

import android.content.Context;
import android.content.pm.PackageManager;
import android.net.SSLSessionCache;
import android.os.Build;
import com.parse.http.ParseHttpRequest;
import com.parse.http.ParseHttpResponse;
import com.parse.http.ParseNetworkInterceptor;
import java.io.File;
import java.io.IOException;

/* JADX INFO: loaded from: classes5.dex */
class ParsePlugins {
    private static final String INSTALLATION_ID_LOCATION = "installationId";
    private static final Object LOCK = new Object();
    private static ParsePlugins instance;
    private final String applicationId;
    File cacheDir;
    private final String clientKey;
    File filesDir;
    private InstallationId installationId;
    final Object lock;
    File parseDir;
    private ParseHttpClient restClient;

    static void initialize(String str, String str2) {
        set(new ParsePlugins(str, str2));
    }

    static void set(ParsePlugins parsePlugins) {
        synchronized (LOCK) {
            if (instance != null) {
                throw new IllegalStateException("ParsePlugins is already initialized");
            }
            instance = parsePlugins;
        }
    }

    static ParsePlugins get() {
        ParsePlugins parsePlugins;
        synchronized (LOCK) {
            parsePlugins = instance;
        }
        return parsePlugins;
    }

    static void reset() {
        synchronized (LOCK) {
            instance = null;
        }
    }

    private ParsePlugins(String str, String str2) {
        this.lock = new Object();
        this.applicationId = str;
        this.clientKey = str2;
    }

    String applicationId() {
        return this.applicationId;
    }

    String clientKey() {
        return this.clientKey;
    }

    ParseHttpClient newHttpClient() {
        return ParseHttpClient.createClient(10000, null);
    }

    ParseHttpClient restClient() {
        ParseHttpClient parseHttpClient;
        synchronized (this.lock) {
            if (this.restClient == null) {
                ParseHttpClient parseHttpClientNewHttpClient = newHttpClient();
                this.restClient = parseHttpClientNewHttpClient;
                parseHttpClientNewHttpClient.addInternalInterceptor(new ParseNetworkInterceptor() { // from class: com.parse.ParsePlugins.1
                    @Override // com.parse.http.ParseNetworkInterceptor
                    public ParseHttpResponse intercept(ParseNetworkInterceptor.Chain chain) throws IOException {
                        ParseHttpRequest request = chain.getRequest();
                        ParseHttpRequest.Builder builderAddHeader = new ParseHttpRequest.Builder(request).addHeader("X-Parse-Application-Id", ParsePlugins.this.applicationId).addHeader("X-Parse-Client-Key", ParsePlugins.this.clientKey).addHeader("X-Parse-Client-Version", Parse.externalVersionName()).addHeader("X-Parse-App-Build-Version", String.valueOf(ManifestInfo.getVersionCode())).addHeader("X-Parse-App-Display-Version", ManifestInfo.getVersionName()).addHeader("X-Parse-OS-Version", Build.VERSION.RELEASE).addHeader("User-Agent", ParsePlugins.this.userAgent());
                        if (request.getHeader("X-Parse-Installation-Id") == null) {
                            builderAddHeader.addHeader("X-Parse-Installation-Id", ParsePlugins.this.installationId().get());
                        }
                        return chain.proceed(builderAddHeader.build());
                    }
                });
            }
            parseHttpClient = this.restClient;
        }
        return parseHttpClient;
    }

    String userAgent() {
        return "Parse Java SDK";
    }

    InstallationId installationId() {
        InstallationId installationId;
        synchronized (this.lock) {
            if (this.installationId == null) {
                this.installationId = new InstallationId(new File(getParseDir(), INSTALLATION_ID_LOCATION));
            }
            installationId = this.installationId;
        }
        return installationId;
    }

    @Deprecated
    File getParseDir() {
        throw new IllegalStateException("Stub");
    }

    File getCacheDir() {
        throw new IllegalStateException("Stub");
    }

    File getFilesDir() {
        throw new IllegalStateException("Stub");
    }

    static class Android extends ParsePlugins {
        private final Context applicationContext;

        static void initialize(Context context, String str, String str2) {
            ParsePlugins.set(new Android(context, str, str2));
        }

        static Android get() {
            return (Android) ParsePlugins.get();
        }

        private Android(Context context, String str, String str2) {
            super(str, str2);
            this.applicationContext = context.getApplicationContext();
        }

        Context applicationContext() {
            return this.applicationContext;
        }

        @Override // com.parse.ParsePlugins
        public ParseHttpClient newHttpClient() {
            return ParseHttpClient.createClient(10000, new SSLSessionCache(this.applicationContext));
        }

        @Override // com.parse.ParsePlugins
        String userAgent() {
            String str;
            try {
                String packageName = this.applicationContext.getPackageName();
                str = packageName + "/" + this.applicationContext.getPackageManager().getPackageInfo(packageName, 0).versionCode;
            } catch (PackageManager.NameNotFoundException unused) {
                str = "unknown";
            }
            return "Parse Android SDK 1.11.0 (" + str + ") API Level " + Build.VERSION.SDK_INT;
        }

        @Override // com.parse.ParsePlugins
        File getParseDir() {
            File fileCreateFileDir;
            synchronized (this.lock) {
                if (this.parseDir == null) {
                    this.parseDir = this.applicationContext.getDir("Parse", 0);
                }
                fileCreateFileDir = ParsePlugins.createFileDir(this.parseDir);
            }
            return fileCreateFileDir;
        }

        @Override // com.parse.ParsePlugins
        File getCacheDir() {
            File fileCreateFileDir;
            synchronized (this.lock) {
                if (this.cacheDir == null) {
                    this.cacheDir = new File(this.applicationContext.getCacheDir(), "com.parse");
                }
                fileCreateFileDir = ParsePlugins.createFileDir(this.cacheDir);
            }
            return fileCreateFileDir;
        }

        @Override // com.parse.ParsePlugins
        File getFilesDir() {
            File fileCreateFileDir;
            synchronized (this.lock) {
                if (this.filesDir == null) {
                    this.filesDir = new File(this.applicationContext.getFilesDir(), "com.parse");
                }
                fileCreateFileDir = ParsePlugins.createFileDir(this.filesDir);
            }
            return fileCreateFileDir;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static File createFileDir(File file) {
        if (!file.exists()) {
            file.mkdirs();
        }
        return file;
    }
}
