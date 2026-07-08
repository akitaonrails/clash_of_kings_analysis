package net.aihelp.core.net.http.callback;

import android.text.TextUtils;
import java.io.Closeable;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import net.aihelp.core.util.concurrent.ApiExecutorFactory;
import net.aihelp.core.util.logger.AIHelpLogger;
import net.aihelp.utils.TLog;
import okhttp3.Call;
import okhttp3.Callback;
import okhttp3.Response;

/* JADX INFO: loaded from: classes6.dex */
public class DownloadCallback<T> implements Callback {
    private static final String TAG = "RequestManager";
    private final BaseCallback<T> reqCallBack;
    private final String targetPath;

    public DownloadCallback(BaseCallback<T> baseCallback, String str) {
        this.reqCallBack = baseCallback;
        this.targetPath = str;
    }

    @Override // okhttp3.Callback
    public void onFailure(Call call, IOException iOException) {
        TLog.e(TAG, "DownloadCallback onFailure: " + iOException.toString());
        String url = call.request().url().getUrl();
        failedCallBack(url, iOException.getMessage(), this.reqCallBack);
        AIHelpLogger.error(url, iOException);
    }

    @Override // okhttp3.Callback
    public void onResponse(Call call, Response response) {
        FileOutputStream fileOutputStream;
        InputStream inputStreamByteStream;
        byte[] bArr;
        String url = call.request().url().getUrl();
        if (TextUtils.isEmpty(this.targetPath)) {
            return;
        }
        if (response.body() == null || !response.isSuccessful()) {
            failedCallBack(url, "", this.reqCallBack);
            return;
        }
        File file = new File(this.targetPath);
        InputStream inputStream = null;
        try {
            inputStreamByteStream = response.body().byteStream();
            try {
                fileOutputStream = new FileOutputStream(file);
                try {
                    bArr = new byte[8192];
                } catch (Throwable th) {
                    th = th;
                    inputStream = inputStreamByteStream;
                    try {
                        TLog.e(TAG, "DownloadCallback onResponse catch Exception: " + th.toString());
                        failedCallBack(url, th.getMessage(), this.reqCallBack);
                        AIHelpLogger.error(url, th);
                        closeQuietly(inputStream);
                    } catch (Throwable th2) {
                        closeQuietly(inputStream);
                        closeQuietly(fileOutputStream);
                        throw th2;
                    }
                }
            } catch (Throwable th3) {
                th = th3;
                fileOutputStream = null;
            }
        } catch (Throwable th4) {
            th = th4;
            fileOutputStream = null;
        }
        while (true) {
            int i = inputStreamByteStream.read(bArr, 0, 8192);
            if (i < 0) {
                break;
            } else {
                fileOutputStream.write(bArr, 0, i);
            }
            closeQuietly(fileOutputStream);
        }
        successCallBack(this.reqCallBack);
        closeQuietly(inputStreamByteStream);
        closeQuietly(fileOutputStream);
    }

    private void successCallBack(final BaseCallback<T> baseCallback) {
        if (baseCallback == null) {
            return;
        }
        baseCallback.onAsyncReqSuccess(null);
        ApiExecutorFactory.getHandlerExecutor().runOnUiThread(new Runnable() { // from class: net.aihelp.core.net.http.callback.DownloadCallback.1
            @Override // java.lang.Runnable
            public void run() {
                baseCallback.onReqSuccess(null);
            }
        });
    }

    private void failedCallBack(final String str, final String str2, final BaseCallback<T> baseCallback) {
        if (baseCallback == null) {
            return;
        }
        baseCallback.onAsyncFailure(str, -1, str2);
        ApiExecutorFactory.getHandlerExecutor().runOnUiThread(new Runnable() { // from class: net.aihelp.core.net.http.callback.DownloadCallback.2
            @Override // java.lang.Runnable
            public void run() {
                baseCallback.onFailure(str, -1, str2);
            }
        });
    }

    private void closeQuietly(Closeable closeable) {
        if (closeable != null) {
            try {
                closeable.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}
