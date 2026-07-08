package sfs2x.client.core;

/* JADX INFO: loaded from: classes7.dex */
public interface IDispatchable {
    void addEventListener(String str, IEventListener iEventListener);

    EventDispatcher getDispatcher();
}
