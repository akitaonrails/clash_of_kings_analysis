package com.elex.chatservice.util;

import java.text.SimpleDateFormat;
import java.util.Calendar;

/* JADX INFO: loaded from: classes3.dex */
public class DateUtil {
    public static String getDateYMDHMStr(long j) {
        Calendar calendar = Calendar.getInstance();
        calendar.setTimeInMillis(j);
        return new SimpleDateFormat("yyyy-MM-dd hh:mm").format(calendar.getTime());
    }
}
