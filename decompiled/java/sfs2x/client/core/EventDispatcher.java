package sfs2x.client.core;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/* JADX INFO: loaded from: classes7.dex */
public class EventDispatcher {
    private Map<String, List<IEventListener>> listeners = new HashMap();
    private Logger log = LoggerFactory.getLogger(getClass());
    private Object target;

    public EventDispatcher(Object obj) {
        this.target = obj;
    }

    public void addEventListener(String str, IEventListener iEventListener) {
        List<IEventListener> arrayList = this.listeners.get(str);
        if (arrayList == null) {
            arrayList = new ArrayList<>();
            this.listeners.put(str, arrayList);
        }
        if (arrayList.contains(iEventListener)) {
            return;
        }
        arrayList.add(iEventListener);
    }

    public void removeEventListener(String str, IEventListener iEventListener) {
        List<IEventListener> list = this.listeners.get(str);
        if (list == null) {
            return;
        }
        list.remove(iEventListener);
    }

    public void dispatchEvent(BaseEvent baseEvent) {
        List<IEventListener> list = this.listeners.get(baseEvent.getType());
        if (list == null) {
            return;
        }
        baseEvent.setTarget(this.target);
        if (this.log.isDebugEnabled()) {
            this.log.debug("Dispatching event " + baseEvent.getType() + " to " + list.size() + " listeners");
        }
        try {
            Iterator<IEventListener> it = list.iterator();
            while (it.hasNext()) {
                it.next().dispatch(baseEvent);
            }
        } catch (Exception e) {
            this.log.error("Error dispatching event " + baseEvent.getType() + " :" + e.getLocalizedMessage());
            e.printStackTrace();
        }
    }

    public void removeAll() {
        this.listeners.clear();
    }
}
