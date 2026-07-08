package com.google.android.gms.common.data;

import java.util.ArrayList;
import java.util.Iterator;
import net.minidev.json.parser.FakeContainerFactory;

/* JADX INFO: compiled from: com.google.android.gms:play-services-base@@18.1.0 */
/* JADX INFO: loaded from: classes3.dex */
public final class FreezableUtils {
    public static <T, E extends Freezable<T>> ArrayList<T> freeze(ArrayList<E> arrayList) {
        FakeContainerFactory.FackList fackList = (ArrayList<T>) new ArrayList(arrayList.size());
        int size = arrayList.size();
        for (int i = 0; i < size; i++) {
            fackList.add(arrayList.get(i).freeze());
        }
        return fackList;
    }

    public static <T, E extends Freezable<T>> ArrayList<T> freezeIterable(Iterable<E> iterable) {
        FakeContainerFactory.FackList fackList = (ArrayList<T>) new ArrayList();
        Iterator<E> it = iterable.iterator();
        while (it.hasNext()) {
            fackList.add(it.next().freeze());
        }
        return fackList;
    }

    public static <T, E extends Freezable<T>> ArrayList<T> freeze(E[] eArr) {
        FakeContainerFactory.FackList fackList = (ArrayList<T>) new ArrayList(eArr.length);
        for (E e : eArr) {
            fackList.add(e.freeze());
        }
        return fackList;
    }
}
