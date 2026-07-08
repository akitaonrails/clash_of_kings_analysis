package net.aihelp.ui.chunk;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Color;
import android.graphics.Rect;
import android.graphics.drawable.NinePatchDrawable;
import java.io.Externalizable;
import java.io.IOException;
import java.io.InputStream;
import java.io.ObjectInput;
import java.io.ObjectOutput;
import java.nio.BufferUnderflowException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.ArrayList;
import java.util.Arrays;

/* JADX INFO: loaded from: classes6.dex */
public class NinePatchChunk implements Externalizable {
    public static final int DEFAULT_DENSITY = 160;
    public static final int NO_COLOR = 1;
    public static final int TRANSPARENT_COLOR = 0;
    public int[] colors;
    public ArrayList<Div> xDivs;
    public ArrayList<Div> yDivs;
    public boolean wasSerialized = true;
    public Rect padding = new Rect();

    private static boolean isBlack(int i) {
        return i == -16777216;
    }

    public static NinePatchChunk parse(byte[] bArr) throws ChunkNotSerializedException, DivLengthException, BufferUnderflowException {
        ByteBuffer byteBufferOrder = ByteBuffer.wrap(bArr).order(ByteOrder.nativeOrder());
        NinePatchChunk ninePatchChunk = new NinePatchChunk();
        int i = 0;
        boolean z = byteBufferOrder.get() != 0;
        ninePatchChunk.wasSerialized = z;
        if (!z) {
            throw new ChunkNotSerializedException();
        }
        byte b = byteBufferOrder.get();
        checkDivCount(b);
        byte b2 = byteBufferOrder.get();
        checkDivCount(b2);
        ninePatchChunk.colors = new int[byteBufferOrder.get()];
        byteBufferOrder.getInt();
        byteBufferOrder.getInt();
        ninePatchChunk.padding.left = byteBufferOrder.getInt();
        ninePatchChunk.padding.right = byteBufferOrder.getInt();
        ninePatchChunk.padding.top = byteBufferOrder.getInt();
        ninePatchChunk.padding.bottom = byteBufferOrder.getInt();
        byteBufferOrder.getInt();
        int i2 = b >> 1;
        ArrayList<Div> arrayList = new ArrayList<>(i2);
        ninePatchChunk.xDivs = arrayList;
        readDivs(i2, byteBufferOrder, arrayList);
        int i3 = b2 >> 1;
        ArrayList<Div> arrayList2 = new ArrayList<>(i3);
        ninePatchChunk.yDivs = arrayList2;
        readDivs(i3, byteBufferOrder, arrayList2);
        while (true) {
            int[] iArr = ninePatchChunk.colors;
            if (i >= iArr.length) {
                return ninePatchChunk;
            }
            iArr[i] = byteBufferOrder.getInt();
            i++;
        }
    }

    public static NinePatchDrawable create9PatchDrawable(Context context, Bitmap bitmap, String str) {
        return BitmapType.getNinePatchDrawable(context.getResources(), bitmap, str);
    }

    public static NinePatchDrawable create9PatchDrawable(Context context, InputStream inputStream, String str) {
        return create9PatchDrawable(context, inputStream, 160, str);
    }

    public static NinePatchDrawable create9PatchDrawable(Context context, InputStream inputStream, int i, String str) {
        return createChunkFromRawBitmap(context, inputStream, i).getNinePatchDrawable(context.getResources(), str);
    }

    public static NinePatchChunk createChunkFromRawBitmap(Bitmap bitmap) {
        try {
            return createChunkFromRawBitmap(bitmap, true);
        } catch (RuntimeException unused) {
            return createEmptyChunk();
        }
    }

    public static ImageLoadingResult createChunkFromRawBitmap(Context context, InputStream inputStream) {
        return createChunkFromRawBitmap(context, inputStream, 160);
    }

    public static ImageLoadingResult createChunkFromRawBitmap(Context context, InputStream inputStream, int i) {
        BitmapFactory.Options options = new BitmapFactory.Options();
        options.inDensity = i;
        options.inTargetDensity = i;
        return createChunkFromRawBitmap(context, BitmapFactory.decodeStream(inputStream, new Rect(), options));
    }

    public static ImageLoadingResult createChunkFromRawBitmap(Context context, Bitmap bitmap) {
        BitmapType bitmapTypeDetermineBitmapType = BitmapType.determineBitmapType(bitmap);
        NinePatchChunk ninePatchChunkCreateChunk = bitmapTypeDetermineBitmapType.createChunk(bitmap);
        return new ImageLoadingResult(bitmapTypeDetermineBitmapType.modifyBitmap(context.getResources(), bitmap, ninePatchChunkCreateChunk), ninePatchChunkCreateChunk);
    }

    public static NinePatchChunk createEmptyChunk() {
        NinePatchChunk ninePatchChunk = new NinePatchChunk();
        ninePatchChunk.colors = new int[0];
        ninePatchChunk.padding = new Rect();
        ninePatchChunk.yDivs = new ArrayList<>();
        ninePatchChunk.xDivs = new ArrayList<>();
        return ninePatchChunk;
    }

    public byte[] toBytes() {
        ByteBuffer byteBufferOrder = ByteBuffer.allocate((this.xDivs.size() * 8) + 32 + (this.yDivs.size() * 8) + (this.colors.length * 4)).order(ByteOrder.nativeOrder());
        Integer num = 1;
        byteBufferOrder.put(num.byteValue());
        byteBufferOrder.put(Integer.valueOf(this.xDivs.size() * 2).byteValue());
        byteBufferOrder.put(Integer.valueOf(this.yDivs.size() * 2).byteValue());
        byteBufferOrder.put(Integer.valueOf(this.colors.length).byteValue());
        byteBufferOrder.putInt(0);
        byteBufferOrder.putInt(0);
        if (this.padding == null) {
            this.padding = new Rect();
        }
        byteBufferOrder.putInt(this.padding.left);
        byteBufferOrder.putInt(this.padding.right);
        byteBufferOrder.putInt(this.padding.top);
        byteBufferOrder.putInt(this.padding.bottom);
        byteBufferOrder.putInt(0);
        for (Div div : this.xDivs) {
            byteBufferOrder.putInt(div.start);
            byteBufferOrder.putInt(div.stop);
        }
        for (Div div2 : this.yDivs) {
            byteBufferOrder.putInt(div2.start);
            byteBufferOrder.putInt(div2.stop);
        }
        for (int i : this.colors) {
            byteBufferOrder.putInt(i);
        }
        return byteBufferOrder.array();
    }

    public static void createColorsArrayAndSet(NinePatchChunk ninePatchChunk, int i, int i2) {
        int[] iArrCreateColorsArray = createColorsArray(ninePatchChunk, i, i2);
        if (ninePatchChunk != null) {
            ninePatchChunk.colors = iArrCreateColorsArray;
        }
    }

    public static int[] createColorsArray(NinePatchChunk ninePatchChunk, int i, int i2) {
        if (ninePatchChunk == null) {
            return new int[0];
        }
        int[] iArr = new int[getRegions(ninePatchChunk.xDivs, i).size() * getRegions(ninePatchChunk.yDivs, i2).size()];
        Arrays.fill(iArr, 1);
        return iArr;
    }

    public static boolean isRawNinePatchBitmap(Bitmap bitmap) {
        if (bitmap != null && bitmap.getWidth() >= 3 && bitmap.getHeight() >= 3 && isCornerPixelsAreTrasperent(bitmap)) {
            return hasNinePatchBorder(bitmap);
        }
        return false;
    }

    private static boolean hasNinePatchBorder(Bitmap bitmap) {
        int width = bitmap.getWidth() - 1;
        int height = bitmap.getHeight() - 1;
        for (int i = 1; i < width; i++) {
            if (!isBorderPixel(bitmap.getPixel(i, 0)) || !isBorderPixel(bitmap.getPixel(i, height))) {
                return false;
            }
        }
        for (int i2 = 1; i2 < height; i2++) {
            if (!isBorderPixel(bitmap.getPixel(0, i2)) || !isBorderPixel(bitmap.getPixel(width, i2))) {
                return false;
            }
        }
        return getXDivs(bitmap, 0).size() != 0 && getXDivs(bitmap, height).size() <= 1 && getYDivs(bitmap, 0).size() != 0 && getYDivs(bitmap, width).size() <= 1;
    }

    private static boolean isBorderPixel(int i) {
        return isTransparent(i) || isBlack(i);
    }

    private static boolean isCornerPixelsAreTrasperent(Bitmap bitmap) {
        int height = bitmap.getHeight() - 1;
        int width = bitmap.getWidth() - 1;
        return isTransparent(bitmap.getPixel(0, 0)) && isTransparent(bitmap.getPixel(0, height)) && isTransparent(bitmap.getPixel(width, 0)) && isTransparent(bitmap.getPixel(width, height));
    }

    private static boolean isTransparent(int i) {
        return Color.alpha(i) == 0;
    }

    @Override // java.io.Externalizable
    public void readExternal(ObjectInput objectInput) throws IOException, ClassNotFoundException {
        byte[] bArr = new byte[objectInput.readInt()];
        objectInput.read(bArr);
        try {
            NinePatchChunk ninePatchChunk = parse(bArr);
            this.wasSerialized = ninePatchChunk.wasSerialized;
            this.xDivs = ninePatchChunk.xDivs;
            this.yDivs = ninePatchChunk.yDivs;
            this.padding = ninePatchChunk.padding;
            this.colors = ninePatchChunk.colors;
        } catch (ChunkNotSerializedException | DivLengthException unused) {
        }
    }

    @Override // java.io.Externalizable
    public void writeExternal(ObjectOutput objectOutput) throws IOException {
        byte[] bytes = toBytes();
        objectOutput.writeInt(bytes.length);
        objectOutput.write(bytes);
    }

    protected static NinePatchChunk createChunkFromRawBitmap(Bitmap bitmap, boolean z) throws DivLengthException, WrongPaddingException {
        if (z && !isRawNinePatchBitmap(bitmap)) {
            return createEmptyChunk();
        }
        NinePatchChunk ninePatchChunk = new NinePatchChunk();
        setupStretchableRegions(bitmap, ninePatchChunk);
        setupPadding(bitmap, ninePatchChunk);
        setupColors(bitmap, ninePatchChunk);
        return ninePatchChunk;
    }

    private static void readDivs(int i, ByteBuffer byteBuffer, ArrayList<Div> arrayList) {
        for (int i2 = 0; i2 < i; i2++) {
            Div div = new Div();
            div.start = byteBuffer.getInt();
            div.stop = byteBuffer.getInt();
            arrayList.add(div);
        }
    }

    private static void checkDivCount(byte b) throws DivLengthException {
        if (b == 0 || (b & 1) != 0) {
            throw new DivLengthException("Div count should be aliquot 2 and more then 0, but was: " + ((int) b));
        }
    }

    private static void setupColors(Bitmap bitmap, NinePatchChunk ninePatchChunk) {
        int width = bitmap.getWidth() - 2;
        int height = bitmap.getHeight() - 2;
        ArrayList<Div> regions = getRegions(ninePatchChunk.xDivs, width);
        ArrayList<Div> regions2 = getRegions(ninePatchChunk.yDivs, height);
        ninePatchChunk.colors = new int[regions.size() * regions2.size()];
        int i = 0;
        for (Div div : regions2) {
            for (Div div2 : regions) {
                int i2 = div2.start + 1;
                int i3 = div.start + 1;
                if (hasSameColor(bitmap, i2, div2.stop + 1, i3, div.stop + 1)) {
                    int pixel = bitmap.getPixel(i2, i3);
                    if (isTransparent(pixel)) {
                        pixel = 0;
                    }
                    ninePatchChunk.colors[i] = pixel;
                } else {
                    ninePatchChunk.colors[i] = 1;
                }
                i++;
            }
        }
    }

    private static boolean hasSameColor(Bitmap bitmap, int i, int i2, int i3, int i4) {
        int pixel = bitmap.getPixel(i, i3);
        while (i <= i2) {
            for (int i5 = i3; i5 <= i4; i5++) {
                if (pixel != bitmap.getPixel(i, i5)) {
                    return false;
                }
            }
            i++;
        }
        return true;
    }

    private static void setupPadding(Bitmap bitmap, NinePatchChunk ninePatchChunk) throws WrongPaddingException {
        int width = bitmap.getWidth() - 2;
        int height = bitmap.getHeight() - 2;
        ArrayList<Div> xDivs = getXDivs(bitmap, bitmap.getHeight() - 1);
        if (xDivs.size() > 1) {
            throw new WrongPaddingException("Raw padding is wrong. Should be only one horizontal padding region");
        }
        ArrayList<Div> yDivs = getYDivs(bitmap, bitmap.getWidth() - 1);
        if (yDivs.size() > 1) {
            throw new WrongPaddingException("Column padding is wrong. Should be only one vertical padding region");
        }
        if (xDivs.size() == 0) {
            xDivs.add(ninePatchChunk.xDivs.get(0));
        }
        if (yDivs.size() == 0) {
            yDivs.add(ninePatchChunk.yDivs.get(0));
        }
        Rect rect = new Rect();
        ninePatchChunk.padding = rect;
        rect.left = xDivs.get(0).start;
        ninePatchChunk.padding.right = width - xDivs.get(0).stop;
        ninePatchChunk.padding.top = yDivs.get(0).start;
        ninePatchChunk.padding.bottom = height - yDivs.get(0).stop;
    }

    private static void setupStretchableRegions(Bitmap bitmap, NinePatchChunk ninePatchChunk) throws DivLengthException {
        ArrayList<Div> xDivs = getXDivs(bitmap, 0);
        ninePatchChunk.xDivs = xDivs;
        if (xDivs.size() == 0) {
            throw new DivLengthException("must be at least one horizontal stretchable region");
        }
        ArrayList<Div> yDivs = getYDivs(bitmap, 0);
        ninePatchChunk.yDivs = yDivs;
        if (yDivs.size() == 0) {
            throw new DivLengthException("must be at least one vertical stretchable region");
        }
    }

    private static ArrayList<Div> getRegions(ArrayList<Div> arrayList, int i) {
        ArrayList<Div> arrayList2 = new ArrayList<>();
        if (arrayList != null && arrayList.size() != 0) {
            for (int i2 = 0; i2 < arrayList.size(); i2++) {
                Div div = arrayList.get(i2);
                if (i2 == 0 && div.start != 0) {
                    arrayList2.add(new Div(0, div.start - 1));
                }
                if (i2 > 0) {
                    arrayList2.add(new Div(arrayList.get(i2 - 1).stop, div.start - 1));
                }
                arrayList2.add(new Div(div.start, div.stop - 1));
                if (i2 == arrayList.size() - 1 && div.stop < i) {
                    arrayList2.add(new Div(div.stop, i - 1));
                }
            }
        }
        return arrayList2;
    }

    private static ArrayList<Div> getYDivs(Bitmap bitmap, int i) {
        ArrayList<Div> arrayList = new ArrayList<>();
        Div divProcessChunk = null;
        for (int i2 = 1; i2 < bitmap.getHeight(); i2++) {
            divProcessChunk = processChunk(bitmap.getPixel(i, i2), divProcessChunk, i2 - 1, arrayList);
        }
        return arrayList;
    }

    private static ArrayList<Div> getXDivs(Bitmap bitmap, int i) {
        ArrayList<Div> arrayList = new ArrayList<>();
        Div divProcessChunk = null;
        for (int i2 = 1; i2 < bitmap.getWidth(); i2++) {
            divProcessChunk = processChunk(bitmap.getPixel(i2, i), divProcessChunk, i2 - 1, arrayList);
        }
        return arrayList;
    }

    private static Div processChunk(int i, Div div, int i2, ArrayList<Div> arrayList) {
        if (isBlack(i) && div == null) {
            div = new Div();
            div.start = i2;
        }
        if (!isTransparent(i) || div == null) {
            return div;
        }
        div.stop = i2;
        arrayList.add(div);
        return null;
    }
}
