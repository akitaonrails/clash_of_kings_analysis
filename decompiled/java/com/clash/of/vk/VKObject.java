package com.clash.of.vk;

import java.util.HashMap;
import java.util.Random;

/* JADX INFO: loaded from: classes.dex */
public class VKObject {
    private static final HashMap<Long, VKObject> sRegisteredObjects = new HashMap<>();
    private long mRegisteredObjectId = 0;

    public static VKObject getRegisteredObject(long j) {
        return sRegisteredObjects.get(Long.valueOf(j));
    }

    public long registerObject() {
        Random random = new Random();
        while (true) {
            long jNextLong = random.nextLong();
            HashMap<Long, VKObject> map = sRegisteredObjects;
            if (!map.containsKey(Long.valueOf(jNextLong)) && jNextLong != 0) {
                map.put(Long.valueOf(jNextLong), this);
                this.mRegisteredObjectId = jNextLong;
                return jNextLong;
            }
        }
    }

    public void unregisterObject() {
        sRegisteredObjects.remove(Long.valueOf(this.mRegisteredObjectId));
        this.mRegisteredObjectId = 0L;
    }
}
