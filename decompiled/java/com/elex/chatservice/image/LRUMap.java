package com.elex.chatservice.image;

import java.util.LinkedHashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public class LRUMap<K, V> extends LinkedHashMap<K, V> {
    private int mCapacity;

    public LRUMap(int i) {
        super(i, 0.75f, true);
        this.mCapacity = i;
    }

    @Override // java.util.LinkedHashMap
    protected boolean removeEldestEntry(Map.Entry<K, V> entry) {
        return size() > this.mCapacity;
    }
}
