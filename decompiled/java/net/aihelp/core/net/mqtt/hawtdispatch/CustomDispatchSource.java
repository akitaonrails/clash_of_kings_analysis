package net.aihelp.core.net.mqtt.hawtdispatch;

/* JADX INFO: loaded from: classes6.dex */
public interface CustomDispatchSource<Event, MergedEvent> extends DispatchSource {
    MergedEvent getData();

    void merge(Event event);
}
