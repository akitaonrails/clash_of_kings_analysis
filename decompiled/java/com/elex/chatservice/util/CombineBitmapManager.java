package com.elex.chatservice.util;

import android.content.Context;
import android.graphics.Bitmap;
import android.media.ThumbnailUtils;
import com.elex.chatservice.R;
import java.util.ArrayList;
import java.util.LinkedList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class CombineBitmapManager {
    private static CombineBitmapManager instance;
    private List<MyBitmapEntity> entityList;
    int[] resIDs = {R.drawable.g007, R.drawable.g008, R.drawable.g012, R.drawable.g015, R.drawable.g024, R.drawable.g026, R.drawable.g032, R.drawable.g038, R.drawable.g041, R.drawable.g044_middle, R.drawable.g044, R.drawable.g045, R.drawable.g046, R.drawable.guide_player_icon};
    private int count = 0;

    private CombineBitmapManager() {
    }

    public static CombineBitmapManager getInstance() {
        if (instance == null) {
            instance = new CombineBitmapManager();
        }
        return instance;
    }

    public Bitmap getCombinedBitmap(ArrayList<Bitmap> arrayList) {
        Bitmap[] bitmapArr = (Bitmap[]) arrayList.toArray(new Bitmap[0]);
        this.entityList = getBitmapEntitys(bitmapArr.length, 200.0d, 5.0d);
        for (int i = 0; i < bitmapArr.length; i++) {
            bitmapArr[i] = ThumbnailUtils.extractThumbnail(bitmapArr[i], (int) this.entityList.get(0).width, (int) this.entityList.get(0).width);
        }
        return BitmapUtil.getCombineBitmaps(this.entityList, bitmapArr);
    }

    public Bitmap getCombinedBitmap(Context context) {
        int i = (this.count % 9) + 1;
        this.count = i;
        this.entityList = getBitmapEntitys(i, 200.0d, 10.0d);
        Bitmap[] bitmapArr = new Bitmap[this.count];
        for (int i2 = 0; i2 < this.count; i2++) {
            bitmapArr[i2] = ThumbnailUtils.extractThumbnail(BitmapUtil.getScaleBitmap(context.getResources(), this.resIDs[MathUtil.random(0, r4.length - 1)]), (int) this.entityList.get(0).width, (int) this.entityList.get(0).width);
        }
        return BitmapUtil.getCombineBitmaps(this.entityList, bitmapArr);
    }

    protected class MyBitmapEntity {
        static final int devide = 1;
        double height;
        int index = -1;
        double width;
        double x;
        double y;

        protected MyBitmapEntity() {
        }

        public String toString() {
            return "MyBitmap [x=" + this.x + ", y=" + this.y + ", width=" + this.width + ", height=" + this.height + ", devide=1, index=" + this.index + "]";
        }
    }

    private List<MyBitmapEntity> getBitmapEntitys(int i, double d, double d2) {
        int i2;
        int i3 = i;
        LinkedList linkedList = new LinkedList();
        if (i3 > 0 && d > 0.0d) {
            if (i3 <= 4) {
                i2 = i3 >= 3 ? 2 : i3;
            } else {
                i2 = 3;
            }
            double d3 = i2;
            int iCeil = (int) Math.ceil(((double) i3) / d3);
            double d4 = (d - (((double) (i2 + 1)) * d2)) / d3;
            if (d4 <= 0.0d) {
                return linkedList;
            }
            double[] yPoses = getYPoses(iCeil, d, d2, d4);
            int i4 = 0;
            int i5 = 0;
            while (i5 < iCeil) {
                int i6 = i4;
                int i7 = 0;
                while (i7 < i2 && i6 <= i3 - 1) {
                    MyBitmapEntity myBitmapEntity = new MyBitmapEntity();
                    int i8 = i5;
                    myBitmapEntity.x = getXPos(i6, i, iCeil, i2, d2, d4, d);
                    myBitmapEntity.y = yPoses[i8];
                    myBitmapEntity.width = d4;
                    myBitmapEntity.height = d4;
                    linkedList.add(myBitmapEntity);
                    i6++;
                    i7++;
                    i3 = i;
                    i5 = i8;
                }
                i5++;
                i3 = i;
                i4 = i6;
            }
        }
        return linkedList;
    }

    private static double[] getYPoses(int i, double d, double d2, double d3) {
        double[] dArr = new double[i];
        if (i == 1) {
            dArr[0] = (d / 2.0d) - (d3 / 2.0d);
        } else if (i == 2) {
            double d4 = d / 2.0d;
            double d5 = d2 / 2.0d;
            dArr[0] = d4 + d5;
            dArr[1] = (d4 - d5) - d3;
        } else if (i == 3) {
            double d6 = d3 + d2;
            dArr[0] = d - d6;
            dArr[1] = d - (d6 * 2.0d);
            dArr[2] = d2;
        }
        return dArr;
    }

    private static double getXPos(int i, int i2, int i3, int i4, double d, double d2, double d3) {
        int i5 = i % i4;
        int iFloor = i2 - (((int) Math.floor(((double) i) / ((double) i4))) * i4);
        if (iFloor <= i4) {
            i4 = iFloor;
        }
        if (i4 == 1) {
            return (d3 / 2.0d) - (d2 / 2.0d);
        }
        if (i4 == 2) {
            return (((d3 / 2.0d) - (d / 2.0d)) - d2) + ((d + d2) * ((double) i5));
        }
        if (i4 == 3) {
            return d + ((d2 + d) * ((double) i5));
        }
        return 0.0d;
    }
}
