package org.jboss.netty.handler.timeout;

import org.jboss.netty.channel.ChannelEvent;

/* JADX INFO: loaded from: classes7.dex */
public interface IdleStateEvent extends ChannelEvent {
    long getLastActivityTimeMillis();

    IdleState getState();
}
