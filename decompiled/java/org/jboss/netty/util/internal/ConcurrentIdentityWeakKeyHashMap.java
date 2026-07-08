package org.jboss.netty.util.internal;

import java.lang.ref.Reference;
import java.lang.ref.ReferenceQueue;
import java.lang.ref.WeakReference;
import java.util.AbstractCollection;
import java.util.AbstractMap;
import java.util.AbstractSet;
import java.util.Collection;
import java.util.Enumeration;
import java.util.Iterator;
import java.util.Map;
import java.util.NoSuchElementException;
import java.util.Set;
import java.util.concurrent.ConcurrentMap;
import java.util.concurrent.locks.ReentrantLock;

/* JADX INFO: loaded from: classes7.dex */
public final class ConcurrentIdentityWeakKeyHashMap<K, V> extends AbstractMap<K, V> implements ConcurrentMap<K, V> {
    static final int DEFAULT_CONCURRENCY_LEVEL = 16;
    static final int DEFAULT_INITIAL_CAPACITY = 16;
    static final float DEFAULT_LOAD_FACTOR = 0.75f;
    static final int MAXIMUM_CAPACITY = 1073741824;
    static final int MAX_SEGMENTS = 65536;
    static final int RETRIES_BEFORE_LOCK = 2;
    Set<Map.Entry<K, V>> entrySet;
    Set<K> keySet;
    final int segmentMask;
    final int segmentShift;
    final Segment<K, V>[] segments;
    Collection<V> values;

    private static int hash(int i) {
        int i2 = i + ((i << 15) ^ (-12931));
        int i3 = i2 ^ (i2 >>> 10);
        int i4 = i3 + (i3 << 3);
        int i5 = i4 ^ (i4 >>> 6);
        int i6 = i5 + (i5 << 2) + (i5 << 14);
        return i6 ^ (i6 >>> 16);
    }

    final Segment<K, V> segmentFor(int i) {
        return this.segments[(i >>> this.segmentShift) & this.segmentMask];
    }

    private int hashOf(Object obj) {
        return hash(System.identityHashCode(obj));
    }

    static final class WeakKeyReference<K> extends WeakReference<K> {
        final int hash;

        public final Object keyRef() {
            return this;
        }

        WeakKeyReference(K k, int i, ReferenceQueue<Object> referenceQueue) {
            super(k, referenceQueue);
            this.hash = i;
        }

        public final int keyHash() {
            return this.hash;
        }
    }

    static final class HashEntry<K, V> {
        final int hash;
        final Object keyRef;
        final HashEntry<K, V> next;
        volatile Object valueRef;

        HashEntry(K k, int i, HashEntry<K, V> hashEntry, V v, ReferenceQueue<Object> referenceQueue) {
            this.hash = i;
            this.next = hashEntry;
            this.keyRef = new WeakKeyReference(k, i, referenceQueue);
            this.valueRef = v;
        }

        final K key() {
            return (K) ((WeakReference) this.keyRef).get();
        }

        final V value() {
            return dereferenceValue(this.valueRef);
        }

        /* JADX WARN: Multi-variable type inference failed */
        final V dereferenceValue(Object obj) {
            return obj instanceof WeakKeyReference ? (V) ((Reference) obj).get() : obj;
        }

        final void setValue(V v) {
            this.valueRef = v;
        }

        static final <K, V> HashEntry<K, V>[] newArray(int i) {
            return new HashEntry[i];
        }
    }

    static final class Segment<K, V> extends ReentrantLock {
        private static final long serialVersionUID = 5571906852696599096L;
        volatile transient int count;
        final float loadFactor;
        int modCount;
        volatile transient ReferenceQueue<Object> refQueue;
        volatile transient HashEntry<K, V>[] table;
        int threshold;

        private boolean keyEq(Object obj, Object obj2) {
            return obj == obj2;
        }

        Segment(int i, float f) {
            this.loadFactor = f;
            setTable(HashEntry.newArray(i));
        }

        static final <K, V> Segment<K, V>[] newArray(int i) {
            return new Segment[i];
        }

        void setTable(HashEntry<K, V>[] hashEntryArr) {
            this.threshold = (int) (hashEntryArr.length * this.loadFactor);
            this.table = hashEntryArr;
            this.refQueue = new ReferenceQueue<>();
        }

        HashEntry<K, V> getFirst(int i) {
            return this.table[i & (r0.length - 1)];
        }

        HashEntry<K, V> newHashEntry(K k, int i, HashEntry<K, V> hashEntry, V v) {
            return new HashEntry<>(k, i, hashEntry, v, this.refQueue);
        }

        V readValueUnderLock(HashEntry<K, V> hashEntry) {
            lock();
            try {
                removeStale();
                return hashEntry.value();
            } finally {
                unlock();
            }
        }

        V get(Object obj, int i) {
            if (this.count == 0) {
                return null;
            }
            for (HashEntry<K, V> first = getFirst(i); first != null; first = first.next) {
                if (first.hash == i && keyEq(obj, first.key())) {
                    Object obj2 = first.valueRef;
                    if (obj2 != null) {
                        return first.dereferenceValue(obj2);
                    }
                    return readValueUnderLock(first);
                }
            }
            return null;
        }

        boolean containsKey(Object obj, int i) {
            if (this.count == 0) {
                return false;
            }
            for (HashEntry<K, V> first = getFirst(i); first != null; first = first.next) {
                if (first.hash == i && keyEq(obj, first.key())) {
                    return true;
                }
            }
            return false;
        }

        boolean containsValue(Object obj) {
            V vDereferenceValue;
            if (this.count != 0) {
                for (HashEntry<K, V> hashEntry : this.table) {
                    for (; hashEntry != null; hashEntry = hashEntry.next) {
                        Object obj2 = hashEntry.valueRef;
                        if (obj2 == null) {
                            vDereferenceValue = readValueUnderLock(hashEntry);
                        } else {
                            vDereferenceValue = hashEntry.dereferenceValue(obj2);
                        }
                        if (obj.equals(vDereferenceValue)) {
                            return true;
                        }
                    }
                }
            }
            return false;
        }

        boolean replace(K k, int i, V v, V v2) {
            boolean z;
            lock();
            try {
                removeStale();
                HashEntry<K, V> first = getFirst(i);
                while (first != null && (first.hash != i || !keyEq(k, first.key()))) {
                    first = first.next;
                }
                if (first == null || !v.equals(first.value())) {
                    z = false;
                } else {
                    first.setValue(v2);
                    z = true;
                }
                return z;
            } finally {
                unlock();
            }
        }

        V replace(K k, int i, V v) {
            V vValue;
            lock();
            try {
                removeStale();
                HashEntry<K, V> first = getFirst(i);
                while (first != null && (first.hash != i || !keyEq(k, first.key()))) {
                    first = first.next;
                }
                if (first != null) {
                    vValue = first.value();
                    first.setValue(v);
                } else {
                    vValue = null;
                }
                return vValue;
            } finally {
                unlock();
            }
        }

        V put(K k, int i, V v, boolean z) {
            V vValue;
            int iRehash;
            lock();
            try {
                removeStale();
                int i2 = this.count;
                int i3 = i2 + 1;
                if (i2 > this.threshold && (iRehash = rehash()) > 0) {
                    i3 -= iRehash;
                    this.count = i3 - 1;
                }
                HashEntry<K, V>[] hashEntryArr = this.table;
                int length = (hashEntryArr.length - 1) & i;
                HashEntry<K, V> hashEntry = hashEntryArr[length];
                HashEntry<K, V> hashEntry2 = hashEntry;
                while (hashEntry2 != null && (hashEntry2.hash != i || !keyEq(k, hashEntry2.key()))) {
                    hashEntry2 = hashEntry2.next;
                }
                if (hashEntry2 != null) {
                    vValue = hashEntry2.value();
                    if (!z) {
                        hashEntry2.setValue(v);
                    }
                } else {
                    this.modCount++;
                    hashEntryArr[length] = newHashEntry(k, i, hashEntry, v);
                    this.count = i3;
                    vValue = null;
                }
                return vValue;
            } finally {
                unlock();
            }
        }

        int rehash() {
            HashEntry<K, V>[] hashEntryArr = this.table;
            int length = hashEntryArr.length;
            if (length >= 1073741824) {
                return 0;
            }
            HashEntry<K, V>[] hashEntryArrNewArray = HashEntry.newArray(length << 1);
            this.threshold = (int) (hashEntryArrNewArray.length * this.loadFactor);
            int length2 = hashEntryArrNewArray.length - 1;
            int i = 0;
            for (HashEntry<K, V> hashEntry : hashEntryArr) {
                if (hashEntry != null) {
                    HashEntry<K, V> hashEntry2 = hashEntry.next;
                    int i2 = hashEntry.hash & length2;
                    if (hashEntry2 == null) {
                        hashEntryArrNewArray[i2] = hashEntry;
                    } else {
                        HashEntry<K, V> hashEntry3 = hashEntry;
                        while (hashEntry2 != null) {
                            int i3 = hashEntry2.hash & length2;
                            if (i3 != i2) {
                                hashEntry3 = hashEntry2;
                                i2 = i3;
                            }
                            hashEntry2 = hashEntry2.next;
                        }
                        hashEntryArrNewArray[i2] = hashEntry3;
                        while (hashEntry != hashEntry3) {
                            K kKey = hashEntry.key();
                            if (kKey == null) {
                                i++;
                            } else {
                                int i4 = hashEntry.hash & length2;
                                hashEntryArrNewArray[i4] = newHashEntry(kKey, hashEntry.hash, hashEntryArrNewArray[i4], hashEntry.value());
                            }
                            hashEntry = hashEntry.next;
                        }
                    }
                }
            }
            this.table = hashEntryArrNewArray;
            return i;
        }

        /* JADX WARN: Removed duplicated region for block: B:29:0x0061  */
        /*
            Code decompiled incorrectly, please refer to instructions dump.
            To view partially-correct add '--show-bad-code' argument
        */
        V remove(java.lang.Object r7, int r8, java.lang.Object r9, boolean r10) {
            /*
                r6 = this;
                r6.lock()
                if (r10 != 0) goto L8
                r6.removeStale()     // Catch: java.lang.Throwable -> L66
            L8:
                int r0 = r6.count     // Catch: java.lang.Throwable -> L66
                int r0 = r0 + (-1)
                org.jboss.netty.util.internal.ConcurrentIdentityWeakKeyHashMap$HashEntry<K, V>[] r1 = r6.table     // Catch: java.lang.Throwable -> L66
                int r2 = r1.length     // Catch: java.lang.Throwable -> L66
                int r2 = r2 + (-1)
                r2 = r2 & r8
                r3 = r1[r2]     // Catch: java.lang.Throwable -> L66
                r4 = r3
            L15:
                if (r4 == 0) goto L2e
                java.lang.Object r5 = r4.keyRef     // Catch: java.lang.Throwable -> L66
                if (r7 == r5) goto L2e
                if (r10 != 0) goto L2b
                int r5 = r4.hash     // Catch: java.lang.Throwable -> L66
                if (r8 != r5) goto L2b
                java.lang.Object r5 = r4.key()     // Catch: java.lang.Throwable -> L66
                boolean r5 = r6.keyEq(r7, r5)     // Catch: java.lang.Throwable -> L66
                if (r5 != 0) goto L2e
            L2b:
                org.jboss.netty.util.internal.ConcurrentIdentityWeakKeyHashMap$HashEntry<K, V> r4 = r4.next     // Catch: java.lang.Throwable -> L66
                goto L15
            L2e:
                if (r4 == 0) goto L61
                java.lang.Object r7 = r4.value()     // Catch: java.lang.Throwable -> L66
                if (r9 == 0) goto L3c
                boolean r8 = r9.equals(r7)     // Catch: java.lang.Throwable -> L66
                if (r8 == 0) goto L61
            L3c:
                int r8 = r6.modCount     // Catch: java.lang.Throwable -> L66
                int r8 = r8 + 1
                r6.modCount = r8     // Catch: java.lang.Throwable -> L66
                org.jboss.netty.util.internal.ConcurrentIdentityWeakKeyHashMap$HashEntry<K, V> r8 = r4.next     // Catch: java.lang.Throwable -> L66
            L44:
                if (r3 == r4) goto L5c
                java.lang.Object r9 = r3.key()     // Catch: java.lang.Throwable -> L66
                if (r9 != 0) goto L4f
                int r0 = r0 + (-1)
                goto L59
            L4f:
                int r10 = r3.hash     // Catch: java.lang.Throwable -> L66
                java.lang.Object r5 = r3.value()     // Catch: java.lang.Throwable -> L66
                org.jboss.netty.util.internal.ConcurrentIdentityWeakKeyHashMap$HashEntry r8 = r6.newHashEntry(r9, r10, r8, r5)     // Catch: java.lang.Throwable -> L66
            L59:
                org.jboss.netty.util.internal.ConcurrentIdentityWeakKeyHashMap$HashEntry<K, V> r3 = r3.next     // Catch: java.lang.Throwable -> L66
                goto L44
            L5c:
                r1[r2] = r8     // Catch: java.lang.Throwable -> L66
                r6.count = r0     // Catch: java.lang.Throwable -> L66
                goto L62
            L61:
                r7 = 0
            L62:
                r6.unlock()
                return r7
            L66:
                r7 = move-exception
                r6.unlock()
                throw r7
            */
            throw new UnsupportedOperationException("Method not decompiled: org.jboss.netty.util.internal.ConcurrentIdentityWeakKeyHashMap.Segment.remove(java.lang.Object, int, java.lang.Object, boolean):java.lang.Object");
        }

        final void removeStale() {
            while (true) {
                WeakKeyReference weakKeyReference = (WeakKeyReference) this.refQueue.poll();
                if (weakKeyReference == null) {
                    return;
                } else {
                    remove(weakKeyReference.keyRef(), weakKeyReference.keyHash(), null, true);
                }
            }
        }

        void clear() {
            if (this.count != 0) {
                lock();
                try {
                    HashEntry<K, V>[] hashEntryArr = this.table;
                    for (int i = 0; i < hashEntryArr.length; i++) {
                        hashEntryArr[i] = null;
                    }
                    this.modCount++;
                    this.refQueue = new ReferenceQueue<>();
                    this.count = 0;
                } finally {
                    unlock();
                }
            }
        }
    }

    public ConcurrentIdentityWeakKeyHashMap(int i, float f, int i2) {
        if (f <= 0.0f || i < 0 || i2 <= 0) {
            throw new IllegalArgumentException();
        }
        int i3 = 0;
        int i4 = 1;
        int i5 = 1;
        int i6 = 0;
        while (i5 < (i2 > 65536 ? 65536 : i2)) {
            i6++;
            i5 <<= 1;
        }
        this.segmentShift = 32 - i6;
        this.segmentMask = i5 - 1;
        this.segments = Segment.newArray(i5);
        i = i > 1073741824 ? 1073741824 : i;
        int i7 = i / i5;
        while (i4 < (i5 * i7 < i ? i7 + 1 : i7)) {
            i4 <<= 1;
        }
        while (true) {
            Segment<K, V>[] segmentArr = this.segments;
            if (i3 >= segmentArr.length) {
                return;
            }
            segmentArr[i3] = new Segment<>(i4, f);
            i3++;
        }
    }

    public ConcurrentIdentityWeakKeyHashMap(int i, float f) {
        this(i, f, 16);
    }

    public ConcurrentIdentityWeakKeyHashMap(int i) {
        this(i, 0.75f, 16);
    }

    public ConcurrentIdentityWeakKeyHashMap() {
        this(16, 0.75f, 16);
    }

    public ConcurrentIdentityWeakKeyHashMap(Map<? extends K, ? extends V> map) {
        this(Math.max(((int) (map.size() / 0.75f)) + 1, 16), 0.75f, 16);
        putAll(map);
    }

    @Override // java.util.AbstractMap, java.util.Map
    public boolean isEmpty() {
        Segment<K, V>[] segmentArr = this.segments;
        int[] iArr = new int[segmentArr.length];
        int i = 0;
        for (int i2 = 0; i2 < segmentArr.length; i2++) {
            if (segmentArr[i2].count != 0) {
                return false;
            }
            int i3 = segmentArr[i2].modCount;
            iArr[i2] = i3;
            i += i3;
        }
        if (i == 0) {
            return true;
        }
        for (int i4 = 0; i4 < segmentArr.length; i4++) {
            if (segmentArr[i4].count != 0 || iArr[i4] != segmentArr[i4].modCount) {
                return false;
            }
        }
        return true;
    }

    @Override // java.util.AbstractMap, java.util.Map
    public int size() {
        Segment<K, V>[] segmentArr = this.segments;
        int[] iArr = new int[segmentArr.length];
        long j = 0;
        long j2 = 0;
        long j3 = 0;
        for (int i = 0; i < 2; i++) {
            j2 = 0;
            int i2 = 0;
            for (int i3 = 0; i3 < segmentArr.length; i3++) {
                j2 += (long) segmentArr[i3].count;
                int i4 = segmentArr[i3].modCount;
                iArr[i3] = i4;
                i2 += i4;
            }
            if (i2 != 0) {
                long j4 = 0;
                int i5 = 0;
                while (true) {
                    if (i5 >= segmentArr.length) {
                        j3 = j4;
                        break;
                    }
                    j4 += (long) segmentArr[i5].count;
                    if (iArr[i5] != segmentArr[i5].modCount) {
                        j3 = -1;
                        break;
                    }
                    i5++;
                }
            } else {
                j3 = 0;
            }
            if (j3 == j2) {
                break;
            }
        }
        if (j3 != j2) {
            for (Segment<K, V> segment : segmentArr) {
                segment.lock();
            }
            for (Segment<K, V> segment2 : segmentArr) {
                j += (long) segment2.count;
            }
            for (Segment<K, V> segment3 : segmentArr) {
                segment3.unlock();
            }
            j2 = j;
        }
        if (j2 > 2147483647L) {
            return Integer.MAX_VALUE;
        }
        return (int) j2;
    }

    @Override // java.util.AbstractMap, java.util.Map
    public V get(Object obj) {
        int iHashOf = hashOf(obj);
        return segmentFor(iHashOf).get(obj, iHashOf);
    }

    @Override // java.util.AbstractMap, java.util.Map
    public boolean containsKey(Object obj) {
        int iHashOf = hashOf(obj);
        return segmentFor(iHashOf).containsKey(obj, iHashOf);
    }

    /* JADX WARN: Finally extract failed */
    @Override // java.util.AbstractMap, java.util.Map
    public boolean containsValue(Object obj) {
        obj.getClass();
        Segment<K, V>[] segmentArr = this.segments;
        int[] iArr = new int[segmentArr.length];
        int i = 0;
        int i2 = 0;
        loop0: while (true) {
            boolean z = true;
            if (i2 < 2) {
                int i3 = 0;
                for (int i4 = 0; i4 < segmentArr.length; i4++) {
                    int i5 = segmentArr[i4].modCount;
                    iArr[i4] = i5;
                    i3 += i5;
                    if (segmentArr[i4].containsValue(obj)) {
                        return true;
                    }
                }
                if (i3 == 0) {
                    break;
                }
                for (int i6 = 0; i6 < segmentArr.length; i6++) {
                    if (iArr[i6] != segmentArr[i6].modCount) {
                        break;
                    }
                }
                break loop0;
            }
            for (Segment<K, V> segment : segmentArr) {
                segment.lock();
            }
            int i7 = 0;
            while (true) {
                try {
                    if (i7 >= segmentArr.length) {
                        z = false;
                        break;
                    }
                    if (segmentArr[i7].containsValue(obj)) {
                        break;
                    }
                    i7++;
                } catch (Throwable th) {
                    while (i < segmentArr.length) {
                        segmentArr[i].unlock();
                        i++;
                    }
                    throw th;
                }
            }
            while (i < segmentArr.length) {
                segmentArr[i].unlock();
                i++;
            }
            return z;
            i2++;
        }
        return false;
    }

    public boolean contains(Object obj) {
        return containsValue(obj);
    }

    @Override // java.util.AbstractMap, java.util.Map
    public V put(K k, V v) {
        v.getClass();
        int iHashOf = hashOf(k);
        return segmentFor(iHashOf).put(k, iHashOf, v, false);
    }

    @Override // java.util.Map, java.util.concurrent.ConcurrentMap
    public V putIfAbsent(K k, V v) {
        v.getClass();
        int iHashOf = hashOf(k);
        return segmentFor(iHashOf).put(k, iHashOf, v, true);
    }

    @Override // java.util.AbstractMap, java.util.Map
    public void putAll(Map<? extends K, ? extends V> map) {
        for (Map.Entry<? extends K, ? extends V> entry : map.entrySet()) {
            put(entry.getKey(), entry.getValue());
        }
    }

    @Override // java.util.AbstractMap, java.util.Map
    public V remove(Object obj) {
        int iHashOf = hashOf(obj);
        return segmentFor(iHashOf).remove(obj, iHashOf, null, false);
    }

    @Override // java.util.Map, java.util.concurrent.ConcurrentMap
    public boolean remove(Object obj, Object obj2) {
        int iHashOf = hashOf(obj);
        return (obj2 == null || segmentFor(iHashOf).remove(obj, iHashOf, obj2, false) == null) ? false : true;
    }

    @Override // java.util.Map, java.util.concurrent.ConcurrentMap
    public boolean replace(K k, V v, V v2) {
        if (v == null || v2 == null) {
            throw null;
        }
        int iHashOf = hashOf(k);
        return segmentFor(iHashOf).replace(k, iHashOf, v, v2);
    }

    @Override // java.util.Map, java.util.concurrent.ConcurrentMap
    public V replace(K k, V v) {
        v.getClass();
        int iHashOf = hashOf(k);
        return segmentFor(iHashOf).replace(k, iHashOf, v);
    }

    @Override // java.util.AbstractMap, java.util.Map
    public void clear() {
        int i = 0;
        while (true) {
            Segment<K, V>[] segmentArr = this.segments;
            if (i >= segmentArr.length) {
                return;
            }
            segmentArr[i].clear();
            i++;
        }
    }

    public void purgeStaleEntries() {
        int i = 0;
        while (true) {
            Segment<K, V>[] segmentArr = this.segments;
            if (i >= segmentArr.length) {
                return;
            }
            segmentArr[i].removeStale();
            i++;
        }
    }

    @Override // java.util.AbstractMap, java.util.Map
    public Set<K> keySet() {
        Set<K> set = this.keySet;
        if (set != null) {
            return set;
        }
        KeySet keySet = new KeySet();
        this.keySet = keySet;
        return keySet;
    }

    @Override // java.util.AbstractMap, java.util.Map
    public Collection<V> values() {
        Collection<V> collection = this.values;
        if (collection != null) {
            return collection;
        }
        Values values = new Values();
        this.values = values;
        return values;
    }

    @Override // java.util.AbstractMap, java.util.Map
    public Set<Map.Entry<K, V>> entrySet() {
        Set<Map.Entry<K, V>> set = this.entrySet;
        if (set != null) {
            return set;
        }
        EntrySet entrySet = new EntrySet();
        this.entrySet = entrySet;
        return entrySet;
    }

    public Enumeration<K> keys() {
        return new KeyIterator();
    }

    public Enumeration<V> elements() {
        return new ValueIterator();
    }

    abstract class HashIterator {
        K currentKey;
        HashEntry<K, V>[] currentTable;
        HashEntry<K, V> lastReturned;
        HashEntry<K, V> nextEntry;
        int nextSegmentIndex;
        int nextTableIndex = -1;

        HashIterator() {
            this.nextSegmentIndex = ConcurrentIdentityWeakKeyHashMap.this.segments.length - 1;
            advance();
        }

        public void rewind() {
            this.nextSegmentIndex = ConcurrentIdentityWeakKeyHashMap.this.segments.length - 1;
            this.nextTableIndex = -1;
            this.currentTable = null;
            this.nextEntry = null;
            this.lastReturned = null;
            this.currentKey = null;
            advance();
        }

        public boolean hasMoreElements() {
            return hasNext();
        }

        final void advance() {
            HashEntry<K, V> hashEntry;
            HashEntry<K, V> hashEntry2 = this.nextEntry;
            if (hashEntry2 != null) {
                HashEntry<K, V> hashEntry3 = hashEntry2.next;
                this.nextEntry = hashEntry3;
                if (hashEntry3 != null) {
                    return;
                }
            }
            do {
                int i = this.nextTableIndex;
                if (i >= 0) {
                    HashEntry<K, V>[] hashEntryArr = this.currentTable;
                    this.nextTableIndex = i - 1;
                    hashEntry = hashEntryArr[i];
                    this.nextEntry = hashEntry;
                } else {
                    while (this.nextSegmentIndex >= 0) {
                        Segment<K, V>[] segmentArr = ConcurrentIdentityWeakKeyHashMap.this.segments;
                        int i2 = this.nextSegmentIndex;
                        this.nextSegmentIndex = i2 - 1;
                        Segment<K, V> segment = segmentArr[i2];
                        if (segment.count != 0) {
                            HashEntry<K, V>[] hashEntryArr2 = segment.table;
                            this.currentTable = hashEntryArr2;
                            for (int length = hashEntryArr2.length - 1; length >= 0; length--) {
                                HashEntry<K, V> hashEntry4 = this.currentTable[length];
                                this.nextEntry = hashEntry4;
                                if (hashEntry4 != null) {
                                    this.nextTableIndex = length - 1;
                                    return;
                                }
                            }
                        }
                    }
                    return;
                }
            } while (hashEntry == null);
        }

        public boolean hasNext() {
            while (true) {
                HashEntry<K, V> hashEntry = this.nextEntry;
                if (hashEntry == null) {
                    return false;
                }
                if (hashEntry.key() != null) {
                    return true;
                }
                advance();
            }
        }

        HashEntry<K, V> nextEntry() {
            do {
                HashEntry<K, V> hashEntry = this.nextEntry;
                if (hashEntry == null) {
                    throw new NoSuchElementException();
                }
                this.lastReturned = hashEntry;
                this.currentKey = hashEntry.key();
                advance();
            } while (this.currentKey == null);
            return this.lastReturned;
        }

        public void remove() {
            if (this.lastReturned == null) {
                throw new IllegalStateException();
            }
            ConcurrentIdentityWeakKeyHashMap.this.remove(this.currentKey);
            this.lastReturned = null;
        }
    }

    final class KeyIterator extends ConcurrentIdentityWeakKeyHashMap<K, V>.HashIterator implements ReusableIterator<K>, Enumeration<K> {
        KeyIterator() {
            super();
        }

        @Override // java.util.Iterator
        public K next() {
            return super.nextEntry().key();
        }

        @Override // java.util.Enumeration
        public K nextElement() {
            return super.nextEntry().key();
        }
    }

    final class ValueIterator extends ConcurrentIdentityWeakKeyHashMap<K, V>.HashIterator implements ReusableIterator<V>, Enumeration<V> {
        ValueIterator() {
            super();
        }

        @Override // java.util.Iterator
        public V next() {
            return super.nextEntry().value();
        }

        @Override // java.util.Enumeration
        public V nextElement() {
            return super.nextEntry().value();
        }
    }

    static class SimpleEntry<K, V> implements Map.Entry<K, V> {
        private final K key;
        private V value;

        public SimpleEntry(K k, V v) {
            this.key = k;
            this.value = v;
        }

        public SimpleEntry(Map.Entry<? extends K, ? extends V> entry) {
            this.key = entry.getKey();
            this.value = entry.getValue();
        }

        @Override // java.util.Map.Entry
        public K getKey() {
            return this.key;
        }

        @Override // java.util.Map.Entry
        public V getValue() {
            return this.value;
        }

        @Override // java.util.Map.Entry
        public V setValue(V v) {
            V v2 = this.value;
            this.value = v;
            return v2;
        }

        @Override // java.util.Map.Entry
        public boolean equals(Object obj) {
            if (!(obj instanceof Map.Entry)) {
                return false;
            }
            Map.Entry entry = (Map.Entry) obj;
            return eq(this.key, entry.getKey()) && eq(this.value, entry.getValue());
        }

        @Override // java.util.Map.Entry
        public int hashCode() {
            K k = this.key;
            int iHashCode = k == null ? 0 : k.hashCode();
            V v = this.value;
            return iHashCode ^ (v != null ? v.hashCode() : 0);
        }

        public String toString() {
            return this.key + "=" + this.value;
        }

        private static boolean eq(Object obj, Object obj2) {
            if (obj == null) {
                return obj2 == null;
            }
            return obj.equals(obj2);
        }
    }

    final class WriteThroughEntry extends SimpleEntry<K, V> {
        WriteThroughEntry(K k, V v) {
            super(k, v);
        }

        @Override // org.jboss.netty.util.internal.ConcurrentIdentityWeakKeyHashMap.SimpleEntry, java.util.Map.Entry
        public V setValue(V v) {
            v.getClass();
            V v2 = (V) super.setValue(v);
            ConcurrentIdentityWeakKeyHashMap.this.put(getKey(), v);
            return v2;
        }
    }

    final class EntryIterator extends ConcurrentIdentityWeakKeyHashMap<K, V>.HashIterator implements ReusableIterator<Map.Entry<K, V>> {
        EntryIterator() {
            super();
        }

        @Override // java.util.Iterator
        public Map.Entry<K, V> next() {
            HashEntry<K, V> hashEntryNextEntry = super.nextEntry();
            return new WriteThroughEntry(hashEntryNextEntry.key(), hashEntryNextEntry.value());
        }
    }

    final class KeySet extends AbstractSet<K> {
        KeySet() {
        }

        @Override // java.util.AbstractCollection, java.util.Collection, java.lang.Iterable, java.util.Set
        public Iterator<K> iterator() {
            return new KeyIterator();
        }

        @Override // java.util.AbstractCollection, java.util.Collection, java.util.Set
        public int size() {
            return ConcurrentIdentityWeakKeyHashMap.this.size();
        }

        @Override // java.util.AbstractCollection, java.util.Collection, java.util.Set
        public boolean isEmpty() {
            return ConcurrentIdentityWeakKeyHashMap.this.isEmpty();
        }

        @Override // java.util.AbstractCollection, java.util.Collection, java.util.Set
        public boolean contains(Object obj) {
            return ConcurrentIdentityWeakKeyHashMap.this.containsKey(obj);
        }

        @Override // java.util.AbstractCollection, java.util.Collection, java.util.Set
        public boolean remove(Object obj) {
            return ConcurrentIdentityWeakKeyHashMap.this.remove(obj) != null;
        }

        @Override // java.util.AbstractCollection, java.util.Collection, java.util.Set
        public void clear() {
            ConcurrentIdentityWeakKeyHashMap.this.clear();
        }
    }

    final class Values extends AbstractCollection<V> {
        Values() {
        }

        @Override // java.util.AbstractCollection, java.util.Collection, java.lang.Iterable
        public Iterator<V> iterator() {
            return new ValueIterator();
        }

        @Override // java.util.AbstractCollection, java.util.Collection
        public int size() {
            return ConcurrentIdentityWeakKeyHashMap.this.size();
        }

        @Override // java.util.AbstractCollection, java.util.Collection
        public boolean isEmpty() {
            return ConcurrentIdentityWeakKeyHashMap.this.isEmpty();
        }

        @Override // java.util.AbstractCollection, java.util.Collection
        public boolean contains(Object obj) {
            return ConcurrentIdentityWeakKeyHashMap.this.containsValue(obj);
        }

        @Override // java.util.AbstractCollection, java.util.Collection
        public void clear() {
            ConcurrentIdentityWeakKeyHashMap.this.clear();
        }
    }

    final class EntrySet extends AbstractSet<Map.Entry<K, V>> {
        EntrySet() {
        }

        @Override // java.util.AbstractCollection, java.util.Collection, java.lang.Iterable, java.util.Set
        public Iterator<Map.Entry<K, V>> iterator() {
            return new EntryIterator();
        }

        @Override // java.util.AbstractCollection, java.util.Collection, java.util.Set
        public boolean contains(Object obj) {
            if (!(obj instanceof Map.Entry)) {
                return false;
            }
            Map.Entry entry = (Map.Entry) obj;
            Object obj2 = ConcurrentIdentityWeakKeyHashMap.this.get(entry.getKey());
            return obj2 != null && obj2.equals(entry.getValue());
        }

        @Override // java.util.AbstractCollection, java.util.Collection, java.util.Set
        public boolean remove(Object obj) {
            if (!(obj instanceof Map.Entry)) {
                return false;
            }
            Map.Entry entry = (Map.Entry) obj;
            return ConcurrentIdentityWeakKeyHashMap.this.remove(entry.getKey(), entry.getValue());
        }

        @Override // java.util.AbstractCollection, java.util.Collection, java.util.Set
        public int size() {
            return ConcurrentIdentityWeakKeyHashMap.this.size();
        }

        @Override // java.util.AbstractCollection, java.util.Collection, java.util.Set
        public boolean isEmpty() {
            return ConcurrentIdentityWeakKeyHashMap.this.isEmpty();
        }

        @Override // java.util.AbstractCollection, java.util.Collection, java.util.Set
        public void clear() {
            ConcurrentIdentityWeakKeyHashMap.this.clear();
        }
    }
}
