package com.elex.chatservice.chatui.helper;

import android.app.Activity;
import android.provider.MediaStore;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.thread.ThreadExecutorWrapper;
import java.io.FileNotFoundException;
import pub.devrel.easypermissions.EasyPermissions;

/* JADX INFO: loaded from: classes.dex */
public class ImageHelper {
    private static String[] IMAGE_PERMISSION = {"android.permission.WRITE_EXTERNAL_STORAGE"};
    private static final int IMAGE_PERMISSION_REQUEST_CODE = 80002;
    private static final String TAG = "ImageHelper";

    public interface Listener {
        void onResult(boolean z);
    }

    /* JADX WARN: Removed duplicated region for block: B:11:0x0017 A[Catch: Exception -> 0x0013, TRY_LEAVE, TryCatch #0 {Exception -> 0x0013, blocks: (B:4:0x0003, B:7:0x000a, B:11:0x0017), top: B:18:0x0003 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static void insertImage(final android.app.Activity r2, final java.lang.String r3, final com.elex.chatservice.chatui.helper.ImageHelper.Listener r4) {
        /*
            r0 = 0
            if (r2 == 0) goto L15
            boolean r1 = r2.isFinishing()     // Catch: java.lang.Exception -> L13
            if (r1 == 0) goto La
            goto L15
        La:
            com.elex.chatservice.chatui.helper.ImageHelper$1 r1 = new com.elex.chatservice.chatui.helper.ImageHelper$1     // Catch: java.lang.Exception -> L13
            r1.<init>()     // Catch: java.lang.Exception -> L13
            r2.runOnUiThread(r1)     // Catch: java.lang.Exception -> L13
            goto L27
        L13:
            r2 = move-exception
            goto L1b
        L15:
            if (r4 == 0) goto L27
            r4.onResult(r0)     // Catch: java.lang.Exception -> L13
            goto L27
        L1b:
            java.lang.String r3 = "ImageHelper"
            java.lang.String r1 = "insertImage:"
            com.elex.chatservice.chatui.log.SDKLog.e(r3, r1, r2)
            if (r4 == 0) goto L27
            r4.onResult(r0)
        L27:
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.chatui.helper.ImageHelper.insertImage(android.app.Activity, java.lang.String, com.elex.chatservice.chatui.helper.ImageHelper$Listener):void");
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void insertImageOnUIThread(final Activity activity, final String str, final Listener listener) {
        if (EasyPermissions.hasPermissions(activity, IMAGE_PERMISSION)) {
            ThreadExecutorWrapper.executeTask(new Runnable() { // from class: com.elex.chatservice.chatui.helper.ImageHelper$$ExternalSyntheticLambda0
                @Override // java.lang.Runnable
                public final void run() {
                    ImageHelper.insertImageOnBackground(activity, str, listener);
                }
            });
        } else {
            EasyPermissions.requestPermissions(activity, LanguageManager.getLangByKey(LanguageKeys.PERMISSION_INFO_WRITE_SD_CARD), IMAGE_PERMISSION_REQUEST_CODE, IMAGE_PERMISSION);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void insertImageOnBackground(Activity activity, String str, Listener listener) {
        try {
            if (!TextUtils.isEmpty(str)) {
                SDKLog.d(TAG, "imagePath:" + str);
                SDKLog.d(TAG, "imageUrl:" + MediaStore.Images.Media.insertImage(activity.getContentResolver(), str, "cok", "cok"));
                if (listener != null) {
                    listener.onResult(true);
                }
            } else if (listener != null) {
                listener.onResult(false);
            }
        } catch (FileNotFoundException e) {
            SDKLog.e(TAG, "insertImageOnBackground:", e);
            if (listener != null) {
                listener.onResult(false);
            }
        }
    }
}
