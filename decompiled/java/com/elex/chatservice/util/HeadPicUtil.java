package com.elex.chatservice.util;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.drawable.AnimationDrawable;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.db.DBHelper;
import com.google.common.base.Ascii;
import com.parse.ParseException;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.io.File;
import java.io.UnsupportedEncodingException;
import java.lang.ref.SoftReference;
import java.math.BigInteger;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HashMap;

/* JADX INFO: loaded from: classes3.dex */
public class HeadPicUtil {
    private static final String IMAGE_HTTPS_URL = "https://cok.eleximg.com/cok/img/";
    private static HashMap<String, SoftReference<Bitmap>> sBitmapPool = new HashMap<>();
    private static String FRAME_NAME_PREFIX = "%s_%d.png";

    private static String getImageUrl() {
        return IMAGE_HTTPS_URL;
    }

    public static String getCustomPicUrl(String str, int i) {
        if (str.length() == 0) {
            return "";
        }
        return getImageUrl() + str.substring(str.length() - 6, str.length()) + "/" + MD5.getMD5Str(str + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + i) + ".jpg";
    }

    public static String getCustomPic(String str) {
        return DBHelper.getHeadDirectoryPath(ChatServiceController.hostActivity) + "cache_" + MD5.getMD5Str(str);
    }

    public static Drawable getHeadFrameDrawable(String str, int i) {
        if (!TextUtils.isEmpty(str) && i > 0) {
            String str2 = (String) JniController.getInstance().excuteJNIMethod("getNativeFrameFolder", null);
            Log.d("getHeadFrameDrawable", "frameFolder:" + str2);
            if (TextUtils.isEmpty(str2)) {
                return null;
            }
            File file = new File(str2);
            if (file.exists() && file.isDirectory()) {
                if (i == 1) {
                    return getFrameBitmapDrawable(str2, str, i);
                }
                AnimationDrawable animationDrawable = new AnimationDrawable();
                for (int i2 = 1; i2 <= i; i2++) {
                    BitmapDrawable frameBitmapDrawable = getFrameBitmapDrawable(str2, str, i2);
                    if (frameBitmapDrawable != null) {
                        animationDrawable.addFrame(frameBitmapDrawable, ParseException.INVALID_EMAIL_ADDRESS);
                    }
                }
                return animationDrawable;
            }
        }
        return null;
    }

    private static BitmapDrawable getFrameBitmapDrawable(String str, String str2, int i) {
        Bitmap frameBitmap = getFrameBitmap(getFramePath(str, str2, i));
        if (frameBitmap != null) {
            return new BitmapDrawable(frameBitmap);
        }
        return null;
    }

    private static Bitmap getFrameBitmap(String str) {
        if (!TextUtils.isEmpty(str) && new File(str).exists()) {
            return getBitmap(str);
        }
        return null;
    }

    private static Bitmap getBitmap(String str) {
        if (TextUtils.isEmpty(str)) {
            return null;
        }
        if (sBitmapPool.containsKey(str)) {
            SoftReference<Bitmap> softReference = sBitmapPool.get(str);
            if (softReference.get() != null) {
                return softReference.get();
            }
        }
        try {
            Bitmap bitmapDecodeFile = BitmapFactory.decodeFile(str);
            if (bitmapDecodeFile != null) {
                sBitmapPool.put(str, new SoftReference<>(bitmapDecodeFile));
                return bitmapDecodeFile;
            }
        } catch (Exception unused) {
        }
        return null;
    }

    public static String getFramePath(String str, String str2, int i) {
        return str + str2 + File.separator + getFrameName(str2, i);
    }

    private static String getFrameName(String str, int i) {
        return String.format(FRAME_NAME_PREFIX, str, Integer.valueOf(i));
    }

    public static class MD5 {
        public static String getMD5Str(String str) {
            try {
                MessageDigest messageDigest = MessageDigest.getInstance("MD5");
                messageDigest.reset();
                messageDigest.update(str.getBytes("UTF-8"));
                byte[] bArrDigest = messageDigest.digest();
                StringBuffer stringBuffer = new StringBuffer();
                for (int i = 0; i < bArrDigest.length; i++) {
                    if (Integer.toHexString(bArrDigest[i] & 255).length() == 1) {
                        stringBuffer.append("0").append(Integer.toHexString(bArrDigest[i] & 255));
                    } else {
                        stringBuffer.append(Integer.toHexString(bArrDigest[i] & 255));
                    }
                }
                return stringBuffer.toString();
            } catch (UnsupportedEncodingException e) {
                throw new RuntimeException(e);
            } catch (NoSuchAlgorithmException e2) {
                throw new RuntimeException(e2);
            }
        }

        public static String getMD5Str2(String str) {
            try {
                MessageDigest messageDigest = MessageDigest.getInstance("MD5");
                messageDigest.reset();
                messageDigest.update(str.getBytes());
                return new BigInteger(1, messageDigest.digest()).toString(16);
            } catch (NoSuchAlgorithmException e) {
                e.printStackTrace();
                return "";
            }
        }

        public static String stringMD5(String str) {
            try {
                MessageDigest messageDigest = MessageDigest.getInstance("MD5");
                messageDigest.update(str.getBytes());
                return byteArrayToHex(messageDigest.digest());
            } catch (NoSuchAlgorithmException unused) {
                return null;
            }
        }

        public static String byteArrayToHex(byte[] bArr) {
            char[] cArr = {'0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F'};
            char[] cArr2 = new char[bArr.length * 2];
            int i = 0;
            for (byte b : bArr) {
                int i2 = i + 1;
                cArr2[i] = cArr[(b >>> 4) & 15];
                i += 2;
                cArr2[i2] = cArr[b & Ascii.SI];
            }
            return new String(cArr2).toLowerCase();
        }
    }
}
