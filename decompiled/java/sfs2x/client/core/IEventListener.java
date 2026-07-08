package sfs2x.client.core;

import com.smartfoxserver.v2.exceptions.SFSException;

/* JADX INFO: loaded from: classes7.dex */
@FunctionalInterface
public interface IEventListener {
    void dispatch(BaseEvent baseEvent) throws SFSException;
}
