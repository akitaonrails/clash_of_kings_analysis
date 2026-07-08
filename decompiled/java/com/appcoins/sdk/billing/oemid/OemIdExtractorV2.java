package com.appcoins.sdk.billing.oemid;

import android.content.Context;
import android.content.pm.PackageManager;
import com.appcoins.sdk.core.logger.Logger;
import com.google.common.base.Ascii;
import java.io.File;
import java.io.IOException;
import java.io.RandomAccessFile;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.ArrayList;
import java.util.Arrays;

/* JADX INFO: loaded from: classes.dex */
public class OemIdExtractorV2 implements OemIdExtractor {
    private final Context context;
    public ZipExtensions zipExtensions = new ZipExtensions();

    public OemIdExtractorV2(Context context) {
        this.context = context;
    }

    @Override // com.appcoins.sdk.billing.oemid.OemIdExtractor
    public String extract(String packageName) {
        String valueFromFile;
        try {
            valueFromFile = readValueFromFile(new File(getPackageName(this.context, packageName)));
        } catch (Exception e) {
            Logger.logWarning("Failed to obtain OEMID from Extractor V2: " + e);
            valueFromFile = null;
        }
        if (valueFromFile != null) {
            return valueFromFile.split(",")[0];
        }
        return null;
    }

    private String getPackageName(Context context, String packageName) throws PackageManager.NameNotFoundException {
        return context.getPackageManager().getPackageInfo(packageName, 0).applicationInfo.sourceDir;
    }

    private String readValueFromFile(File file) throws IOException {
        RandomAccessFile randomAccessFile = new RandomAccessFile(file, "r");
        int cdOffset = getCdOffset(file.length(), randomAccessFile);
        byte[] bArr = new byte[24];
        long j = ((long) cdOffset) - 24;
        randomAccessFile.seek(j);
        randomAccessFile.readFully(bArr);
        assertSigningMagic(Arrays.copyOfRange(bArr, 8, 24));
        int iMin = Math.min(65536, (int) randomAccessFile.length());
        byte[] bArr2 = new byte[iMin];
        randomAccessFile.seek(j - ((long) iMin));
        randomAccessFile.readFully(bArr2);
        assertPadding(bArr2);
        return readValue(cdOffset, bArr, randomAccessFile);
    }

    private void assertPadding(byte[] paddingBuffer) {
        int length = paddingBuffer.length;
        while (true) {
            length--;
            if (length >= 0) {
                if (paddingBuffer[length] == 0) {
                    break;
                }
            } else {
                length = -1;
                break;
            }
        }
        if (length != -1) {
            for (int i = length - 4; i >= 0; i--) {
                if (paddingBuffer[i] == 119 && paddingBuffer[i + 1] == 101 && paddingBuffer[i + 2] == 114 && paddingBuffer[i + 3] == 66) {
                    return;
                }
            }
        }
        throw new IllegalStateException("Failed to validate padding!");
    }

    private void assertSigningMagic(byte[] apkSigningBlocks) {
        if (!Arrays.equals(apkSigningBlocks, Constants.SIGNING_BLOCK_MAGIC)) {
            throw new IllegalArgumentException("Can't find Apk Signing Block Magic!");
        }
    }

    private String readValue(int cdOffset, byte[] buffer, RandomAccessFile randomAccessFile) throws IOException {
        ByteBuffer byteBufferWrap = ByteBuffer.wrap(buffer);
        byteBufferWrap.order(ByteOrder.LITTLE_ENDIAN);
        int iMin = Math.min(byteBufferWrap.getInt(), 1024);
        randomAccessFile.seek((((long) cdOffset) - 24) - ((long) iMin));
        byte[] bArr = new byte[iMin];
        randomAccessFile.readFully(bArr);
        byte[] bArrCopyOfRange = Arrays.copyOfRange(bArr, getPaddingStart(bArr), iMin);
        int headerIndex = getHeaderIndex(bArrCopyOfRange);
        return headerIndex == -1 ? getOldOemidFormat(bArrCopyOfRange) : getOemid(bArrCopyOfRange, headerIndex);
    }

    private String getOldOemidFormat(byte[] bytes) {
        ArrayList arrayList = new ArrayList();
        for (int i = 0; i != bytes.length; i++) {
            byte b = bytes[i];
            if (b != 0) {
                arrayList.add(Byte.valueOf(b));
            }
        }
        byte[] primitive = toPrimitive((Byte[]) arrayList.toArray(new Byte[0]));
        if (primitive.length == 0) {
            throw new IllegalStateException("Could not extract oemid");
        }
        Logger.logDebug("Extractor - Old oemid format trimmed: " + Arrays.toString(primitive));
        return new String(primitive);
    }

    private String getOemid(byte[] bytes, int header) {
        int length = (bytes.length - header) - 1;
        Logger.logDebug("Extractor - Getting oemid of size " + length);
        if (length > 16) {
            throw new IllegalStateException("Could not extract oemid");
        }
        if (length == 16) {
            return hexToString(Arrays.copyOfRange(bytes, header + 1, bytes.length));
        }
        throw new IllegalStateException("Could not extract oemid");
    }

    public static byte[] toPrimitive(final Byte[] array) {
        if (array == null) {
            return null;
        }
        if (array.length == 0) {
            return new byte[0];
        }
        byte[] bArr = new byte[array.length];
        for (int i = 0; i < array.length; i++) {
            bArr[i] = array[i].byteValue();
        }
        return bArr;
    }

    private static int getHeaderIndex(byte[] bytes) {
        for (int i = 0; i != bytes.length; i++) {
            byte b = bytes[i];
            if (b == -5) {
                return i;
            }
            if (b != 0) {
                return -1;
            }
        }
        return -1;
    }

    private int getPaddingStart(byte[] bytes) {
        for (int length = bytes.length - 4; length >= 0; length--) {
            if (bytes[length] == Constants.PADDING_START[0] && bytes[length + 1] == Constants.PADDING_START[1] && bytes[length + 2] == Constants.PADDING_START[2] && bytes[length + 3] == Constants.PADDING_START[3]) {
                return length + 4;
            }
        }
        return 0;
    }

    private String hexToString(byte[] bytes) {
        char[] cArr = new char[bytes.length * 2];
        for (int i = 0; i < bytes.length; i++) {
            byte b = bytes[i];
            int i2 = i * 2;
            cArr[i2] = Constants.HEX_ARRAY[(b & 255) >>> 4];
            cArr[i2 + 1] = Constants.HEX_ARRAY[b & Ascii.SI];
        }
        return new String(cArr);
    }

    private int getCdOffset(long fileSize, RandomAccessFile randomAccessFile) throws IOException {
        randomAccessFile.seek(fileSize - ((long) (this.zipExtensions.getCommentSize(randomAccessFile) + 6)));
        byte[] bArr = new byte[4];
        randomAccessFile.readFully(bArr);
        ByteBuffer byteBufferWrap = ByteBuffer.wrap(bArr);
        byteBufferWrap.order(ByteOrder.LITTLE_ENDIAN);
        return byteBufferWrap.getInt();
    }
}
