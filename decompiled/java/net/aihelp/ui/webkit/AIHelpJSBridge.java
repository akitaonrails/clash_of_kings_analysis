package net.aihelp.ui.webkit;

import android.text.TextUtils;
import android.webkit.WebView;
import androidx.fragment.app.Fragment;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public class AIHelpJSBridge {
    private static final String CONFIG_ORIENTATION_AUTO = "1";
    private static final String CONFIG_ORIENTATION_LANDSCAPE = "3";
    private static final String CONFIG_ORIENTATION_PORTRAIT = "2";
    private static final String INTENT_TO_CALL_NATIVE_METHOD = "jsCallNative";
    private static final String INTENT_TO_FINISH_PAGE = "closeWebView";
    private static final String INTENT_TO_OPEN_NEW_LINK = "OpenUrlInINTLBrowser";
    private static final String INTENT_TO_SET_FULLSCREEN = "setFullScreen";
    private static final String INTENT_TO_UPDATE_ORIENTATION = "setScreenOrientation";
    private Fragment fragment;

    public void callJs(String str) {
    }

    /* JADX WARN: Failed to restore switch over string. Please report as a decompilation issue */
    /* JADX WARN: Removed duplicated region for block: B:21:0x004a  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void handleJSMessages(androidx.fragment.app.Fragment r5, android.webkit.WebView r6, java.lang.String r7) {
        /*
            r4 = this;
            r4.fragment = r5
            org.json.JSONObject r5 = new org.json.JSONObject     // Catch: java.lang.Exception -> L76
            r5.<init>(r7)     // Catch: java.lang.Exception -> L76
            java.lang.String r7 = "INTLMethod"
            java.lang.String r7 = r5.optString(r7)     // Catch: java.lang.Exception -> L76
            int r0 = r7.hashCode()     // Catch: java.lang.Exception -> L76
            r1 = 3
            r2 = 2
            r3 = 1
            switch(r0) {
                case -566715842: goto L40;
                case -329683491: goto L36;
                case -121617663: goto L2c;
                case -41194207: goto L22;
                case 1012610434: goto L18;
                default: goto L17;
            }     // Catch: java.lang.Exception -> L76
        L17:
            goto L4a
        L18:
            java.lang.String r0 = "setScreenOrientation"
            boolean r7 = r7.equals(r0)     // Catch: java.lang.Exception -> L76
            if (r7 == 0) goto L4a
            r7 = 3
            goto L4b
        L22:
            java.lang.String r0 = "OpenUrlInINTLBrowser"
            boolean r7 = r7.equals(r0)     // Catch: java.lang.Exception -> L76
            if (r7 == 0) goto L4a
            r7 = 1
            goto L4b
        L2c:
            java.lang.String r0 = "closeWebView"
            boolean r7 = r7.equals(r0)     // Catch: java.lang.Exception -> L76
            if (r7 == 0) goto L4a
            r7 = 0
            goto L4b
        L36:
            java.lang.String r0 = "setFullScreen"
            boolean r7 = r7.equals(r0)     // Catch: java.lang.Exception -> L76
            if (r7 == 0) goto L4a
            r7 = 2
            goto L4b
        L40:
            java.lang.String r0 = "jsCallNative"
            boolean r7 = r7.equals(r0)     // Catch: java.lang.Exception -> L76
            if (r7 == 0) goto L4a
            r7 = 4
            goto L4b
        L4a:
            r7 = -1
        L4b:
            if (r7 == 0) goto L72
            if (r7 == r3) goto L68
            if (r7 == r2) goto L5e
            if (r7 == r1) goto L54
            goto L7a
        L54:
            java.lang.String r6 = "screenOrientation"
            java.lang.String r5 = r5.optString(r6)     // Catch: java.lang.Exception -> L76
            r4.updateScreenOrientation(r5)     // Catch: java.lang.Exception -> L76
            goto L7a
        L5e:
            java.lang.String r6 = "isFullScreen"
            boolean r5 = r5.optBoolean(r6)     // Catch: java.lang.Exception -> L76
            r4.updateFullScreen(r5)     // Catch: java.lang.Exception -> L76
            goto L7a
        L68:
            java.lang.String r7 = "ParamKey"
            java.lang.String r5 = r5.optString(r7)     // Catch: java.lang.Exception -> L76
            r4.openNewLink(r6, r5)     // Catch: java.lang.Exception -> L76
            goto L7a
        L72:
            r4.finishPage()     // Catch: java.lang.Exception -> L76
            goto L7a
        L76:
            r5 = move-exception
            r5.printStackTrace()
        L7a:
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: net.aihelp.ui.webkit.AIHelpJSBridge.handleJSMessages(androidx.fragment.app.Fragment, android.webkit.WebView, java.lang.String):void");
    }

    private void finishPage() {
        Fragment fragment = this.fragment;
        if (fragment == null || fragment.getActivity() == null) {
            return;
        }
        this.fragment.getActivity().finish();
    }

    private void openNewLink(WebView webView, String str) {
        try {
            JSONObject jSONObject = new JSONObject(str);
            if (TextUtils.isEmpty(jSONObject.optString("url"))) {
                return;
            }
            webView.loadUrl(jSONObject.optString("url"));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void updateFullScreen(boolean z) {
        Fragment fragment = this.fragment;
        if (fragment == null || fragment.getActivity() == null) {
            return;
        }
        this.fragment.getActivity().getWindow().setFlags(z ? 1024 : 2048, 1024);
    }

    private void updateScreenOrientation(String str) {
        int i;
        if ("2".equals(str)) {
            i = 1;
        } else {
            i = "3".equals(str) ? 0 : 4;
        }
        Fragment fragment = this.fragment;
        if (fragment == null || fragment.getActivity() == null) {
            return;
        }
        this.fragment.getActivity().setRequestedOrientation(i);
    }

    public static AIHelpJSBridge getInstance() {
        return Holder.INSTANCE;
    }

    private static class Holder {
        private static final AIHelpJSBridge INSTANCE = new AIHelpJSBridge();

        private Holder() {
        }
    }
}
