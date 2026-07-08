package sfs2x.client.util;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.Timer;
import java.util.TimerTask;
import sfs2x.client.SmartFox;
import sfs2x.client.requests.PingPongRequest;

/* JADX INFO: loaded from: classes7.dex */
public class LagMonitor {
    private final int interval;
    private volatile boolean isPollRunning;
    private volatile long lastReqTime;
    private Timer pollTimer;
    private final int queueSize;
    private final SmartFox sfs;
    private final List<Integer> valueQueue;

    public LagMonitor(SmartFox smartFox) {
        this(smartFox, 4, 10);
    }

    public LagMonitor(SmartFox smartFox, int i) {
        this(smartFox, i, 10);
    }

    public LagMonitor(SmartFox smartFox, int i, int i2) {
        this.isPollRunning = false;
        i = i < 1 ? 1 : i;
        this.sfs = smartFox;
        this.valueQueue = new ArrayList(i2);
        this.interval = i * 1000;
        this.queueSize = i2;
    }

    public void start() {
        if (isRunning().booleanValue()) {
            return;
        }
        Timer timer = new Timer();
        this.pollTimer = timer;
        timer.scheduleAtFixedRate(new PollTimerTask(), 0L, this.interval);
        this.isPollRunning = true;
    }

    public void stop() {
        if (isRunning().booleanValue()) {
            Timer timer = this.pollTimer;
            if (timer != null) {
                timer.cancel();
                this.pollTimer = null;
            }
            this.valueQueue.clear();
        }
    }

    public Boolean isRunning() {
        return Boolean.valueOf(this.isPollRunning);
    }

    public synchronized int onPingPong() {
        int iCurrentTimeMillis = (int) (System.currentTimeMillis() - this.lastReqTime);
        if (this.valueQueue.size() >= this.queueSize) {
            this.valueQueue.remove(0);
        }
        this.valueQueue.add(Integer.valueOf(iCurrentTimeMillis));
        return getAveragePingTime();
    }

    public synchronized int getLastPingTime() {
        if (this.valueQueue.size() <= 0) {
            return 0;
        }
        return this.valueQueue.get(r0.size() - 1).intValue();
    }

    public synchronized int getAveragePingTime() {
        int iIntValue = 0;
        if (this.valueQueue.size() == 0) {
            return 0;
        }
        Iterator<Integer> it = this.valueQueue.iterator();
        while (it.hasNext()) {
            iIntValue += it.next().intValue();
        }
        return iIntValue / this.valueQueue.size();
    }

    class PollTimerTask extends TimerTask {
        PollTimerTask() {
        }

        @Override // java.util.TimerTask, java.lang.Runnable
        public void run() {
            LagMonitor.this.lastReqTime = System.currentTimeMillis();
            LagMonitor.this.sfs.send(new PingPongRequest());
        }
    }
}
