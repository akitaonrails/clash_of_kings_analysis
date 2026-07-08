package com.elex.chatservice.net;

import com.elex.chatservice.model.TimeManager;
import com.facebook.internal.security.CertificateUtil;
import java.io.Serializable;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class StandaloneServerInfo implements Serializable {
    private static final long serialVersionUID = -8642074625225319216L;
    public String address;
    public double delay;
    public long firstTestTime;
    public long lastErrorTime;
    public long lastTestTime;
    public double loss;
    public String port;
    public String protocol;
    public int testCount;

    public StandaloneServerInfo(String str, String str2, String str3) {
        this.protocol = str;
        this.address = str2;
        this.port = str3;
    }

    public void initTestInfo() {
        this.firstTestTime = TimeManager.getInstance().getCurrentTimeMS();
        this.lastTestTime = TimeManager.getInstance().getCurrentTimeMS();
        this.testCount = 1;
    }

    public boolean equalTo(StandaloneServerInfo standaloneServerInfo) {
        return standaloneServerInfo.address.equals(this.address) && standaloneServerInfo.protocol.equals(this.protocol) && standaloneServerInfo.port.equals(this.port);
    }

    public void updateTestResult(StandaloneServerInfo standaloneServerInfo) {
        this.lastTestTime = TimeManager.getInstance().getCurrentTimeMS();
        if (!isTestTooOld()) {
            double d = this.loss;
            int i = this.testCount;
            this.loss = ((d * ((double) i)) + standaloneServerInfo.loss) / ((double) (i + 1));
            double d2 = this.delay;
            if (d2 == -1.0d && standaloneServerInfo.delay == -1.0d) {
                this.delay = -1.0d;
            } else if (d2 == -1.0d) {
                this.delay = standaloneServerInfo.delay;
            } else {
                double d3 = standaloneServerInfo.delay;
                if (d3 != -1.0d) {
                    this.delay = ((d2 * ((double) i)) + d3) / ((double) (i + 1));
                }
            }
            this.testCount = i + 1;
            return;
        }
        this.loss = standaloneServerInfo.loss;
        this.delay = standaloneServerInfo.delay;
        this.testCount = 1;
        this.firstTestTime = TimeManager.getInstance().getCurrentTimeMS();
    }

    public boolean isTestTooOld() {
        long j = WebSocketManager.getInstance().networkOptimizationTimeout * 1000;
        long currentTimeMS = TimeManager.getInstance().getCurrentTimeMS() - this.firstTestTime;
        if (j == 0) {
            j = 432000000;
        }
        return currentTimeMS > j;
    }

    public boolean isConnectionErrorRecently() {
        long currentTimeMS = TimeManager.getInstance().getCurrentTimeMS();
        long j = this.lastErrorTime;
        long j2 = currentTimeMS - j;
        return (j2 > 0 && j2 <= 120000) || j > this.lastTestTime;
    }

    public String toString() {
        String str = "";
        if (this.delay == 0.0d && this.firstTestTime == 0 && this.lastTestTime == 0) {
            StringBuilder sb = new StringBuilder();
            sb.append(this.address);
            sb.append(" ");
            sb.append(this.protocol);
            sb.append(CertificateUtil.DELIMITER);
            sb.append(this.port);
            if (this.lastErrorTime > 0) {
                str = " lastErrorTime=" + this.lastErrorTime;
            }
            sb.append(str);
            return sb.toString();
        }
        if (this.testCount == 0 && this.firstTestTime == 0 && this.lastTestTime == 0) {
            StringBuilder sb2 = new StringBuilder();
            sb2.append(this.address);
            sb2.append(" ");
            sb2.append(this.protocol);
            sb2.append(CertificateUtil.DELIMITER);
            sb2.append(this.port);
            sb2.append(" loss=");
            sb2.append(Math.round(this.loss));
            sb2.append("% avgDelay=");
            sb2.append(Math.round(this.delay));
            sb2.append("ms");
            if (this.lastErrorTime > 0) {
                str = " lastErrorTime=" + this.lastErrorTime;
            }
            sb2.append(str);
            return sb2.toString();
        }
        StringBuilder sb3 = new StringBuilder();
        sb3.append(this.address);
        sb3.append(" ");
        sb3.append(this.protocol);
        sb3.append(CertificateUtil.DELIMITER);
        sb3.append(this.port);
        sb3.append(" loss=");
        sb3.append(Math.round(this.loss));
        sb3.append("% avgDelay=");
        sb3.append(Math.round(this.delay));
        sb3.append("ms testCnt=");
        sb3.append(this.testCount);
        sb3.append(" firstTestTime=");
        sb3.append(this.firstTestTime);
        sb3.append(" lastTestTime=");
        sb3.append(this.lastTestTime);
        if (this.lastErrorTime > 0) {
            str = " lastErrorTime=" + this.lastErrorTime;
        }
        sb3.append(str);
        return sb3.toString();
    }

    public boolean isValid() {
        return StringUtils.isNotEmpty(this.protocol) && StringUtils.isNotEmpty(this.address) && StringUtils.isNotEmpty(this.port);
    }
}
