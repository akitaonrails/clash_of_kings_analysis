package com.parse;

import com.facebook.internal.FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0;
import java.io.File;
import java.util.concurrent.atomic.AtomicReference;

/* JADX INFO: loaded from: classes5.dex */
class ParseCorePlugins {
    static final String FILENAME_CURRENT_CONFIG = "currentConfig";
    static final String FILENAME_CURRENT_INSTALLATION = "currentInstallation";
    static final String FILENAME_CURRENT_USER = "currentUser";
    private static final ParseCorePlugins INSTANCE = new ParseCorePlugins();
    static final String PIN_CURRENT_INSTALLATION = "_currentInstallation";
    static final String PIN_CURRENT_USER = "_currentUser";
    private AtomicReference<ParseObjectController> objectController = new AtomicReference<>();
    private AtomicReference<ParseUserController> userController = new AtomicReference<>();
    private AtomicReference<ParseSessionController> sessionController = new AtomicReference<>();
    private AtomicReference<ParseCurrentUserController> currentUserController = new AtomicReference<>();
    private AtomicReference<ParseCurrentInstallationController> currentInstallationController = new AtomicReference<>();
    private AtomicReference<ParseAuthenticationManager> authenticationController = new AtomicReference<>();
    private AtomicReference<ParseQueryController> queryController = new AtomicReference<>();
    private AtomicReference<ParseFileController> fileController = new AtomicReference<>();
    private AtomicReference<ParseAnalyticsController> analyticsController = new AtomicReference<>();
    private AtomicReference<ParseCloudCodeController> cloudCodeController = new AtomicReference<>();
    private AtomicReference<ParseConfigController> configController = new AtomicReference<>();
    private AtomicReference<ParsePushController> pushController = new AtomicReference<>();
    private AtomicReference<ParsePushChannelsController> pushChannelsController = new AtomicReference<>();
    private AtomicReference<ParseDefaultACLController> defaultACLController = new AtomicReference<>();
    private AtomicReference<LocalIdManager> localIdManager = new AtomicReference<>();

    public static ParseCorePlugins getInstance() {
        return INSTANCE;
    }

    private ParseCorePlugins() {
    }

    void reset() {
        this.objectController.set(null);
        this.userController.set(null);
        this.sessionController.set(null);
        this.currentUserController.set(null);
        this.currentInstallationController.set(null);
        this.authenticationController.set(null);
        this.queryController.set(null);
        this.fileController.set(null);
        this.analyticsController.set(null);
        this.cloudCodeController.set(null);
        this.configController.set(null);
        this.pushController.set(null);
        this.pushChannelsController.set(null);
        this.defaultACLController.set(null);
        this.localIdManager.set(null);
    }

    public ParseObjectController getObjectController() {
        if (this.objectController.get() == null) {
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.objectController, null, new NetworkObjectController(ParsePlugins.get().restClient()));
        }
        return this.objectController.get();
    }

    public void registerObjectController(ParseObjectController parseObjectController) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.objectController, null, parseObjectController)) {
            return;
        }
        throw new IllegalStateException("Another object controller was already registered: " + this.objectController.get());
    }

    public ParseUserController getUserController() {
        if (this.userController.get() == null) {
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.userController, null, new NetworkUserController(ParsePlugins.get().restClient()));
        }
        return this.userController.get();
    }

    public void registerUserController(ParseUserController parseUserController) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.userController, null, parseUserController)) {
            return;
        }
        throw new IllegalStateException("Another user controller was already registered: " + this.userController.get());
    }

    public ParseSessionController getSessionController() {
        if (this.sessionController.get() == null) {
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.sessionController, null, new NetworkSessionController(ParsePlugins.get().restClient()));
        }
        return this.sessionController.get();
    }

    public void registerSessionController(ParseSessionController parseSessionController) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.sessionController, null, parseSessionController)) {
            return;
        }
        throw new IllegalStateException("Another session controller was already registered: " + this.sessionController.get());
    }

    public ParseCurrentUserController getCurrentUserController() {
        if (this.currentUserController.get() == null) {
            ParseObjectStore fileObjectStore = new FileObjectStore(ParseUser.class, new File(Parse.getParseDir(), FILENAME_CURRENT_USER), ParseUserCurrentCoder.get());
            if (Parse.isLocalDatastoreEnabled()) {
                fileObjectStore = new OfflineObjectStore(ParseUser.class, PIN_CURRENT_USER, fileObjectStore);
            }
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.currentUserController, null, new CachedCurrentUserController(fileObjectStore));
        }
        return this.currentUserController.get();
    }

    public void registerCurrentUserController(ParseCurrentUserController parseCurrentUserController) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.currentUserController, null, parseCurrentUserController)) {
            return;
        }
        throw new IllegalStateException("Another currentUser controller was already registered: " + this.currentUserController.get());
    }

    public ParseQueryController getQueryController() {
        Object cacheQueryController;
        if (this.queryController.get() == null) {
            NetworkQueryController networkQueryController = new NetworkQueryController(ParsePlugins.get().restClient());
            if (Parse.isLocalDatastoreEnabled()) {
                cacheQueryController = new OfflineQueryController(Parse.getLocalDatastore(), networkQueryController);
            } else {
                cacheQueryController = new CacheQueryController(networkQueryController);
            }
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.queryController, null, cacheQueryController);
        }
        return this.queryController.get();
    }

    public void registerQueryController(ParseQueryController parseQueryController) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.queryController, null, parseQueryController)) {
            return;
        }
        throw new IllegalStateException("Another query controller was already registered: " + this.queryController.get());
    }

    public ParseFileController getFileController() {
        if (this.fileController.get() == null) {
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.fileController, null, new ParseFileController(ParsePlugins.get().restClient(), Parse.getParseCacheDir("files")));
        }
        return this.fileController.get();
    }

    public void registerFileController(ParseFileController parseFileController) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.fileController, null, parseFileController)) {
            return;
        }
        throw new IllegalStateException("Another file controller was already registered: " + this.fileController.get());
    }

    public ParseAnalyticsController getAnalyticsController() {
        if (this.analyticsController.get() == null) {
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.analyticsController, null, new ParseAnalyticsController(Parse.getEventuallyQueue()));
        }
        return this.analyticsController.get();
    }

    public void registerAnalyticsController(ParseAnalyticsController parseAnalyticsController) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.analyticsController, null, parseAnalyticsController)) {
            return;
        }
        throw new IllegalStateException("Another analytics controller was already registered: " + this.analyticsController.get());
    }

    public ParseCloudCodeController getCloudCodeController() {
        if (this.cloudCodeController.get() == null) {
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.cloudCodeController, null, new ParseCloudCodeController(ParsePlugins.get().restClient()));
        }
        return this.cloudCodeController.get();
    }

    public void registerCloudCodeController(ParseCloudCodeController parseCloudCodeController) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.cloudCodeController, null, parseCloudCodeController)) {
            return;
        }
        throw new IllegalStateException("Another cloud code controller was already registered: " + this.cloudCodeController.get());
    }

    public ParseConfigController getConfigController() {
        if (this.configController.get() == null) {
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.configController, null, new ParseConfigController(ParsePlugins.get().restClient(), new ParseCurrentConfigController(new File(ParsePlugins.get().getParseDir(), FILENAME_CURRENT_CONFIG))));
        }
        return this.configController.get();
    }

    public void registerConfigController(ParseConfigController parseConfigController) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.configController, null, parseConfigController)) {
            return;
        }
        throw new IllegalStateException("Another config controller was already registered: " + this.configController.get());
    }

    public ParsePushController getPushController() {
        if (this.pushController.get() == null) {
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.pushController, null, new ParsePushController(ParsePlugins.get().restClient()));
        }
        return this.pushController.get();
    }

    public void registerPushController(ParsePushController parsePushController) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.pushController, null, parsePushController)) {
            return;
        }
        throw new IllegalStateException("Another push controller was already registered: " + this.pushController.get());
    }

    public ParsePushChannelsController getPushChannelsController() {
        if (this.pushChannelsController.get() == null) {
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.pushChannelsController, null, new ParsePushChannelsController());
        }
        return this.pushChannelsController.get();
    }

    public void registerPushChannelsController(ParsePushChannelsController parsePushChannelsController) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.pushChannelsController, null, parsePushChannelsController)) {
            return;
        }
        throw new IllegalStateException("Another pushChannels controller was already registered: " + this.pushChannelsController.get());
    }

    public ParseCurrentInstallationController getCurrentInstallationController() {
        if (this.currentInstallationController.get() == null) {
            ParseObjectStore fileObjectStore = new FileObjectStore(ParseInstallation.class, new File(ParsePlugins.get().getParseDir(), FILENAME_CURRENT_INSTALLATION), ParseObjectCurrentCoder.get());
            if (Parse.isLocalDatastoreEnabled()) {
                fileObjectStore = new OfflineObjectStore(ParseInstallation.class, PIN_CURRENT_INSTALLATION, fileObjectStore);
            }
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.currentInstallationController, null, new CachedCurrentInstallationController(fileObjectStore, ParsePlugins.get().installationId()));
        }
        return this.currentInstallationController.get();
    }

    public void registerCurrentInstallationController(ParseCurrentInstallationController parseCurrentInstallationController) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.currentInstallationController, null, parseCurrentInstallationController)) {
            return;
        }
        throw new IllegalStateException("Another currentInstallation controller was already registered: " + this.currentInstallationController.get());
    }

    public ParseAuthenticationManager getAuthenticationManager() {
        if (this.authenticationController.get() == null) {
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.authenticationController, null, new ParseAuthenticationManager(getCurrentUserController()));
        }
        return this.authenticationController.get();
    }

    public void registerAuthenticationManager(ParseAuthenticationManager parseAuthenticationManager) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.authenticationController, null, parseAuthenticationManager)) {
            return;
        }
        throw new IllegalStateException("Another authentication manager was already registered: " + this.authenticationController.get());
    }

    public ParseDefaultACLController getDefaultACLController() {
        if (this.defaultACLController.get() == null) {
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.defaultACLController, null, new ParseDefaultACLController());
        }
        return this.defaultACLController.get();
    }

    public void registerDefaultACLController(ParseDefaultACLController parseDefaultACLController) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.defaultACLController, null, parseDefaultACLController)) {
            return;
        }
        throw new IllegalStateException("Another defaultACL controller was already registered: " + this.defaultACLController.get());
    }

    public LocalIdManager getLocalIdManager() {
        if (this.localIdManager.get() == null) {
            FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.localIdManager, null, new LocalIdManager(Parse.getParseDir()));
        }
        return this.localIdManager.get();
    }

    public void registerLocalIdManager(LocalIdManager localIdManager) {
        if (FetchedAppSettingsManager$$ExternalSyntheticBackportWithForwarding0.m(this.localIdManager, null, localIdManager)) {
            return;
        }
        throw new IllegalStateException("Another localId manager was already registered: " + this.localIdManager.get());
    }
}
