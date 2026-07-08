package com.parse;

import bolts.Task;
import com.parse.ParsePush;

/* JADX INFO: loaded from: classes5.dex */
class ParsePushController {
    static final String DEVICE_TYPE_ANDROID = "android";
    static final String DEVICE_TYPE_IOS = "ios";
    private final ParseHttpClient restClient;

    public ParsePushController(ParseHttpClient parseHttpClient) {
        this.restClient = parseHttpClient;
    }

    public Task<Void> sendInBackground(ParsePush.State state, String str) {
        return buildRESTSendPushCommand(state, str).executeAsync(this.restClient).makeVoid();
    }

    /* JADX WARN: Removed duplicated region for block: B:23:0x003c  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    com.parse.ParseRESTCommand buildRESTSendPushCommand(com.parse.ParsePush.State r9, java.lang.String r10) {
        /*
            r8 = this;
            com.parse.ParseQuery$State r0 = r9.queryState()
            if (r0 != 0) goto L3c
            java.lang.Boolean r0 = r9.pushToAndroid()
            r1 = 1
            r2 = 0
            if (r0 == 0) goto L1a
            java.lang.Boolean r0 = r9.pushToAndroid()
            boolean r0 = r0.booleanValue()
            if (r0 == 0) goto L1a
            r0 = 1
            goto L1b
        L1a:
            r0 = 0
        L1b:
            java.lang.Boolean r3 = r9.pushToIOS()
            if (r3 == 0) goto L2c
            java.lang.Boolean r3 = r9.pushToIOS()
            boolean r3 = r3.booleanValue()
            if (r3 == 0) goto L2c
            goto L2d
        L2c:
            r1 = 0
        L2d:
            if (r1 == 0) goto L32
            if (r0 == 0) goto L32
            goto L3c
        L32:
            if (r1 == 0) goto L37
            java.lang.String r0 = "ios"
            goto L3d
        L37:
            if (r0 == 0) goto L3c
            java.lang.String r0 = "android"
            goto L3d
        L3c:
            r0 = 0
        L3d:
            r3 = r0
            com.parse.ParseQuery$State r1 = r9.queryState()
            java.util.Set r2 = r9.channelSet()
            java.lang.Long r4 = r9.expirationTime()
            java.lang.Long r5 = r9.expirationTimeInterval()
            org.json.JSONObject r6 = r9.data()
            r7 = r10
            com.parse.ParseRESTPushCommand r9 = com.parse.ParseRESTPushCommand.sendPushCommand(r1, r2, r3, r4, r5, r6, r7)
            return r9
        */
        throw new UnsupportedOperationException("Method not decompiled: com.parse.ParsePushController.buildRESTSendPushCommand(com.parse.ParsePush$State, java.lang.String):com.parse.ParseRESTCommand");
    }
}
