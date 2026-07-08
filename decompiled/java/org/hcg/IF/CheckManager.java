package org.hcg.IF;

import android.app.Activity;
import android.app.Dialog;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.net.Uri;
import android.os.Environment;
import android.util.Log;
import android.widget.ProgressBar;
import com.hcg.cok.StorageAdapter;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.MalformedURLException;
import java.net.URL;
import java.net.URLConnection;
import java.util.HashMap;
import net.aihelp.ui.helper.LogoutMqttHelper;
import org.hcg.stac.empire.publish.IPublishChannel;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes7.dex */
public class CheckManager {
    public String bufferStr;
    private String downLoadURL;
    private Context mContext;
    private Dialog mDownloadDialog;
    HashMap<String, String> mHashMap;
    private ProgressBar mProgress;
    private String mSavePath;
    private int progress;
    private boolean cancelUpdate = false;
    private String localName = IPublishChannel.PUBLISH_CN1;
    private boolean needDownload = true;

    public CheckManager(Context context) {
        this.mContext = context;
    }

    public void checkUpdate() {
        execPHP("https://p1cok.elexapp.com/gameservice/api/get_mi_cn_ver.php");
    }

    public void execPHP(final String str) {
        System.out.println("zym cn execPHP");
        new Thread(new Runnable() { // from class: org.hcg.IF.CheckManager.1
            String line;

            @Override // java.lang.Runnable
            public void run() {
                try {
                    System.out.println("zym cn execPHP begin");
                    Log.d("tag10", str);
                    URLConnection uRLConnectionOpenConnection = new URL(str).openConnection();
                    Log.d("tag11", str);
                    if (uRLConnectionOpenConnection == null) {
                        Log.d("tag12", str);
                    }
                    uRLConnectionOpenConnection.connect();
                    Log.d("tag13", str);
                    BufferedReader bufferedReader = new BufferedReader(new InputStreamReader(uRLConnectionOpenConnection.getInputStream()));
                    System.out.println("listener started");
                    StringBuffer stringBuffer = new StringBuffer();
                    while (true) {
                        String line = bufferedReader.readLine();
                        this.line = line;
                        if (line != null) {
                            System.out.println(this.line);
                            stringBuffer.append(this.line);
                        } else {
                            CheckManager.this.bufferStr = stringBuffer.toString();
                            CheckManager.this.isUpdate();
                            return;
                        }
                    }
                } catch (IOException e) {
                    System.out.println("zym cn execPHP listener started err");
                    e.printStackTrace();
                }
            }
        }).start();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean isUpdate() {
        String str = this.bufferStr;
        if (str != null && str != "") {
            try {
                String string = new JSONObject(this.bufferStr).getString("update");
                JSONObject jSONObject = new JSONObject(string);
                jSONObject.getBoolean("prompt");
                boolean z = jSONObject.getBoolean("updates");
                this.downLoadURL = jSONObject.getString("url");
                Log.d("tag2", this.bufferStr.toString());
                Log.d("tag3", string.toString());
                Log.d("tag7", this.downLoadURL.toString());
                if (!z) {
                    return true;
                }
                Log.d("wei_updates", "updates");
                Log.d("wei_installed", "Notinstalled");
                downloadApk();
                return true;
            } catch (Exception unused) {
            }
        }
        return false;
    }

    private boolean checkVersionName(String str, String str2) {
        String[] strArrSplit = str.split("\\.");
        String[] strArrSplit2 = str2.split("\\.");
        return Integer.parseInt(strArrSplit[0]) > Integer.parseInt(strArrSplit2[0]) || Integer.parseInt(strArrSplit[1]) > Integer.parseInt(strArrSplit2[1]) || Integer.parseInt(strArrSplit[2]) > Integer.parseInt(strArrSplit2[2]);
    }

    private void showNoticeDialog() {
        showDownloadDialog();
    }

    private void showDownloadDialog() {
        downloadApk();
    }

    private void downloadApk() {
        new downloadApkThread().start();
    }

    private class downloadApkThread extends Thread {
        private downloadApkThread() {
        }

        @Override // java.lang.Thread, java.lang.Runnable
        public void run() {
            try {
                Log.d("tagdownloadApkThread", "1");
                if (Environment.getExternalStorageState().equals("mounted")) {
                    Log.d("tagdownloadApkThread", "2");
                    String str = StorageAdapter.getExternalStorageDirectory() + "/";
                    CheckManager.this.mSavePath = str + "download";
                    if (CheckManager.this.needDownload) {
                        Log.d("tagdownloadApkThread", "3");
                        URL url = new URL(CheckManager.this.downLoadURL);
                        Log.d("tag1", url.getPath());
                        HttpURLConnection httpURLConnection = (HttpURLConnection) url.openConnection();
                        httpURLConnection.connect();
                        int contentLength = httpURLConnection.getContentLength();
                        InputStream inputStream = httpURLConnection.getInputStream();
                        File file = new File(CheckManager.this.mSavePath);
                        if (!file.exists()) {
                            file.mkdir();
                        }
                        FileOutputStream fileOutputStream = new FileOutputStream(new File(CheckManager.this.mSavePath, CheckManager.this.localName));
                        byte[] bArr = new byte[1024];
                        int i = 0;
                        while (true) {
                            int i2 = inputStream.read(bArr);
                            i += i2;
                            CheckManager.this.progress = (int) ((i / contentLength) * 100.0f);
                            if (i2 <= 0) {
                                Log.d("tagdownloadApkThread", "5");
                                if (CheckManager.this.mContext instanceof Activity) {
                                    ((Activity) CheckManager.this.mContext).runOnUiThread(new Runnable() { // from class: org.hcg.IF.CheckManager.downloadApkThread.1
                                        @Override // java.lang.Runnable
                                        public void run() {
                                            CheckManager.this.installApk();
                                        }
                                    });
                                }
                            } else {
                                fileOutputStream.write(bArr, 0, i2);
                                if (CheckManager.this.cancelUpdate) {
                                    break;
                                }
                            }
                        }
                        fileOutputStream.close();
                        inputStream.close();
                        return;
                    }
                    Log.d("needDownload", "not");
                }
            } catch (MalformedURLException e) {
                e.printStackTrace();
            } catch (IOException e2) {
                e2.printStackTrace();
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void installApk() {
        Log.d("tagdownloadApkThread", LogoutMqttHelper.LOGOUT_TYPE_ACTION_DISPLAY);
        File file = new File(this.mSavePath, this.localName);
        if (file.exists()) {
            Intent intent = new Intent("android.intent.action.VIEW");
            intent.setDataAndType(Uri.parse("file://" + file.toString()), "application/vnd.android.package-archive");
            this.mContext.startActivity(intent);
        }
    }

    private boolean checkApk(String str) {
        this.mSavePath = (StorageAdapter.getExternalStorageDirectory() + "/") + "download";
        File file = new File(this.mSavePath, this.localName);
        if (!file.exists()) {
            return true;
        }
        PackageInfo packageArchiveInfo = this.mContext.getPackageManager().getPackageArchiveInfo(file.toString(), 1);
        return packageArchiveInfo == null || checkVersionName(str, packageArchiveInfo.versionName);
    }
}
