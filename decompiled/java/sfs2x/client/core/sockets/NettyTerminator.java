package sfs2x.client.core.sockets;

import java.util.Timer;
import java.util.TimerTask;
import org.jboss.netty.bootstrap.ClientBootstrap;

/* JADX INFO: loaded from: classes7.dex */
public final class NettyTerminator extends TimerTask {
    private ClientBootstrap cb;
    private final Timer timer;

    public NettyTerminator(ClientBootstrap clientBootstrap) {
        this.cb = clientBootstrap;
        Timer timer = new Timer(false);
        this.timer = timer;
        timer.schedule(this, 2500L);
    }

    @Override // java.util.TimerTask, java.lang.Runnable
    public void run() {
        this.cb.releaseExternalResources();
        this.timer.cancel();
    }
}
