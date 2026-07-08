package com.elex.chatservice.chatui.time;

import com.facebook.internal.security.CertificateUtil;
import java.util.Calendar;
import java.util.Date;

/* JADX INFO: loaded from: classes.dex */
public class TimeHelper {
    private static final int SECONDS_PER_DAY = 86400;
    private static final int SECONDS_PER_HOUR = 3600;
    private static final int SECONDS_PER_MINUTE = 60;

    public static boolean isSameDay(long j, long j2) {
        return getDate(j) == getDate(j2);
    }

    public static int getDate(long j) {
        Calendar calendar = Calendar.getInstance();
        calendar.setTime(new Date(j));
        return calendar.get(5);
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
