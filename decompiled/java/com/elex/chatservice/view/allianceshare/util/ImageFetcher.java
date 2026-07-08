package com.elex.chatservice.view.allianceshare.util;

import android.content.Context;
import android.database.Cursor;
import android.provider.MediaStore;
import android.util.Log;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferTable;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.view.allianceshare.model.ImageBucket;
import com.elex.chatservice.view.allianceshare.model.ImageItem;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public class ImageFetcher {
    private static final String TAG = "ImageFetcher";
    private static ImageFetcher instance;
    private Context mContext;
    private HashMap<String, ImageBucket> mBucketList = new HashMap<>();
    private HashMap<String, String> mThumbnailList = new HashMap<>();
    boolean hasBuildImagesBucketList = false;

    private ImageFetcher() {
    }

    private ImageFetcher(Context context) {
        this.mContext = context;
    }

    public static ImageFetcher getInstance(Context context) {
        if (instance == null) {
            synchronized (ImageFetcher.class) {
                if (instance == null) {
                    instance = new ImageFetcher(context);
                }
            }
        }
        return instance;
    }

    public List<ImageBucket> getImagesBucketList(boolean z) {
        if (z || (!z && !this.hasBuildImagesBucketList)) {
            buildImagesBucketList();
        }
        ArrayList arrayList = new ArrayList();
        Iterator<Map.Entry<String, ImageBucket>> it = this.mBucketList.entrySet().iterator();
        while (it.hasNext()) {
            arrayList.add(it.next().getValue());
        }
        return arrayList;
    }

    private synchronized void buildImagesBucketList() {
        Cursor cursorQuery = null;
        try {
            try {
                long jCurrentTimeMillis = System.currentTimeMillis();
                getThumbnail();
                cursorQuery = this.mContext.getContentResolver().query(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, new String[]{TransferTable.COLUMN_ID, "bucket_id", "_data", "bucket_display_name"}, null, null, null);
                if (cursorQuery.moveToFirst()) {
                    int columnIndexOrThrow = cursorQuery.getColumnIndexOrThrow(TransferTable.COLUMN_ID);
                    int columnIndexOrThrow2 = cursorQuery.getColumnIndexOrThrow("_data");
                    int columnIndexOrThrow3 = cursorQuery.getColumnIndexOrThrow("bucket_display_name");
                    int columnIndexOrThrow4 = cursorQuery.getColumnIndexOrThrow("bucket_id");
                    do {
                        String string = cursorQuery.getString(columnIndexOrThrow);
                        String string2 = cursorQuery.getString(columnIndexOrThrow2);
                        String string3 = cursorQuery.getString(columnIndexOrThrow3);
                        String string4 = cursorQuery.getString(columnIndexOrThrow4);
                        ImageBucket imageBucket = this.mBucketList.get(string4);
                        if (imageBucket == null) {
                            imageBucket = new ImageBucket();
                            this.mBucketList.put(string4, imageBucket);
                            imageBucket.imageList = new ArrayList();
                            imageBucket.bucketName = string3;
                        }
                        imageBucket.count++;
                        ImageItem imageItem = new ImageItem();
                        imageItem.imageId = string;
                        imageItem.sourcePath = string2;
                        imageItem.thumbnailPath = this.mThumbnailList.get(string);
                        SDKLog.d(TAG, "imageId:" + string + "  sourcePath:" + string2 + "   thumbnailPath:" + imageItem.thumbnailPath);
                        imageBucket.imageList.add(imageItem);
                    } while (cursorQuery.moveToNext());
                }
                this.hasBuildImagesBucketList = true;
                long jCurrentTimeMillis2 = System.currentTimeMillis();
                Log.d(ImageFetcher.class.getName(), "use time: " + (jCurrentTimeMillis2 - jCurrentTimeMillis) + " ms");
                if (cursorQuery != null) {
                    try {
                        cursorQuery.close();
                    } catch (Exception e) {
                        e = e;
                        e.printStackTrace();
                    }
                }
            } catch (Exception e2) {
                e2.printStackTrace();
                if (cursorQuery != null) {
                    try {
                        cursorQuery.close();
                    } catch (Exception e3) {
                        e = e3;
                        e.printStackTrace();
                    }
                }
            }
        } finally {
        }
    }

    private synchronized void getThumbnail() {
        Cursor cursorQuery = null;
        try {
            try {
                cursorQuery = this.mContext.getContentResolver().query(MediaStore.Images.Thumbnails.EXTERNAL_CONTENT_URI, new String[]{"image_id", "_data"}, null, null, null);
                getThumbnailColumnData(cursorQuery);
                if (cursorQuery != null) {
                    try {
                        cursorQuery.close();
                    } catch (Exception e) {
                        e = e;
                        e.printStackTrace();
                    }
                }
            } catch (Exception e2) {
                e2.printStackTrace();
                if (cursorQuery != null) {
                    try {
                        cursorQuery.close();
                    } catch (Exception e3) {
                        e = e3;
                        e.printStackTrace();
                    }
                }
            }
        } finally {
        }
    }

    private void getThumbnailColumnData(Cursor cursor) {
        if (cursor.moveToFirst()) {
            int columnIndex = cursor.getColumnIndex("image_id");
            int columnIndex2 = cursor.getColumnIndex("_data");
            do {
                int i = cursor.getInt(columnIndex);
                String string = cursor.getString(columnIndex2);
                this.mThumbnailList.put("" + i, string);
            } while (cursor.moveToNext());
        }
    }
}
