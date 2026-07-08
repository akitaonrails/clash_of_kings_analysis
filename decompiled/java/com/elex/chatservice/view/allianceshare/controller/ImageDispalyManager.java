package com.elex.chatservice.view.allianceshare.controller;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.os.Handler;
import android.util.DisplayMetrics;
import android.widget.ImageView;
import com.elex.chatservice.R;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import java.io.BufferedInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.lang.ref.SoftReference;
import java.util.HashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ImageDispalyManager {
    private static final int THUMB_HEIGHT = 256;
    private static final int THUMB_WIDTH = 256;
    private static ImageDispalyManager mInstance;
    public final String TAG;
    private Context context;
    private ExecutorService executorService;
    public Handler handler = new Handler();
    private HashMap<String, SoftReference<Bitmap>> imageCache;
    private int mScreenHeight;
    private int mScreenWidth;

    public interface ImageCallback {
        void imageLoad(ImageView imageView, Bitmap bitmap, Object... objArr);
    }

    public static ImageDispalyManager getInstance(Context context) {
        if (mInstance == null) {
            synchronized (ImageDispalyManager.class) {
                if (mInstance == null) {
                    mInstance = new ImageDispalyManager(context);
                }
            }
        }
        return mInstance;
    }

    private ImageDispalyManager(Context context) {
        String simpleName = getClass().getSimpleName();
        this.TAG = simpleName;
        this.imageCache = new HashMap<>();
        this.executorService = null;
        if (context.getApplicationContext() != null) {
            this.context = context.getApplicationContext();
        } else {
            this.context = context;
        }
        new DisplayMetrics();
        DisplayMetrics displayMetrics = this.context.getResources().getDisplayMetrics();
        this.mScreenWidth = displayMetrics.widthPixels;
        this.mScreenHeight = displayMetrics.heightPixels;
        this.executorService = Executors.newFixedThreadPool(2, ThreadFactoryUtils.threadFactory(simpleName));
    }

    public void put(String str, Bitmap bitmap) {
        if (!StringUtils.isNotEmpty(str) || bitmap == null) {
            return;
        }
        this.imageCache.put(str, new SoftReference<>(bitmap));
    }

    public void displayBmp(ImageView imageView, String str, String str2) {
        displayBmp(imageView, str, str2, true);
    }

    public void displayBmp(final ImageView imageView, final String str, final String str2, final boolean z) {
        final String str3;
        String str4;
        String str5;
        Bitmap bitmap;
        if (StringUtils.isEmpty(str) && StringUtils.isEmpty(str2)) {
            return;
        }
        if (imageView.getTag() == null || !imageView.getTag().equals(str2)) {
            if (StringUtils.isNotEmpty(str) && z) {
                str3 = str;
            } else if (!StringUtils.isNotEmpty(str2)) {
                return;
            } else {
                str3 = str2;
            }
            imageView.setTag(str3);
            HashMap<String, SoftReference<Bitmap>> map = this.imageCache;
            if (z) {
                str4 = str3 + "256256";
            } else {
                str4 = str3;
            }
            if (map.containsKey(str4)) {
                HashMap<String, SoftReference<Bitmap>> map2 = this.imageCache;
                if (z) {
                    str5 = str3 + "256256";
                } else {
                    str5 = str3;
                }
                SoftReference<Bitmap> softReference = map2.get(str5);
                if (softReference != null && (bitmap = softReference.get()) != null) {
                    refreshView(imageView, bitmap, str3);
                    return;
                }
            }
            imageView.setImageBitmap(null);
            ExecutorService executorService = this.executorService;
            if (executorService != null) {
                executorService.execute(new Runnable() { // from class: com.elex.chatservice.view.allianceshare.controller.ImageDispalyManager.1
                    @Override // java.lang.Runnable
                    public void run() {
                        String str6;
                        final Bitmap bitmapCompressImage = null;
                        try {
                            String str7 = str3;
                            if (str7 != null && str7.equals(str)) {
                                bitmapCompressImage = BitmapFactory.decodeFile(str3);
                            }
                            if (bitmapCompressImage == null) {
                                bitmapCompressImage = ImageDispalyManager.this.compressImage(str2, z);
                            }
                        } catch (Exception e) {
                            e.printStackTrace();
                        } catch (OutOfMemoryError e2) {
                            e2.printStackTrace();
                        }
                        if (bitmapCompressImage != null) {
                            ImageDispalyManager imageDispalyManager = ImageDispalyManager.this;
                            if (z) {
                                str6 = str3 + "256256";
                            } else {
                                str6 = str3;
                            }
                            imageDispalyManager.put(str6, bitmapCompressImage);
                        }
                        ImageDispalyManager.this.handler.post(new Runnable() { // from class: com.elex.chatservice.view.allianceshare.controller.ImageDispalyManager.1.1
                            @Override // java.lang.Runnable
                            public void run() {
                                ImageDispalyManager.this.refreshView(imageView, bitmapCompressImage, str3);
                            }
                        });
                    }
                });
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshView(ImageView imageView, Bitmap bitmap, String str) {
        if (imageView == null || bitmap == null || str == null) {
            return;
        }
        imageView.setImageBitmap(bitmap);
        imageView.setTag(str);
    }

    private void showDefault(ImageView imageView) {
        imageView.setBackgroundResource(R.drawable.bg_img);
    }

    public Bitmap compressImage(String str, boolean z) throws IOException {
        BufferedInputStream bufferedInputStream = new BufferedInputStream(new FileInputStream(new File(str)));
        BitmapFactory.Options options = new BitmapFactory.Options();
        options.inJustDecodeBounds = true;
        BitmapFactory.decodeStream(bufferedInputStream, null, options);
        bufferedInputStream.close();
        if (z) {
            int i = 0;
            while (true) {
                if ((options.outWidth >> i) <= 256 && (options.outHeight >> i) <= 256) {
                    BufferedInputStream bufferedInputStream2 = new BufferedInputStream(new FileInputStream(new File(str)));
                    options.inSampleSize = (int) Math.pow(2.0d, i);
                    options.inJustDecodeBounds = false;
                    return BitmapFactory.decodeStream(bufferedInputStream2, null, options);
                }
                i++;
            }
        } else {
            int i2 = 0;
            while (true) {
                if ((options.outWidth >> i2) <= this.mScreenWidth && (options.outHeight >> i2) <= this.mScreenHeight) {
                    BufferedInputStream bufferedInputStream3 = new BufferedInputStream(new FileInputStream(new File(str)));
                    options.inSampleSize = (int) Math.pow(2.0d, i2);
                    options.inJustDecodeBounds = false;
                    return BitmapFactory.decodeStream(bufferedInputStream3, null, options);
                }
                i2++;
            }
        }
    }
}
