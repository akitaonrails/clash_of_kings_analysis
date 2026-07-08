package com.elex.chatservice.util.downzip;

import android.content.Context;
import android.os.Handler;
import android.os.Message;
import android.text.TextUtils;
import android.widget.Toast;
import com.elex.chatservice.chatui.http.HttpManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.emoj.EmojiManager;
import com.elex.chatservice.model.EmojSubscribeManager;
import com.elex.chatservice.model.LiveDataBus;
import com.elex.chatservice.model.db.DBHelper;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.downzip.DownLoadEntity;
import com.elex.chatservice.view.ChatFragmentNew;
import com.elex.chatservice.view.emoj.EmojGroupEntity;
import java.io.File;
import java.lang.ref.WeakReference;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.concurrent.Executors;
import okhttp3.HttpUrl;
import okhttp3.Request;
import okhttp3.Response;
import okhttp3.ResponseBody;

/* JADX INFO: loaded from: classes3.dex */
public class Downloador {
    private static final int GET_LENGTH_SUCCESS = 1;
    public static final String TAG = "Downloader";
    private static final int THREAD_NUM = 3;
    private Context context;
    private DownLoadEntity downLoadEntity;
    private long downloadLength;
    private String downloadPath;
    private long fileLength;
    private final InnerHandler handler = new InnerHandler(this);
    private List<DownloadTask> tasks;

    public Downloador(Context context, DownLoadEntity downLoadEntity) {
        this.context = context;
        this.downLoadEntity = downLoadEntity;
        this.downloadPath = DBHelper.getLocalDirectoryPath(context, "common_pic");
    }

    public void unzipFile() {
        EmojGroupEntity emojGroupEntity;
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        DownLoadEntity downLoadEntity = this.downLoadEntity;
        if (downLoadEntity == null) {
            return;
        }
        String groupId = downLoadEntity.getGroupId();
        File localDirectory = DBHelper.getLocalDirectory(ChatServiceController.hostActivity, "common_pic");
        String str = localDirectory.getPath() + "/" + (EmojSubscribeManager.GROUP_PREFIX + groupId) + ".zip";
        File file = new File(str);
        try {
            try {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "zipName", str);
                unzipFile(file, localDirectory);
                Map<String, EmojGroupEntity> subableEmojMap = EmojSubscribeManager.getInstance().getSubableEmojMap();
                if (subableEmojMap != null && subableEmojMap.containsKey(groupId) && (emojGroupEntity = subableEmojMap.get(groupId)) != null) {
                    emojGroupEntity.setDownLoadEntity(true);
                    if (ChatServiceController.getChatFragment() != null) {
                        ChatServiceController.getChatFragment().onEmojPanelChanged();
                    } else {
                        ChatFragmentNew.emojPanelChanged = true;
                    }
                    EmojiManager.getInstance().reinstall();
                    LiveDataBus.get().with("onEmojiChange").postValue("onEmojiChange");
                }
            } catch (Exception e) {
                e.printStackTrace();
            } catch (OutOfMemoryError e2) {
                e2.printStackTrace();
            }
        } finally {
            file.delete();
        }
    }

    private void unzipFile(File file, File file2) throws Throwable {
        new DecompressZip(file.getPath(), file2.getPath() + File.separator).unzip();
    }

    public void download() {
        if (TextUtils.isEmpty(this.downloadPath)) {
            Toast.makeText(this.context, "SD card no found", 0).show();
        } else {
            if (this.downLoadEntity == null) {
                throw new IllegalArgumentException("download content can not be null");
            }
            Executors.defaultThreadFactory().newThread(new Runnable() { // from class: com.elex.chatservice.util.downzip.Downloador$$ExternalSyntheticLambda0
                @Override // java.lang.Runnable
                public final void run() {
                    this.f$0.m320lambda$download$0$comelexchatserviceutildownzipDownloador();
                }
            }).start();
        }
    }

    /* JADX INFO: renamed from: lambda$download$0$com-elex-chatservice-util-downzip-Downloador, reason: not valid java name */
    /* synthetic */ void m320lambda$download$0$comelexchatserviceutildownzipDownloador() {
        try {
            Response responseExecute = HttpManager.getInstance().getHttpClient().newCall(new Request.Builder().get().url(HttpUrl.parse(this.downLoadEntity.getUrl()).newBuilder().build()).build()).execute();
            this.fileLength = ((ResponseBody) Objects.requireNonNull(responseExecute.body())).getContentLength();
            responseExecute.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
        Message.obtain(this.handler, 1).sendToTarget();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void beginDownload() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "beginDownload" + this.downLoadEntity.getUrl());
        this.downLoadEntity.setStatus(DownLoadEntity.Status.DOWNLOADING);
        long j = this.fileLength / 3;
        int i = 0;
        while (i < 3) {
            long j2 = ((long) i) * j;
            int i2 = i + 1;
            long j3 = ((long) i2) * j;
            if (i == 2) {
                j3 = this.fileLength;
            }
            DownloadTask downloadTask = new DownloadTask(i, j2, j3, this, this.context);
            downloadTask.executeOnExecutor(this.downLoadEntity.getUrl());
            if (this.tasks == null) {
                this.tasks = new ArrayList();
            }
            this.tasks.add(downloadTask);
            i = i2;
        }
    }

    protected synchronized void resetDownloadLength() {
        this.downloadLength = 0L;
    }

    protected synchronized void updateDownloadLength(long j) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "downloadLength" + this.downloadLength);
        long j2 = this.downloadLength + j;
        this.downloadLength = j2;
        int i = (int) ((j2 * 100.0f) / this.fileLength);
        this.downLoadEntity.setDownloadPercent(i);
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "percent" + i);
        if (i == 100 || this.downloadLength == this.fileLength) {
            this.downLoadEntity.setDownloadPercent(100);
            this.downLoadEntity.setStatus(DownLoadEntity.Status.FINISHED);
        }
        if (this.downLoadEntity.getDownloadPercent() == 100) {
            unzipFile();
        }
        if (this.downLoadEntity.getDownloadPercent() > 0 && this.downLoadEntity.getDownloadPercent() % 25 == 0 && ChatServiceController.getEmojSubscribActivity() != null) {
            ChatServiceController.getEmojSubscribActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.util.downzip.Downloador$$ExternalSyntheticLambda1
                @Override // java.lang.Runnable
                public final void run() {
                    Downloador.lambda$updateDownloadLength$1();
                }
            });
        }
    }

    static /* synthetic */ void lambda$updateDownloadLength$1() {
        if (ChatServiceController.getEmojSubscribActivity() != null) {
            ChatServiceController.getEmojSubscribActivity().notifyDataSetChanged();
        }
    }

    protected String getDownloadPath() {
        return this.downloadPath;
    }

    private static class InnerHandler extends Handler {
        private final WeakReference<Downloador> downloaderWeakReference;

        public InnerHandler(Downloador downloador) {
            this.downloaderWeakReference = new WeakReference<>(downloador);
        }

        @Override // android.os.Handler
        public void handleMessage(Message message) {
            if (message.what == 1 && this.downloaderWeakReference.get() != null) {
                this.downloaderWeakReference.get().beginDownload();
            }
            super.handleMessage(message);
        }
    }
}
