package com.elex.chatservice.view.banner;

import android.content.Context;
import android.graphics.Paint;
import android.util.AttributeSet;
import android.widget.TextView;
import com.facebook.internal.security.CertificateUtil;

/* JADX INFO: loaded from: classes3.dex */
public class TimeTextView extends TextView implements Runnable {
    Paint mPaint;
    private long mday;
    private long mhour;
    private long mmin;
    private long msecond;
    private boolean run;
    private int[] times;

    public TimeTextView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.run = false;
        this.mPaint = new Paint();
    }

    public TimeTextView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.run = false;
        this.mPaint = new Paint();
    }

    public TimeTextView(Context context) {
        super(context);
        this.run = false;
    }

    public int[] getTimes() {
        return this.times;
    }

    public void setTimes(int[] iArr) {
        this.times = iArr;
        this.mday = iArr[0];
        this.mhour = iArr[1];
        this.mmin = iArr[2];
        this.msecond = iArr[3];
    }

    private void ComputeTime() {
        long j = this.msecond - 1;
        this.msecond = j;
        if (j < 0) {
            long j2 = this.mmin - 1;
            this.mmin = j2;
            this.msecond = 59L;
            if (j2 < 0) {
                this.mmin = 59L;
                long j3 = this.mhour - 1;
                this.mhour = j3;
                if (j3 < 0) {
                    this.mhour = 59L;
                    this.mday--;
                }
            }
        }
    }

    public boolean isRun() {
        return this.run;
    }

    public void setRun(boolean z) {
        this.run = z;
    }

    private static String getTimeStr(long j) {
        if (j < 10 && j >= 0) {
            return "0" + j;
        }
        return "" + j;
    }

    @Override // java.lang.Runnable
    public void run() {
        this.run = true;
        ComputeTime();
        String str = "";
        if (this.mday > 0) {
            str = "" + this.mday + "d ";
        }
        setText(str + getTimeStr(this.mhour) + CertificateUtil.DELIMITER + getTimeStr(this.mmin) + CertificateUtil.DELIMITER + getTimeStr(this.msecond));
        if (this.mday <= 0 && this.mhour == 0 && this.mmin == 0 && this.msecond == 0) {
            return;
        }
        postDelayed(this, 1000L);
    }
}
