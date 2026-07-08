package com.parse;

import android.text.TextUtils;
import bolts.Continuation;
import bolts.Task;
import com.parse.ParseObject;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.TimeZone;
import org.apache.commons.lang3.time.TimeZones;

/* JADX INFO: loaded from: classes5.dex */
@ParseClassName("_Installation")
public class ParseInstallation extends ParseObject {
    static final String KEY_CHANNELS = "channels";
    private static final String TAG = "com.parse.ParseInstallation";
    private static final String KEY_DEVICE_TYPE = "deviceType";
    private static final String KEY_INSTALLATION_ID = "installationId";
    private static final String KEY_DEVICE_TOKEN = "deviceToken";
    private static final String KEY_PUSH_TYPE = "pushType";
    private static final String KEY_TIME_ZONE = "timeZone";
    private static final String KEY_LOCALE = "localeIdentifier";
    private static final String KEY_APP_VERSION = "appVersion";
    private static final String KEY_APP_NAME = "appName";
    private static final String KEY_PARSE_VERSION = "parseVersion";
    private static final String KEY_APP_IDENTIFIER = "appIdentifier";
    private static final List<String> READ_ONLY_FIELDS = Collections.unmodifiableList(Arrays.asList(KEY_DEVICE_TYPE, KEY_INSTALLATION_ID, KEY_DEVICE_TOKEN, KEY_PUSH_TYPE, KEY_TIME_ZONE, KEY_LOCALE, KEY_APP_VERSION, KEY_APP_NAME, KEY_PARSE_VERSION, KEY_APP_IDENTIFIER));

    @Override // com.parse.ParseObject
    boolean needsDefaultACL() {
        return false;
    }

    static ParseCurrentInstallationController getCurrentInstallationController() {
        return ParseCorePlugins.getInstance().getCurrentInstallationController();
    }

    public static ParseInstallation getCurrentInstallation() {
        try {
            return (ParseInstallation) ParseTaskUtils.wait(getCurrentInstallationController().getAsync());
        } catch (ParseException unused) {
            return null;
        }
    }

    public static ParseQuery<ParseInstallation> getQuery() {
        return ParseQuery.getQuery(ParseInstallation.class);
    }

    public String getInstallationId() {
        return getString(KEY_INSTALLATION_ID);
    }

    @Override // com.parse.ParseObject
    boolean isKeyMutable(String str) {
        return !READ_ONLY_FIELDS.contains(str);
    }

    @Override // com.parse.ParseObject
    void updateBeforeSave() {
        super.updateBeforeSave();
        if (getCurrentInstallationController().isCurrent(this)) {
            updateTimezone();
            updateVersionInfo();
            updateDeviceInfo();
            updateLocaleIdentifier();
        }
    }

    /* JADX INFO: Access modifiers changed from: package-private */
    @Override // com.parse.ParseObject
    public <T extends ParseObject> Task<T> fetchAsync(final String str, final Task<Void> task) {
        Task<Void> taskForResult;
        Task<T> task2;
        synchronized (this.mutex) {
            if (getObjectId() == null) {
                taskForResult = saveAsync(str, task);
            } else {
                taskForResult = Task.forResult(null);
            }
            task2 = (Task<T>) taskForResult.onSuccessTask(new Continuation<Void, Task<T>>() { // from class: com.parse.ParseInstallation.1
                /* JADX WARN: Can't rename method to resolve collision */
                @Override // bolts.Continuation
                public Task<T> then(Task<Void> task3) throws Exception {
                    return ParseInstallation.super.fetchAsync(str, task);
                }
            });
        }
        return task2;
    }

    @Override // com.parse.ParseObject
    Task<Void> handleSaveResultAsync(ParseObject.State state, ParseOperationSet parseOperationSet) {
        Task<Void> taskHandleSaveResultAsync = super.handleSaveResultAsync(state, parseOperationSet);
        return state == null ? taskHandleSaveResultAsync : taskHandleSaveResultAsync.onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseInstallation.2
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                return ParseInstallation.getCurrentInstallationController().setAsync(ParseInstallation.this);
            }
        });
    }

    @Override // com.parse.ParseObject
    Task<Void> handleFetchResultAsync(ParseObject.State state) {
        return super.handleFetchResultAsync(state).onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseInstallation.3
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                return ParseInstallation.getCurrentInstallationController().setAsync(ParseInstallation.this);
            }
        });
    }

    private void updateTimezone() {
        String id = TimeZone.getDefault().getID();
        if ((id.indexOf(47) > 0 || id.equals(TimeZones.GMT_ID)) && !id.equals(get(KEY_TIME_ZONE))) {
            performPut(KEY_TIME_ZONE, id);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:23:0x0073 A[Catch: all -> 0x005c, TryCatch #1 {, blocks: (B:4:0x0003, B:6:0x0024, B:8:0x0030, B:10:0x0037, B:12:0x0043, B:14:0x004a, B:16:0x0056, B:21:0x0065, B:23:0x0073, B:24:0x007a, B:20:0x005e), top: B:28:0x0003, inners: #0 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private void updateVersionInfo() {
        /*
            r5 = this;
            java.lang.Object r0 = r5.mutex
            monitor-enter(r0)
            android.content.Context r1 = com.parse.Parse.getApplicationContext()     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            java.lang.String r2 = r1.getPackageName()     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            android.content.pm.PackageManager r1 = r1.getPackageManager()     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            r3 = 0
            android.content.pm.PackageInfo r4 = r1.getPackageInfo(r2, r3)     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            java.lang.String r4 = r4.versionName     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            android.content.pm.ApplicationInfo r3 = r1.getApplicationInfo(r2, r3)     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            java.lang.CharSequence r1 = r1.getApplicationLabel(r3)     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            java.lang.String r1 = r1.toString()     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            if (r2 == 0) goto L35
            java.lang.String r3 = "appIdentifier"
            java.lang.Object r3 = r5.get(r3)     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            boolean r3 = r2.equals(r3)     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            if (r3 != 0) goto L35
            java.lang.String r3 = "appIdentifier"
            r5.performPut(r3, r2)     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
        L35:
            if (r1 == 0) goto L48
            java.lang.String r2 = "appName"
            java.lang.Object r2 = r5.get(r2)     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            boolean r2 = r1.equals(r2)     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            if (r2 != 0) goto L48
            java.lang.String r2 = "appName"
            r5.performPut(r2, r1)     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
        L48:
            if (r4 == 0) goto L65
            java.lang.String r1 = "appVersion"
            java.lang.Object r1 = r5.get(r1)     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            boolean r1 = r4.equals(r1)     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            if (r1 != 0) goto L65
            java.lang.String r1 = "appVersion"
            r5.performPut(r1, r4)     // Catch: java.lang.Throwable -> L5c android.content.pm.PackageManager.NameNotFoundException -> L5e
            goto L65
        L5c:
            r1 = move-exception
            goto L7c
        L5e:
            java.lang.String r1 = "com.parse.ParseInstallation"
            java.lang.String r2 = "Cannot load package info; will not be saved to installation"
            com.parse.PLog.w(r1, r2)     // Catch: java.lang.Throwable -> L5c
        L65:
            java.lang.String r1 = "1.11.0"
            java.lang.String r2 = "parseVersion"
            java.lang.Object r2 = r5.get(r2)     // Catch: java.lang.Throwable -> L5c
            boolean r1 = r1.equals(r2)     // Catch: java.lang.Throwable -> L5c
            if (r1 != 0) goto L7a
            java.lang.String r1 = "parseVersion"
            java.lang.String r2 = "1.11.0"
            r5.performPut(r1, r2)     // Catch: java.lang.Throwable -> L5c
        L7a:
            monitor-exit(r0)     // Catch: java.lang.Throwable -> L5c
            return
        L7c:
            monitor-exit(r0)     // Catch: java.lang.Throwable -> L5c
            throw r1
        */
        throw new UnsupportedOperationException("Method not decompiled: com.parse.ParseInstallation.updateVersionInfo():void");
    }

    private void updateLocaleIdentifier() {
        Locale locale = Locale.getDefault();
        String language = locale.getLanguage();
        String country = locale.getCountry();
        if (TextUtils.isEmpty(language)) {
            return;
        }
        if (language.equals("iw")) {
            language = "he";
        }
        if (language.equals("in")) {
            language = "id";
        }
        if (language.equals("ji")) {
            language = "yi";
        }
        if (!TextUtils.isEmpty(country)) {
            language = String.format(Locale.US, "%s-%s", language, country);
        }
        if (language.equals(get(KEY_LOCALE))) {
            return;
        }
        performPut(KEY_LOCALE, language);
    }

    void updateDeviceInfo() {
        updateDeviceInfo(ParsePlugins.get().installationId());
    }

    void updateDeviceInfo(InstallationId installationId) {
        if (!has(KEY_INSTALLATION_ID)) {
            performPut(KEY_INSTALLATION_ID, installationId.get());
        }
        if ("android".equals(get(KEY_DEVICE_TYPE))) {
            return;
        }
        performPut(KEY_DEVICE_TYPE, "android");
    }

    PushType getPushType() {
        return PushType.fromString(super.getString(KEY_PUSH_TYPE));
    }

    void setPushType(PushType pushType) {
        if (pushType != null) {
            performPut(KEY_PUSH_TYPE, pushType.toString());
        }
    }

    void removePushType() {
        performRemove(KEY_PUSH_TYPE);
    }

    String getDeviceToken() {
        return super.getString(KEY_DEVICE_TOKEN);
    }

    void setDeviceToken(String str) {
        if (str == null || str.length() <= 0) {
            return;
        }
        performPut(KEY_DEVICE_TOKEN, str);
    }

    void removeDeviceToken() {
        performRemove(KEY_DEVICE_TOKEN);
    }
}
