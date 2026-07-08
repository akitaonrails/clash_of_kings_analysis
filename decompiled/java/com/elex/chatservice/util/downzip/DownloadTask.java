package com.elex.chatservice.util.downzip;

import android.content.Context;
import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.chatui.http.HttpManager;
import com.elex.chatservice.thread.ThreadExecutorWrapper;
import com.elex.chatservice.util.LogUtil;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.io.RandomAccessFile;
import java.net.MalformedURLException;
import okhttp3.HttpUrl;
import okhttp3.Request;

/* JADX INFO: loaded from: classes3.dex */
public class DownloadTask {
    private static final String TAG = "DownloadTask";
    private long beginPosition;
    private long downloadLength;
    private Downloador downloador;
    private long endPosition;
    private String url;

    public DownloadTask(int i, long j, long j2, Downloador downloador, Context context) {
        this.beginPosition = j;
        this.endPosition = j2;
        this.downloador = downloador;
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "url", this.url, "taskId", Integer.valueOf(i));
    }

    protected void executeOnExecutor(final String str) {
        ThreadExecutorWrapper.executeTask(new Runnable() { // from class: com.elex.chatservice.util.downzip.DownloadTask$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() throws Throwable {
                this.f$0.m319x1511803d(str);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$executeOnExecutor$0$com-elex-chatservice-util-downzip-DownloadTask, reason: not valid java name */
    /* synthetic */ void m319x1511803d(String str) throws Throwable {
        InputStream inputStreamByteStream;
        RandomAccessFile randomAccessFile;
        if (TextUtils.isEmpty(str)) {
            return;
        }
        RandomAccessFile randomAccessFile2 = null;
        try {
            try {
                try {
                    File file = new File(this.downloador.getDownloadPath() + str.substring(str.lastIndexOf("/") + 1));
                    if (!file.exists()) {
                        this.downloador.resetDownloadLength();
                    }
                    inputStreamByteStream = HttpManager.getInstance().getHttpClient().newCall(new Request.Builder().get().url(HttpUrl.parse(str).newBuilder().build()).addHeader("Range", "bytes=" + this.beginPosition + "-" + this.endPosition).build()).execute().body().byteStream();
                    randomAccessFile = new RandomAccessFile(file, "rw");
                } catch (Throwable th) {
                    th = th;
                }
            } catch (MalformedURLException e) {
                e = e;
            } catch (IOException e2) {
                e = e2;
            }
            try {
                randomAccessFile.seek(this.beginPosition);
                byte[] bArr = new byte[1024];
                while (true) {
                    int i = inputStreamByteStream.read(bArr);
                    if (i == -1) {
                        break;
                    }
                    randomAccessFile.write(bArr, 0, i);
                    long j = i;
                    this.downloadLength += j;
                    this.downloador.updateDownloadLength(j);
                }
                randomAccessFile.close();
            } catch (MalformedURLException e3) {
                e = e3;
                randomAccessFile2 = randomAccessFile;
                Log.e(TAG, e.getMessage());
                if (randomAccessFile2 == null) {
                } else {
                    randomAccessFile2.close();
                }
            } catch (IOException e4) {
                e = e4;
                randomAccessFile2 = randomAccessFile;
                Log.e(TAG, e.getMessage());
                if (randomAccessFile2 == null) {
                } else {
                    randomAccessFile2.close();
                }
            } catch (Throwable th2) {
                th = th2;
                randomAccessFile2 = randomAccessFile;
                if (randomAccessFile2 != null) {
                    try {
                        randomAccessFile2.close();
                    } catch (Exception e5) {
                        e5.printStackTrace();
                    }
                }
                throw th;
            }
        } catch (Exception e6) {
            e6.printStackTrace();
        }
    }
}
