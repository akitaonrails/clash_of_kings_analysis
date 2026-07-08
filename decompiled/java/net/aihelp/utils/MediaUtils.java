package net.aihelp.utils;

import android.content.Context;
import android.graphics.Bitmap;
import android.media.MediaMetadataRetriever;
import android.net.Uri;
import android.os.AsyncTask;
import android.os.Build;
import androidx.core.content.FileProvider;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.HashMap;
import net.aihelp.config.AIHelpContext;

/* JADX INFO: loaded from: classes6.dex */
public class MediaUtils {
    public static final int MEDIA_TYPE_IMAGE = 1;
    public static final int MEDIA_TYPE_VIDEO = 2;
    public static File file;

    public interface OnLoadVideoImageListener {
        void onLoadImage(File file);
    }

    public static Uri getOutputMediaFileUri(Context context, int i) {
        if (Build.VERSION.SDK_INT >= 24) {
            return FileProvider.getUriForFile(context, context.getApplicationContext().getPackageName() + ".provider", getOutputMediaFile(i));
        }
        return Uri.fromFile(getOutputMediaFile(i));
    }

    public static File getOutputMediaFile(int i) {
        File file2;
        Context context = AIHelpContext.getInstance().getContext();
        if (context != null) {
            File file3 = new File(context.getApplicationContext().getExternalCacheDir() + "/aihelp/image");
            if (!file3.exists() && !file3.mkdirs()) {
                return null;
            }
            if (i == 1) {
                file2 = new File(file3.getPath() + File.separator + "IMG_" + System.currentTimeMillis() + ".jpg");
            } else if (i == 2) {
                file2 = new File(file3.getPath() + File.separator + "VID_" + System.currentTimeMillis() + ".mp4");
            }
            file = file2;
            return file2;
        }
        return null;
    }

    public static void getImageForVideo(String str, OnLoadVideoImageListener onLoadVideoImageListener) {
        new LoadVideoImageTask(onLoadVideoImageListener).execute(str);
    }

    public static class LoadVideoImageTask extends AsyncTask<String, Integer, File> {
        private OnLoadVideoImageListener listener;

        public void setOnLoadVideoImageListener(OnLoadVideoImageListener onLoadVideoImageListener) {
            this.listener = onLoadVideoImageListener;
        }

        public LoadVideoImageTask() {
        }

        public LoadVideoImageTask(OnLoadVideoImageListener onLoadVideoImageListener) {
            this.listener = onLoadVideoImageListener;
        }

        /* JADX INFO: Access modifiers changed from: protected */
        @Override // android.os.AsyncTask
        public File doInBackground(String... strArr) {
            MediaMetadataRetriever mediaMetadataRetriever = new MediaMetadataRetriever();
            String str = strArr[0];
            if (str.startsWith("http")) {
                mediaMetadataRetriever.setDataSource(str, new HashMap());
            } else {
                mediaMetadataRetriever.setDataSource(str);
            }
            Bitmap frameAtTime = mediaMetadataRetriever.getFrameAtTime();
            File outputMediaFile = MediaUtils.getOutputMediaFile(1);
            if (outputMediaFile != null && outputMediaFile.exists()) {
                outputMediaFile.delete();
            }
            try {
                FileOutputStream fileOutputStream = new FileOutputStream(outputMediaFile);
                frameAtTime.compress(Bitmap.CompressFormat.JPEG, 90, fileOutputStream);
                fileOutputStream.flush();
                fileOutputStream.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
            try {
                mediaMetadataRetriever.release();
            } catch (IOException e2) {
                e2.printStackTrace();
            }
            return outputMediaFile;
        }

        /* JADX INFO: Access modifiers changed from: protected */
        @Override // android.os.AsyncTask
        public void onPostExecute(File file) {
            super.onPostExecute(file);
            OnLoadVideoImageListener onLoadVideoImageListener = this.listener;
            if (onLoadVideoImageListener != null) {
                onLoadVideoImageListener.onLoadImage(file);
            }
        }
    }
}
