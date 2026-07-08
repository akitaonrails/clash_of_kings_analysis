package com.elex.chatservice.model;

import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ntptime.TrueTime;
import com.elex.chatservice.util.LogUtil;
import com.facebook.internal.security.CertificateUtil;
import com.google.android.gms.nearby.messages.Strategy;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.Locale;
import okhttp3.internal.connection.RealConnection;

/* JADX INFO: loaded from: classes3.dex */
public class TimeManager {
    private static TimeManager instance;
    private long localBaseTime;
    private long serverBaseTime;
    private int timeZoneOffset;

    public static long getTimeInMS(long j) {
        return j < RealConnection.IDLE_CONNECTION_HEALTHY_NS ? j * 1000 : j;
    }

    private TimeManager() {
    }

    public static TimeManager getInstance() {
        if (instance == null) {
            instance = new TimeManager();
        }
        return instance;
    }

    public void setServerBaseTime(int i, int i2) {
        this.serverBaseTime = ((long) i) * 1000;
        this.localBaseTime = System.currentTimeMillis();
        this.timeZoneOffset = i2 * 3600;
    }

    public int getCurrentTime() {
        return (int) Math.round(getCurrentTimeMS() / 1000);
    }

    public long getCurrentTimeMS() {
        if (SwitchManager.isEnable(Constant.CHAT_OPT_LOG_EVENT_TOGGLE) && TrueTime.isInitialized()) {
            return TrueTime.nowMS();
        }
        if (SwitchManager.isEnable(Constant.CHAT_OPT_SERVER_TIME)) {
            return System.currentTimeMillis();
        }
        return (this.serverBaseTime + System.currentTimeMillis()) - this.localBaseTime;
    }

    public int getTimeOffset() {
        Calendar calendar = Calendar.getInstance(Locale.getDefault());
        return (calendar.get(15) + calendar.get(16)) / 1000;
    }

    public int getCurrentLocalTime() {
        return getCurrentTime() + this.timeZoneOffset;
    }

    public int getCurrentHour() {
        try {
            return Calendar.getInstance().get(11);
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public boolean isToday(int i) {
        Calendar calendar = Calendar.getInstance();
        calendar.setTime(getDate(i));
        int i2 = calendar.get(5);
        calendar.setTime(new Date(getCurrentTimeMS()));
        return i2 == calendar.get(5);
    }

    private static Date getDate(int i) {
        return new Date(((long) i) * 1000);
    }

    public static String getTimeYMDHM(int i) {
        return new SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.getDefault()).format(getDate(i));
    }

    public static String getTimeYMDHMS(int i) {
        return new SimpleDateFormat("yyyy-MM-dd HH-mm-ss", Locale.getDefault()).format(getDate(i));
    }

    public static String getTimeMDHM(int i) {
        return new SimpleDateFormat("MM-dd HH:mm", Locale.getDefault()).format(getDate(i));
    }

    public static String getSendTimeYMD(int i) {
        return new SimpleDateFormat("yyyy-MM-dd", Locale.getDefault()).format(getDate(i));
    }

    public static String getSendTimeHM(int i) {
        return new SimpleDateFormat("HH:mm", Locale.getDefault()).format(getDate(i));
    }

    public static boolean isLastYear(int i) {
        Calendar calendar = Calendar.getInstance();
        calendar.setTime(getDate(i));
        int i2 = calendar.get(1);
        calendar.setTime(new Date(System.currentTimeMillis()));
        return i2 < calendar.get(1);
    }

    public static boolean isInValidTime(long j) {
        return isInValidTime(getTimeInS(j));
    }

    public static boolean isInValidTime(int i) {
        Calendar calendar = Calendar.getInstance();
        calendar.setTime(getDate(i));
        return calendar.get(1) < 2010;
    }

    public static String getReadableTime(long j) {
        return getReadableTime(getTimeInS(j));
    }

    public static String getNearByReadableTime(long j) {
        return getTimeYMDHM(getTimeInS(j));
    }

    public static int getTimeInS(long j) {
        if (j > 9999999999L) {
            return Double.valueOf(Math.floor(j / 1000)).intValue();
        }
        return Long.valueOf(j).intValue();
    }

    public static String getRecycleTime(long j) {
        int timeInS = (getTimeInS(j) + 2592000) - getInstance().getCurrentTime();
        if (timeInS <= 0) {
            return "";
        }
        int i = (timeInS / Strategy.TTL_SECONDS_MAX) + 1;
        if (i > 30) {
            i = 30;
        }
        if (i > 1) {
            return LanguageManager.getLangByKey(LanguageKeys.TIP_RECYCLE_TIME, "" + i);
        }
        return LanguageManager.getLangByKey(LanguageKeys.TIP_RECYCLE_TIME_2, "" + i);
    }

    private static int getHourTime(int i) {
        if (i > 3600) {
            return i / 3600;
        }
        return 0;
    }

    private static int getMinTime(int i) {
        if (i > 60) {
            return i / 60;
        }
        return 0;
    }

    private static String getInHourTime(int i) {
        String str;
        if (i > 60) {
            str = "" + getMinTime(i) + CertificateUtil.DELIMITER;
        } else {
            str = "0:";
        }
        return str + (i % 60);
    }

    private static String getInDayTime(int i) {
        if (i > 3600) {
            return ("" + getHourTime(i)) + CertificateUtil.DELIMITER + getInHourTime(i % 3600);
        }
        return getInHourTime(i);
    }

    public static String getBannerTime(int i) {
        if (i >= 86400) {
            return ((i / Strategy.TTL_SECONDS_MAX) + "d") + " " + getInDayTime(i % Strategy.TTL_SECONDS_MAX);
        }
        return getInDayTime(i);
    }

    public static String getReadableTime(int i) {
        String str;
        int currentTime = getInstance().getCurrentTime() - i;
        if (currentTime >= 172800) {
            if (isLastYear(i)) {
                return getTimeYMDHM(i);
            }
            return getTimeMDHM(i);
        }
        if (currentTime >= 86400) {
            str = "" + (currentTime / Strategy.TTL_SECONDS_MAX) + LanguageManager.getLangByKey(LanguageKeys.TIME_DAY);
        } else if (currentTime >= 3600) {
            str = "" + (currentTime / 3600) + LanguageManager.getLangByKey("105591");
        } else if (currentTime >= 60) {
            str = "" + (currentTime / 60) + LanguageManager.getLangByKey(LanguageKeys.TIME_MIN);
        } else {
            str = "1" + LanguageManager.getLangByKey(LanguageKeys.TIME_MIN);
        }
        return str + " " + LanguageManager.getLangByKey(LanguageKeys.TIME_BEFORE);
    }

    public static String getAudioLength(double d) {
        String str;
        String str2;
        int iFloor = (int) Math.floor(d / 1000.0d);
        if (iFloor == 0) {
            iFloor = 1;
        }
        int iFloor2 = (int) Math.floor(iFloor / 3600);
        int iFloor3 = (int) Math.floor(iFloor / 60);
        int i = iFloor % 60;
        StringBuilder sb = new StringBuilder();
        String str3 = "";
        if (iFloor2 > 0) {
            str = iFloor2 + "h";
        } else {
            str = "";
        }
        sb.append(str);
        if (iFloor3 > 0) {
            str2 = iFloor3 + "′";
        } else {
            str2 = "";
        }
        sb.append(str2);
        if (i > 0) {
            str3 = i + "″";
        }
        sb.append(str3);
        return sb.toString();
    }

    public static String time2Section(double d, double[] dArr, int i) {
        double d2;
        double d3;
        String strReplaceAll;
        if (d <= 0.0d) {
            return "invalid";
        }
        int i2 = 0;
        while (true) {
            if (i2 >= dArr.length - 1) {
                d2 = 0.0d;
                d3 = 0.0d;
                break;
            }
            d2 = dArr[i2];
            double d4 = i;
            if (d >= d2 * d4) {
                d3 = dArr[i2 + 1];
                if (d < d4 * d3) {
                    break;
                }
            }
            i2++;
        }
        if (d2 != 0.0d || d3 != 0.0d) {
            strReplaceAll = "[" + d2 + ", " + d3 + ")";
        } else {
            strReplaceAll = "[" + dArr[dArr.length - 1] + ", ∞)";
        }
        try {
            strReplaceAll = strReplaceAll.replaceAll("\\.0,", ",");
            return strReplaceAll.replaceAll("\\.0\\)", ")");
        } catch (Exception e) {
            LogUtil.printException(e);
            return strReplaceAll;
        }
    }
}
