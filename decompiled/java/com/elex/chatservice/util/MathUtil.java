package com.elex.chatservice.util;

import com.google.android.gms.ads.RequestConfiguration;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.text.DecimalFormat;

/* JADX INFO: loaded from: classes3.dex */
public class MathUtil {
    public static int random(int i, int i2) {
        return (int) Math.round(((double) i) + (Math.random() * ((double) (i2 - i))));
    }

    public static int randomPow(int i, int i2, int i3) {
        return (int) Math.round(((double) i) + (Math.pow(Math.random(), i3) * ((double) (i2 - i))));
    }

    public static String getFormatNumber(int i) {
        return new DecimalFormat("###,###").format(i);
    }

    public static String getRoundFormatNumber(int i) {
        String str;
        int iRound;
        if (i >= 0) {
            str = "";
        } else {
            i = -i;
            str = "-";
        }
        if (i >= 0 && i < 1000) {
            return str + i;
        }
        if (i >= 1000 && i < 1000000) {
            int iRound2 = Math.round((float) (((double) i) / 1000.0d));
            if (iRound2 > 0) {
                return str + iRound2 + "K";
            }
        } else if (i >= 1000000 && i < 1000000000) {
            int iRound3 = Math.round((float) (((double) i) / 1000000.0d));
            if (iRound3 > 0) {
                return str + iRound3 + "M";
            }
        } else if (i >= 1000000000 && (iRound = Math.round((float) (((double) i) / 1.0E9d))) > 0) {
            return str + iRound + RequestConfiguration.MAX_AD_CONTENT_RATING_G;
        }
        return str + i;
    }

    public static int parseInt(String str) {
        return parseInt(str, -1);
    }

    public static int parseInt(String str, int i) {
        try {
            return Integer.parseInt(str);
        } catch (Exception unused) {
            return i;
        }
    }

    public static String md5(String str) {
        try {
            byte[] bArrDigest = MessageDigest.getInstance("MD5").digest(str.getBytes());
            StringBuffer stringBuffer = new StringBuffer();
            for (byte b : bArrDigest) {
                String hexString = Integer.toHexString(b & 255);
                if (hexString.length() == 1) {
                    stringBuffer.append(0);
                }
                stringBuffer.append(hexString);
            }
            return stringBuffer.toString();
        } catch (NoSuchAlgorithmException e) {
            e.printStackTrace();
            return null;
        }
    }
}
