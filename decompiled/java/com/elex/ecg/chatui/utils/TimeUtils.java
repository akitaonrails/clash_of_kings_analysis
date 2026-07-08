package com.elex.ecg.chatui.utils;

import com.elex.chatservice.model.TimeManager;
import com.facebook.internal.security.CertificateUtil;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/* JADX INFO: loaded from: classes3.dex */
public class TimeUtils {
    private static final int SECONDS_PER_DAY = 86400;
    private static final int SECONDS_PER_HOUR = 3600;
    private static final int SECONDS_PER_MINUTE = 60;

    private static Date getUtcDate(long j) {
        return new Date(j);
    }

    public static String getTime(long j) {
        return new SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.getDefault()).format(getUtcDate(j));
    }

    public static String geTimeYMD(long j) {
        return new SimpleDateFormat("yyyy-MM-dd", Locale.getDefault()).format(getUtcDate(j));
    }

    public static String getTimeHM(long j) {
        return new SimpleDateFormat("HH:mm", Locale.getDefault()).format(getUtcDate(j));
    }

    public static String getTimeToShow(long j) {
        if (TimeManager.getInstance().isToday((int) j)) {
            return getTimeHM(j);
        }
        return getTime(j);
    }

    public static String formatDuration(long j) {
        int i;
        StringBuffer stringBuffer = new StringBuffer();
        long j2 = j % 1000;
        int iFloor = (int) Math.floor(j / 1000);
        if (iFloor >= 86400) {
            iFloor -= (iFloor / 86400) * 86400;
        }
        int i2 = 0;
        if (iFloor >= 3600) {
            i = iFloor / 3600;
            iFloor -= i * 3600;
        } else {
            i = 0;
        }
        if (iFloor >= 60) {
            i2 = iFloor / 60;
            iFloor -= i2 * 60;
        }
        stringBuffer.append(format(i)).append(CertificateUtil.DELIMITER).append(format(i2)).append(CertificateUtil.DELIMITER).append(format(iFloor));
        return stringBuffer.toString();
    }

    private static String format(int i) {
        StringBuilder sb;
        if (i < 1) {
            return "00";
        }
        if (i < 10) {
            sb = new StringBuilder("0");
            sb.append(i);
        } else {
            sb = new StringBuilder();
            sb.append(i);
            sb.append("");
        }
        return sb.toString();
    }
}
