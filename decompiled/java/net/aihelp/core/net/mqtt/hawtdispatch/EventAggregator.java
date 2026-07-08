package net.aihelp.core.net.mqtt.hawtdispatch;

/* JADX INFO: loaded from: classes6.dex */
public interface EventAggregator<Event, MergedEvent> {
    MergedEvent mergeEvent(MergedEvent mergedevent, Event event);

    MergedEvent mergeEvents(MergedEvent mergedevent, MergedEvent mergedevent2);
}
