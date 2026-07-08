package com.parse;

import bolts.Continuation;
import bolts.Task;
import java.util.Collections;
import java.util.List;

/* JADX INFO: loaded from: classes5.dex */
class ParsePushChannelsController {
    private static final String TAG = "com.parse.ParsePushChannelsController";
    private static boolean loggedManifestError = false;

    ParsePushChannelsController() {
    }

    private static ParseCurrentInstallationController getCurrentInstallationController() {
        return ParseCorePlugins.getInstance().getCurrentInstallationController();
    }

    public Task<Void> subscribeInBackground(final String str) {
        checkManifestAndLogErrorIfNecessary();
        if (str == null) {
            throw new IllegalArgumentException("Can't subscribe to null channel.");
        }
        return getCurrentInstallationController().getAsync().onSuccessTask(new Continuation<ParseInstallation, Task<Void>>() { // from class: com.parse.ParsePushChannelsController.1
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<ParseInstallation> task) throws Exception {
                ParseInstallation result = task.getResult();
                List list = result.getList("channels");
                if (list == null || result.isDirty("channels") || !list.contains(str)) {
                    result.addUnique("channels", str);
                    return result.saveInBackground();
                }
                return Task.forResult(null);
            }
        });
    }

    public Task<Void> unsubscribeInBackground(final String str) {
        checkManifestAndLogErrorIfNecessary();
        if (str == null) {
            throw new IllegalArgumentException("Can't unsubscribe from null channel.");
        }
        return getCurrentInstallationController().getAsync().onSuccessTask(new Continuation<ParseInstallation, Task<Void>>() { // from class: com.parse.ParsePushChannelsController.2
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<ParseInstallation> task) throws Exception {
                ParseInstallation result = task.getResult();
                List list = result.getList("channels");
                if (list != null && list.contains(str)) {
                    result.removeAll("channels", Collections.singletonList(str));
                    return result.saveInBackground();
                }
                return Task.forResult(null);
            }
        });
    }

    private static void checkManifestAndLogErrorIfNecessary() {
        if (loggedManifestError || ManifestInfo.getPushType() != PushType.NONE) {
            return;
        }
        loggedManifestError = true;
        PLog.e(TAG, "Tried to subscribe or unsubscribe from a channel, but push is not enabled correctly. " + ManifestInfo.getNonePushTypeLogMessage());
    }
}
