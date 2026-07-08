package com.elex.chatservice.image;

import android.graphics.Bitmap;
import android.os.Handler;
import android.os.Message;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.LogUtil;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class AsyncImageLoader {
    private static final int BUFFER_SIZE = 4096;
    private static final int DEFAULT_TIMEOUT = 30000;
    private static final int HTTP_STATE_OK = 200;
    private static final String TAG = "AsyncImageLoader";
    private static ImageStoreCache mImageCache;
    private static AsyncImageLoader mInstance;
    private ExecutorService executorService;

    private AsyncImageLoader() {
        this.executorService = null;
        mImageCache = new ImageStoreCache(16);
        this.executorService = Executors.newFixedThreadPool(3, ThreadFactoryUtils.threadFactory(TAG));
    }

    public static AsyncImageLoader getInstance() {
        if (mInstance == null) {
            synchronized (AsyncImageLoader.class) {
                if (mInstance == null) {
                    mInstance = new AsyncImageLoader();
                }
            }
        }
        return mInstance;
    }

    public boolean isCacheExistForKey(String str) {
        return mImageCache.containsKey(str);
    }

    public Bitmap loadBitmapFromCache(String str) {
        return mImageCache.get(str);
    }

    public static void removeMemoryCache(String str) {
        if (mImageCache != null && StringUtils.isNotEmpty(str) && mImageCache.containsKey(str)) {
            mImageCache.removeMemoryCache(str);
        }
    }

    class ImageLoaderRunnable implements Runnable {
        private Handler handler;
        private boolean isFromHttp;
        private String localUrl;
        private String url;

        ImageLoaderRunnable(String str, Handler handler) {
            this.url = "";
            this.localUrl = str;
            this.handler = handler;
            this.isFromHttp = false;
        }

        ImageLoaderRunnable(String str, String str2, Handler handler) {
            this.url = str;
            this.localUrl = str2;
            this.handler = handler;
            this.isFromHttp = true;
        }

        @Override // java.lang.Runnable
        public void run() {
            try {
                Bitmap fromLocalPath = AsyncImageLoader.mImageCache.getFromLocalPath(this.localUrl);
                if (this.isFromHttp && fromLocalPath == null) {
                    fromLocalPath = this.url.endsWith(".9.png") ? AsyncImageLoader.mImageCache.cacheNinePatchImage(this.localUrl, AsyncImageLoader.getHttpBitmap(this.url, 30000)) : AsyncImageLoader.mImageCache.cache(this.localUrl, AsyncImageLoader.getHttpBitmap(this.url, 30000));
                }
                this.handler.obtainMessage(0, fromLocalPath).sendToTarget();
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
    }

    public void loadBitmapFromStore(String str, final ImageLoaderListener imageLoaderListener) {
        Handler handler = new Handler() { // from class: com.elex.chatservice.image.AsyncImageLoader.1
            @Override // android.os.Handler
            public void handleMessage(Message message) {
                ImageLoaderListener imageLoaderListener2 = imageLoaderListener;
                if (imageLoaderListener2 != null) {
                    imageLoaderListener2.onImageLoaded((Bitmap) message.obj);
                }
            }
        };
        ExecutorService executorService = this.executorService;
        if (executorService != null) {
            executorService.execute(new ImageLoaderRunnable(str, handler));
        }
    }

    class ImageDownLoadRunnable implements Runnable {
        private String localUrl;
        private String url;

        ImageDownLoadRunnable(String str, String str2) {
            this.url = str;
            this.localUrl = str2;
        }

        @Override // java.lang.Runnable
        public void run() {
            try {
                ImageStoreCache.cacheRawData(this.localUrl, AsyncImageLoader.getHttpBitmap(this.url, 30000));
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
    }

    public void downLoadUpdateImage(String str, String str2) {
        ExecutorService executorService = this.executorService;
        if (executorService != null) {
            executorService.execute(new ImageDownLoadRunnable(str, str2));
        }
    }

    class ImageLoaderFromCocos2dRunnable implements Runnable {
        private Handler handler;
        private String localPath;
        private String picName;

        ImageLoaderFromCocos2dRunnable(String str, String str2, Handler handler) {
            this.picName = str;
            this.localPath = str2;
            this.handler = handler;
        }

        @Override // java.lang.Runnable
        public void run() {
            try {
                Bitmap fromLocalPath = AsyncImageLoader.mImageCache.getFromLocalPath(this.localPath);
                if (fromLocalPath == null) {
                    SDKLog.d(AsyncImageLoader.TAG, "setCommonImage 4");
                    if (this.picName.length() <= 4) {
                        return;
                    }
                    String str = this.picName;
                    String strSubstring = str.substring(0, str.length() - 4);
                    Map<String, String> localDynamicImageMap = ConfigManager.getInstance().getLocalDynamicImageMap();
                    if (localDynamicImageMap != null && localDynamicImageMap.containsKey(strSubstring)) {
                        String str2 = localDynamicImageMap.get(strSubstring);
                        if (StringUtils.isEmpty(str2)) {
                            return;
                        }
                        String str3 = str2 + ".plist";
                        SDKLog.d(AsyncImageLoader.TAG, "plistName:" + str3 + "   picName:" + strSubstring);
                        fromLocalPath = AsyncImageLoader.mImageCache.cache(this.localPath, (byte[]) JniController.getInstance().excuteJNIMethod("getCommonPic", new Object[]{str3, this.picName}));
                    }
                    return;
                }
                this.handler.obtainMessage(0, fromLocalPath).sendToTarget();
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
    }

    public void loadBitmapFromCocos2dx(String str, String str2, final ImageLoaderListener imageLoaderListener) {
        Handler handler = new Handler() { // from class: com.elex.chatservice.image.AsyncImageLoader.2
            @Override // android.os.Handler
            public void handleMessage(Message message) {
                ImageLoaderListener imageLoaderListener2 = imageLoaderListener;
                if (imageLoaderListener2 != null) {
                    imageLoaderListener2.onImageLoaded((Bitmap) message.obj);
                }
            }
        };
        ExecutorService executorService = this.executorService;
        if (executorService != null) {
            executorService.execute(new ImageLoaderFromCocos2dRunnable(str, str2, handler));
        }
    }

    public void loadBitmapFromUrl(String str, String str2, final ImageLoaderListener imageLoaderListener) {
        Handler handler = new Handler() { // from class: com.elex.chatservice.image.AsyncImageLoader.3
            @Override // android.os.Handler
            public void handleMessage(Message message) {
                ImageLoaderListener imageLoaderListener2 = imageLoaderListener;
                if (imageLoaderListener2 != null) {
                    imageLoaderListener2.onImageLoaded((Bitmap) message.obj);
                }
            }
        };
        ExecutorService executorService = this.executorService;
        if (executorService != null) {
            executorService.execute(new ImageLoaderRunnable(str, str2, handler));
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:102:0x00f2 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:71:0x00d2 A[Catch: Exception -> 0x00d6, TRY_ENTER, TryCatch #7 {Exception -> 0x00d6, blocks: (B:71:0x00d2, B:75:0x00da, B:77:0x00df, B:79:0x00e4, B:57:0x00b0, B:59:0x00b5, B:61:0x00ba, B:63:0x00bf, B:29:0x0068, B:30:0x006b, B:32:0x0070), top: B:104:0x0001 }] */
    /* JADX WARN: Removed duplicated region for block: B:75:0x00da A[Catch: Exception -> 0x00d6, TryCatch #7 {Exception -> 0x00d6, blocks: (B:71:0x00d2, B:75:0x00da, B:77:0x00df, B:79:0x00e4, B:57:0x00b0, B:59:0x00b5, B:61:0x00ba, B:63:0x00bf, B:29:0x0068, B:30:0x006b, B:32:0x0070), top: B:104:0x0001 }] */
    /* JADX WARN: Removed duplicated region for block: B:77:0x00df A[Catch: Exception -> 0x00d6, TryCatch #7 {Exception -> 0x00d6, blocks: (B:71:0x00d2, B:75:0x00da, B:77:0x00df, B:79:0x00e4, B:57:0x00b0, B:59:0x00b5, B:61:0x00ba, B:63:0x00bf, B:29:0x0068, B:30:0x006b, B:32:0x0070), top: B:104:0x0001 }] */
    /* JADX WARN: Removed duplicated region for block: B:79:0x00e4 A[Catch: Exception -> 0x00d6, TRY_LEAVE, TryCatch #7 {Exception -> 0x00d6, blocks: (B:71:0x00d2, B:75:0x00da, B:77:0x00df, B:79:0x00e4, B:57:0x00b0, B:59:0x00b5, B:61:0x00ba, B:63:0x00bf, B:29:0x0068, B:30:0x006b, B:32:0x0070), top: B:104:0x0001 }] */
    /* JADX WARN: Removed duplicated region for block: B:90:0x00fa A[Catch: Exception -> 0x00f6, TryCatch #6 {Exception -> 0x00f6, blocks: (B:86:0x00f2, B:90:0x00fa, B:92:0x00ff, B:94:0x0104), top: B:102:0x00f2 }] */
    /* JADX WARN: Removed duplicated region for block: B:92:0x00ff A[Catch: Exception -> 0x00f6, TryCatch #6 {Exception -> 0x00f6, blocks: (B:86:0x00f2, B:90:0x00fa, B:92:0x00ff, B:94:0x0104), top: B:102:0x00f2 }] */
    /* JADX WARN: Removed duplicated region for block: B:94:0x0104 A[Catch: Exception -> 0x00f6, TRY_LEAVE, TryCatch #6 {Exception -> 0x00f6, blocks: (B:86:0x00f2, B:90:0x00fa, B:92:0x00ff, B:94:0x0104), top: B:102:0x00f2 }] */
    /* JADX WARN: Type inference failed for: r0v0 */
    /* JADX WARN: Type inference failed for: r0v13 */
    /* JADX WARN: Type inference failed for: r0v14 */
    /* JADX WARN: Type inference failed for: r0v3 */
    /* JADX WARN: Type inference failed for: r0v4, types: [java.io.InputStream] */
    /* JADX WARN: Type inference failed for: r0v6 */
    /* JADX WARN: Type inference failed for: r0v8 */
    /* JADX WARN: Type inference failed for: r2v0 */
    /* JADX WARN: Type inference failed for: r2v11 */
    /* JADX WARN: Type inference failed for: r2v14 */
    /* JADX WARN: Type inference failed for: r2v16 */
    /* JADX WARN: Type inference failed for: r2v19, types: [java.io.BufferedInputStream] */
    /* JADX WARN: Type inference failed for: r2v2 */
    /* JADX WARN: Type inference failed for: r2v3, types: [java.io.BufferedInputStream] */
    /* JADX WARN: Type inference failed for: r2v5 */
    /* JADX WARN: Type inference failed for: r2v6, types: [java.io.BufferedInputStream] */
    /* JADX WARN: Type inference failed for: r2v7 */
    /* JADX WARN: Type inference failed for: r2v9 */
    /* JADX WARN: Type inference failed for: r3v0 */
    /* JADX WARN: Type inference failed for: r3v1, types: [java.io.BufferedInputStream] */
    /* JADX WARN: Type inference failed for: r3v11 */
    /* JADX WARN: Type inference failed for: r3v13 */
    /* JADX WARN: Type inference failed for: r3v14 */
    /* JADX WARN: Type inference failed for: r3v6 */
    /* JADX WARN: Type inference failed for: r3v7 */
    /* JADX WARN: Type inference failed for: r7v2 */
    /* JADX WARN: Type inference failed for: r7v21 */
    /* JADX WARN: Type inference failed for: r7v22 */
    /* JADX WARN: Type inference failed for: r7v23 */
    /* JADX WARN: Type inference failed for: r7v24 */
    /* JADX WARN: Type inference failed for: r7v5, types: [java.net.HttpURLConnection] */
    /* JADX WARN: Type inference failed for: r7v9 */
    /* JADX WARN: Type inference failed for: r8v0, types: [int] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static byte[] getHttpBitmap(java.lang.String r7, int r8) throws java.lang.Throwable {
        /*
            Method dump skipped, instruction units count: 268
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.image.AsyncImageLoader.getHttpBitmap(java.lang.String, int):byte[]");
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:64:0x00b0 A[Catch: Exception -> 0x00ac, TryCatch #2 {Exception -> 0x00ac, blocks: (B:60:0x00a8, B:64:0x00b0, B:66:0x00b5, B:68:0x00ba), top: B:72:0x00a8 }] */
    /* JADX WARN: Removed duplicated region for block: B:66:0x00b5 A[Catch: Exception -> 0x00ac, TryCatch #2 {Exception -> 0x00ac, blocks: (B:60:0x00a8, B:64:0x00b0, B:66:0x00b5, B:68:0x00ba), top: B:72:0x00a8 }] */
    /* JADX WARN: Removed duplicated region for block: B:68:0x00ba A[Catch: Exception -> 0x00ac, TRY_LEAVE, TryCatch #2 {Exception -> 0x00ac, blocks: (B:60:0x00a8, B:64:0x00b0, B:66:0x00b5, B:68:0x00ba), top: B:72:0x00a8 }] */
    /* JADX WARN: Removed duplicated region for block: B:72:0x00a8 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Type inference failed for: r4v1 */
    /* JADX WARN: Type inference failed for: r4v13 */
    /* JADX WARN: Type inference failed for: r4v2, types: [java.io.BufferedReader] */
    /* JADX WARN: Type inference failed for: r7v0, types: [java.lang.String] */
    /* JADX WARN: Type inference failed for: r7v10, types: [java.net.HttpURLConnection] */
    /* JADX WARN: Type inference failed for: r7v12, types: [java.net.HttpURLConnection] */
    /* JADX WARN: Type inference failed for: r7v13 */
    /* JADX WARN: Type inference failed for: r7v14 */
    /* JADX WARN: Type inference failed for: r7v15 */
    /* JADX WARN: Type inference failed for: r7v3 */
    /* JADX WARN: Type inference failed for: r7v5 */
    /* JADX WARN: Type inference failed for: r7v6 */
    /* JADX WARN: Type inference failed for: r7v7, types: [java.net.HttpURLConnection] */
    /* JADX WARN: Type inference failed for: r7v9 */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static java.lang.String getHttpString(java.lang.String r7) {
        /*
            java.lang.StringBuilder r0 = new java.lang.StringBuilder
            r0.<init>()
            r1 = 0
            java.net.URL r2 = new java.net.URL     // Catch: java.lang.Throwable -> L76 java.lang.Exception -> L7b
            r2.<init>(r7)     // Catch: java.lang.Throwable -> L76 java.lang.Exception -> L7b
            java.net.URLConnection r7 = r2.openConnection()     // Catch: java.lang.Throwable -> L76 java.lang.Exception -> L7b
            java.net.HttpURLConnection r7 = (java.net.HttpURLConnection) r7     // Catch: java.lang.Throwable -> L76 java.lang.Exception -> L7b
            r2 = 30000(0x7530, float:4.2039E-41)
            r7.setConnectTimeout(r2)     // Catch: java.lang.Throwable -> L6d java.lang.Exception -> L70
            r7.setReadTimeout(r2)     // Catch: java.lang.Throwable -> L6d java.lang.Exception -> L70
            java.lang.String r2 = "Connection"
            java.lang.String r3 = "close"
            r7.setRequestProperty(r2, r3)     // Catch: java.lang.Throwable -> L6d java.lang.Exception -> L70
            r7.connect()     // Catch: java.lang.Throwable -> L6d java.lang.Exception -> L70
            java.io.InputStream r2 = r7.getInputStream()     // Catch: java.lang.Throwable -> L6d java.lang.Exception -> L70
            java.io.InputStreamReader r3 = new java.io.InputStreamReader     // Catch: java.lang.Throwable -> L64 java.lang.Exception -> L68
            r3.<init>(r2)     // Catch: java.lang.Throwable -> L64 java.lang.Exception -> L68
            int r4 = r7.getResponseCode()     // Catch: java.lang.Throwable -> L5b java.lang.Exception -> L5f
            r5 = 200(0xc8, float:2.8E-43)
            if (r4 != r5) goto L47
            java.io.BufferedReader r4 = new java.io.BufferedReader     // Catch: java.lang.Throwable -> L5b java.lang.Exception -> L5f
            r4.<init>(r3)     // Catch: java.lang.Throwable -> L5b java.lang.Exception -> L5f
        L39:
            java.lang.String r1 = r4.readLine()     // Catch: java.lang.Exception -> L45 java.lang.Throwable -> La4
            if (r1 == 0) goto L43
            r0.append(r1)     // Catch: java.lang.Exception -> L45 java.lang.Throwable -> La4
            goto L39
        L43:
            r1 = r4
            goto L47
        L45:
            r1 = move-exception
            goto L81
        L47:
            if (r2 == 0) goto L4c
            r2.close()     // Catch: java.lang.Exception -> L8a
        L4c:
            r3.close()     // Catch: java.lang.Exception -> L8a
            if (r1 == 0) goto L54
            r1.close()     // Catch: java.lang.Exception -> L8a
        L54:
            if (r7 == 0) goto L9f
            r7.disconnect()     // Catch: java.lang.Exception -> L8a
            goto L9f
        L5b:
            r0 = move-exception
            r4 = r1
            goto La5
        L5f:
            r4 = move-exception
            r6 = r4
            r4 = r1
            r1 = r6
            goto L81
        L64:
            r0 = move-exception
            r3 = r1
            r4 = r3
            goto La5
        L68:
            r3 = move-exception
            r4 = r1
            r1 = r3
            r3 = r4
            goto L81
        L6d:
            r0 = move-exception
            r3 = r1
            goto L79
        L70:
            r2 = move-exception
            r3 = r1
            r4 = r3
            r1 = r2
            r2 = r4
            goto L81
        L76:
            r0 = move-exception
            r7 = r1
            r3 = r7
        L79:
            r4 = r3
            goto La6
        L7b:
            r7 = move-exception
            r2 = r1
            r3 = r2
            r4 = r3
            r1 = r7
            r7 = r4
        L81:
            r1.printStackTrace()     // Catch: java.lang.Throwable -> La4
            if (r2 == 0) goto L8c
            r2.close()     // Catch: java.lang.Exception -> L8a
            goto L8c
        L8a:
            r7 = move-exception
            goto L9c
        L8c:
            if (r3 == 0) goto L91
            r3.close()     // Catch: java.lang.Exception -> L8a
        L91:
            if (r4 == 0) goto L96
            r4.close()     // Catch: java.lang.Exception -> L8a
        L96:
            if (r7 == 0) goto L9f
            r7.disconnect()     // Catch: java.lang.Exception -> L8a
            goto L9f
        L9c:
            r7.printStackTrace()
        L9f:
            java.lang.String r7 = r0.toString()
            return r7
        La4:
            r0 = move-exception
        La5:
            r1 = r2
        La6:
            if (r1 == 0) goto Lae
            r1.close()     // Catch: java.lang.Exception -> Lac
            goto Lae
        Lac:
            r7 = move-exception
            goto Lbe
        Lae:
            if (r3 == 0) goto Lb3
            r3.close()     // Catch: java.lang.Exception -> Lac
        Lb3:
            if (r4 == 0) goto Lb8
            r4.close()     // Catch: java.lang.Exception -> Lac
        Lb8:
            if (r7 == 0) goto Lc1
            r7.disconnect()     // Catch: java.lang.Exception -> Lac
            goto Lc1
        Lbe:
            r7.printStackTrace()
        Lc1:
            throw r0
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.image.AsyncImageLoader.getHttpString(java.lang.String):java.lang.String");
    }
}
