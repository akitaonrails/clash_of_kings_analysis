package net.aihelp.core.net.mqtt.hawtdispatch;

import java.util.HashSet;
import java.util.LinkedList;

/* JADX INFO: loaded from: classes6.dex */
public class EventAggregators {
    public static final EventAggregator<Integer, Integer> INTEGER_ADD = new EventAggregator<Integer, Integer>() { // from class: net.aihelp.core.net.mqtt.hawtdispatch.EventAggregators.1
        @Override // net.aihelp.core.net.mqtt.hawtdispatch.EventAggregator
        public Integer mergeEvent(Integer num, Integer num2) {
            return num == null ? num2 : Integer.valueOf(num.intValue() + num2.intValue());
        }

        @Override // net.aihelp.core.net.mqtt.hawtdispatch.EventAggregator
        public Integer mergeEvents(Integer num, Integer num2) {
            return Integer.valueOf(num.intValue() + num2.intValue());
        }
    };
    public static final EventAggregator<Long, Long> LONG_ADD = new EventAggregator<Long, Long>() { // from class: net.aihelp.core.net.mqtt.hawtdispatch.EventAggregators.2
        @Override // net.aihelp.core.net.mqtt.hawtdispatch.EventAggregator
        public Long mergeEvent(Long l, Long l2) {
            return l == null ? l2 : Long.valueOf(l.longValue() + l2.longValue());
        }

        @Override // net.aihelp.core.net.mqtt.hawtdispatch.EventAggregator
        public Long mergeEvents(Long l, Long l2) {
            return Long.valueOf(l.longValue() + l2.longValue());
        }
    };
    public static final EventAggregator<Integer, Integer> INTEGER_OR = new EventAggregator<Integer, Integer>() { // from class: net.aihelp.core.net.mqtt.hawtdispatch.EventAggregators.3
        @Override // net.aihelp.core.net.mqtt.hawtdispatch.EventAggregator
        public Integer mergeEvent(Integer num, Integer num2) {
            return num == null ? num2 : Integer.valueOf(num.intValue() | num2.intValue());
        }

        @Override // net.aihelp.core.net.mqtt.hawtdispatch.EventAggregator
        public Integer mergeEvents(Integer num, Integer num2) {
            return Integer.valueOf(num.intValue() | num2.intValue());
        }
    };
    public static final EventAggregator<Long, Long> LONG_OR = new EventAggregator<Long, Long>() { // from class: net.aihelp.core.net.mqtt.hawtdispatch.EventAggregators.4
        @Override // net.aihelp.core.net.mqtt.hawtdispatch.EventAggregator
        public Long mergeEvent(Long l, Long l2) {
            if (l == null) {
                return l2;
            }
            return Long.valueOf(l2.longValue() | l.longValue());
        }

        @Override // net.aihelp.core.net.mqtt.hawtdispatch.EventAggregator
        public Long mergeEvents(Long l, Long l2) {
            return Long.valueOf(l2.longValue() | l.longValue());
        }
    };

    public static <T> EventAggregator<T, LinkedList<T>> linkedList() {
        return new OrderedEventAggregator<T, LinkedList<T>>() { // from class: net.aihelp.core.net.mqtt.hawtdispatch.EventAggregators.5
            @Override // net.aihelp.core.net.mqtt.hawtdispatch.EventAggregator
            public LinkedList<T> mergeEvent(LinkedList<T> linkedList, T t) {
                if (linkedList == null) {
                    linkedList = new LinkedList<>();
                }
                linkedList.add(t);
                return linkedList;
            }

            @Override // net.aihelp.core.net.mqtt.hawtdispatch.EventAggregator
            public LinkedList<T> mergeEvents(LinkedList<T> linkedList, LinkedList<T> linkedList2) {
                linkedList.addAll(linkedList2);
                return linkedList;
            }
        };
    }

    public static <T> EventAggregator<T, HashSet<T>> hashSet() {
        return new EventAggregator<T, HashSet<T>>() { // from class: net.aihelp.core.net.mqtt.hawtdispatch.EventAggregators.6
            public boolean ordered() {
                return false;
            }

            @Override // net.aihelp.core.net.mqtt.hawtdispatch.EventAggregator
            public HashSet<T> mergeEvent(HashSet<T> hashSet, T t) {
                if (hashSet == null) {
                    hashSet = new HashSet<>();
                }
                hashSet.add(t);
                return hashSet;
            }

            @Override // net.aihelp.core.net.mqtt.hawtdispatch.EventAggregator
            public HashSet<T> mergeEvents(HashSet<T> hashSet, HashSet<T> hashSet2) {
                hashSet.addAll(hashSet2);
                return hashSet;
            }
        };
    }
}
