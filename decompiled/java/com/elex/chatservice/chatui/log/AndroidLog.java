package com.elex.chatservice.chatui.log;

import android.util.Log;
import com.elex.chatservice.chatui.mamager.COKPackageManager;
import com.elex.chatservice.chatui.mamager.UIManager;

/* JADX INFO: loaded from: classes.dex */
public class AndroidLog implements ILog {
    private static final String TAG = "AndroidLog";
    private int level = 7;
    private final ILog log = DotLog.getInstance();

    @Override // com.elex.chatservice.chatui.log.ILog
    public String getName() {
        return TAG;
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void setLevel(int i) {
        try {
            COKPackageManager.isInner(UIManager.getContext());
        } catch (Exception unused) {
        }
        this.level = i;
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public int getLevel() {
        return this.level;
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void v(String str, String str2) {
        if (this.level <= 2) {
            Log.v(str, str2);
        }
        ILog iLog = this.log;
        if (iLog != null) {
            iLog.v(str, str2);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void v(String str, String str2, Throwable th) {
        if (this.level <= 2) {
            Log.v(str, str2, th);
        }
        ILog iLog = this.log;
        if (iLog != null) {
            iLog.v(str, str2, th);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void d(String str, String str2) {
        if (this.level <= 3) {
            Log.d(str, str2);
        }
        ILog iLog = this.log;
        if (iLog != null) {
            iLog.d(str, str2);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void d(String str, String str2, Throwable th) {
        if (this.level <= 3) {
            Log.d(str, str2, th);
        }
        ILog iLog = this.log;
        if (iLog != null) {
            iLog.d(str, str2, th);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void i(String str, String str2) {
        if (this.level <= 4) {
            Log.i(str, str2);
        }
        ILog iLog = this.log;
        if (iLog != null) {
            iLog.i(str, str2);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void i(String str, String str2, Throwable th) {
        if (this.level <= 4) {
            Log.i(str, str2, th);
        }
        ILog iLog = this.log;
        if (iLog != null) {
            iLog.i(str, str2);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void w(String str, String str2) {
        if (this.level <= 5) {
            Log.w(str, str2);
        }
        ILog iLog = this.log;
        if (iLog != null) {
            iLog.w(str, str2);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void w(String str, String str2, Throwable th) {
        if (this.level <= 5) {
            Log.w(str, str2, th);
        }
        ILog iLog = this.log;
        if (iLog != null) {
            iLog.w(str, str2, th);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void w(String str, Throwable th) {
        if (this.level <= 5) {
            Log.w(str, th);
        }
        ILog iLog = this.log;
        if (iLog != null) {
            iLog.w(str, th);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void e(String str, String str2) {
        if (this.level <= 6) {
            Log.e(str, str2);
        }
        ILog iLog = this.log;
        if (iLog != null) {
            iLog.e(str, str2);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void e(String str, String str2, Throwable th) {
        if (this.level <= 6) {
            Log.e(str, str2, th);
        }
        ILog iLog = this.log;
        if (iLog != null) {
            iLog.e(str, str2, th);
        }
    }

    @Override // com.elex.chatservice.chatui.log.ILog
    public void wtf(String str, String str2) {
        if (this.level <= 6) {
            Log.wtf(str, str2);
        }
        ILog iLog = this.log;
        if (iLog != null) {
            iLog.wtf(str, str2);
        }
    }
}
