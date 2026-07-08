package com.parse;

import com.amazonaws.util.DateUtils;
import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;
import java.util.SimpleTimeZone;
import org.apache.commons.lang3.time.TimeZones;

/* JADX INFO: loaded from: classes5.dex */
class ParseImpreciseDateFormat {
    private static final ParseImpreciseDateFormat INSTANCE = new ParseImpreciseDateFormat();
    private static final String TAG = "ParseDateFormat";
    private final DateFormat dateFormat;
    private final Object lock = new Object();

    public static ParseImpreciseDateFormat getInstance() {
        return INSTANCE;
    }

    private ParseImpreciseDateFormat() {
        SimpleDateFormat simpleDateFormat = new SimpleDateFormat(DateUtils.ALTERNATE_ISO8601_DATE_PATTERN, Locale.US);
        simpleDateFormat.setTimeZone(new SimpleTimeZone(0, TimeZones.GMT_ID));
        this.dateFormat = simpleDateFormat;
    }

    Date parse(String str) {
        Date date;
        synchronized (this.lock) {
            try {
                try {
                    date = this.dateFormat.parse(str);
                } catch (java.text.ParseException e) {
                    PLog.e(TAG, "could not parse date: " + str, e);
                    return null;
                }
            } catch (Throwable th) {
                throw th;
            }
        }
        return date;
    }

    String format(Date date) {
        String str;
        synchronized (this.lock) {
            str = this.dateFormat.format(date);
        }
        return str;
    }
}
