package org.jboss.netty.util.internal;

import androidx.concurrent.futures.AbstractResolvableFuture$SafeAtomicHelper$$ExternalSyntheticBackportWithForwarding0;
import com.alibaba.fastjson.asm.Opcodes;
import java.io.IOException;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.io.Serializable;
import java.util.AbstractQueue;
import java.util.Collection;
import java.util.Iterator;
import java.util.NoSuchElementException;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicIntegerFieldUpdater;
import java.util.concurrent.atomic.AtomicReferenceFieldUpdater;
import java.util.concurrent.locks.LockSupport;

/* JADX INFO: loaded from: classes7.dex */
public class LinkedTransferQueue<E> extends AbstractQueue<E> implements BlockingQueue<E>, Serializable {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    private static final int ASYNC = 1;
    private static final int CHAINED_SPINS = 64;
    private static final int FRONT_SPINS = 128;
    private static final boolean MP;
    private static final int NOW = 0;
    static final int SWEEP_THRESHOLD = 32;
    private static final int SYNC = 2;
    private static final int TIMED = 3;
    private static final AtomicReferenceFieldUpdater<LinkedTransferQueue, Node> headUpdater;
    private static final long serialVersionUID = -3223113410248163686L;
    private static final AtomicIntegerFieldUpdater<LinkedTransferQueue> sweepVotesUpdater;
    private static final AtomicReferenceFieldUpdater<LinkedTransferQueue, Node> tailUpdater;
    volatile transient Node head;
    volatile transient int sweepVotes;
    volatile transient Node tail;

    /* JADX WARN: Multi-variable type inference failed */
    static <E> E cast(Object obj) {
        return obj;
    }

    @Override // java.util.concurrent.BlockingQueue
    public int remainingCapacity() {
        return Integer.MAX_VALUE;
    }

    static {
        MP = Runtime.getRuntime().availableProcessors() > 1;
        headUpdater = AtomicFieldUpdaterUtil.newRefUpdater(LinkedTransferQueue.class, Node.class, "head");
        tailUpdater = AtomicFieldUpdaterUtil.newRefUpdater(LinkedTransferQueue.class, Node.class, "tail");
        sweepVotesUpdater = AtomicFieldUpdaterUtil.newIntUpdater(LinkedTransferQueue.class, "sweepVotes");
    }

    static final class Node {
        static final /* synthetic */ boolean $assertionsDisabled = false;
        private static final long serialVersionUID = -3375979862319811754L;
        final boolean isData;
        volatile Object item;
        volatile Node next;
        volatile Thread waiter;
        private static final AtomicReferenceFieldUpdater<Node, Node> nextUpdater = AtomicFieldUpdaterUtil.newRefUpdater(Node.class, Node.class, "next");
        private static final AtomicReferenceFieldUpdater<Node, Object> itemUpdater = AtomicFieldUpdaterUtil.newRefUpdater(Node.class, Object.class, "item");

        final boolean casNext(Node node, Node node2) {
            if (AtomicFieldUpdaterUtil.isAvailable()) {
                return AbstractResolvableFuture$SafeAtomicHelper$$ExternalSyntheticBackportWithForwarding0.m(nextUpdater, this, node, node2);
            }
            synchronized (this) {
                if (this.next != node) {
                    return false;
                }
                this.next = node2;
                return true;
            }
        }

        final boolean casItem(Object obj, Object obj2) {
            if (AtomicFieldUpdaterUtil.isAvailable()) {
                return AbstractResolvableFuture$SafeAtomicHelper$$ExternalSyntheticBackportWithForwarding0.m(itemUpdater, this, obj, obj2);
            }
            synchronized (this) {
                if (this.item != obj) {
                    return false;
                }
                this.item = obj2;
                return true;
            }
        }

        Node(Object obj, boolean z) {
            this.item = obj;
            this.isData = z;
        }

        final void forgetNext() {
            this.next = this;
        }

        final void forgetContents() {
            this.item = this;
            this.waiter = null;
        }

        final boolean isMatched() {
            Object obj = this.item;
            if (obj != this) {
                return (obj == null) == this.isData;
            }
            return true;
        }

        final boolean isUnmatchedRequest() {
            return !this.isData && this.item == null;
        }

        final boolean cannotPrecede(boolean z) {
            Object obj;
            boolean z2 = this.isData;
            if (z2 == z || (obj = this.item) == this) {
                return false;
            }
            return (obj != null) == z2;
        }

        final boolean tryMatchData() {
            Object obj = this.item;
            if (obj == null || obj == this || !casItem(obj, null)) {
                return false;
            }
            LockSupport.unpark(this.waiter);
            return true;
        }
    }

    private boolean casTail(Node node, Node node2) {
        if (AtomicFieldUpdaterUtil.isAvailable()) {
            return AbstractResolvableFuture$SafeAtomicHelper$$ExternalSyntheticBackportWithForwarding0.m(tailUpdater, this, node, node2);
        }
        synchronized (this) {
            if (this.tail != node) {
                return false;
            }
            this.tail = node2;
            return true;
        }
    }

    private boolean casHead(Node node, Node node2) {
        if (AtomicFieldUpdaterUtil.isAvailable()) {
            return AbstractResolvableFuture$SafeAtomicHelper$$ExternalSyntheticBackportWithForwarding0.m(headUpdater, this, node, node2);
        }
        synchronized (this) {
            if (this.head != node) {
                return false;
            }
            this.head = node2;
            return true;
        }
    }

    private boolean casSweepVotes(int i, int i2) {
        if (AtomicFieldUpdaterUtil.isAvailable()) {
            return sweepVotesUpdater.compareAndSet(this, i, i2);
        }
        synchronized (this) {
            if (this.sweepVotes != i) {
                return false;
            }
            this.sweepVotes = i2;
            return true;
        }
    }

    /* JADX WARN: Code restructure failed: missing block: B:42:0x005f, code lost:
    
        if (r15 == 0) goto L55;
     */
    /* JADX WARN: Code restructure failed: missing block: B:43:0x0061, code lost:
    
        if (r2 != null) goto L45;
     */
    /* JADX WARN: Code restructure failed: missing block: B:44:0x0063, code lost:
    
        r2 = new org.jboss.netty.util.internal.LinkedTransferQueue.Node(r13, r14);
     */
    /* JADX WARN: Code restructure failed: missing block: B:45:0x0068, code lost:
    
        r4 = tryAppend(r2, r14);
     */
    /* JADX WARN: Code restructure failed: missing block: B:46:0x006c, code lost:
    
        if (r4 != null) goto L56;
     */
    /* JADX WARN: Code restructure failed: missing block: B:48:0x006f, code lost:
    
        if (r15 == 1) goto L54;
     */
    /* JADX WARN: Code restructure failed: missing block: B:50:0x0072, code lost:
    
        if (r15 != 3) goto L52;
     */
    /* JADX WARN: Code restructure failed: missing block: B:51:0x0074, code lost:
    
        r6 = true;
     */
    /* JADX WARN: Code restructure failed: missing block: B:53:0x0080, code lost:
    
        return awaitMatch(r2, r4, r13, r6, r16);
     */
    /* JADX WARN: Removed duplicated region for block: B:30:0x003e  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private E xfer(E r13, boolean r14, int r15, long r16) {
        /*
            r12 = this;
            r7 = r12
            r3 = r13
            r0 = r14
            r1 = r15
            if (r0 == 0) goto L9
            r13.getClass()
        L9:
            r2 = 0
        La:
            org.jboss.netty.util.internal.LinkedTransferQueue$Node r4 = r7.head
        Lc:
            r5 = r4
        Ld:
            r6 = 0
            r8 = 1
            if (r4 == 0) goto L5f
            boolean r9 = r4.isData
            java.lang.Object r10 = r4.item
            if (r10 == r4) goto L56
            if (r10 == 0) goto L1b
            r11 = 1
            goto L1c
        L1b:
            r11 = 0
        L1c:
            if (r11 != r9) goto L56
            if (r9 != r0) goto L21
            goto L5f
        L21:
            boolean r6 = r4.casItem(r10, r13)
            if (r6 == 0) goto L56
            r0 = r4
        L28:
            if (r0 == r5) goto L4c
            org.jboss.netty.util.internal.LinkedTransferQueue$Node r1 = r0.next
            org.jboss.netty.util.internal.LinkedTransferQueue$Node r2 = r7.head
            if (r2 != r5) goto L3e
            if (r1 != 0) goto L33
            goto L34
        L33:
            r0 = r1
        L34:
            boolean r0 = r12.casHead(r5, r0)
            if (r0 == 0) goto L3e
            r5.forgetNext()
            goto L4c
        L3e:
            org.jboss.netty.util.internal.LinkedTransferQueue$Node r5 = r7.head
            if (r5 == 0) goto L4c
            org.jboss.netty.util.internal.LinkedTransferQueue$Node r0 = r5.next
            if (r0 == 0) goto L4c
            boolean r1 = r0.isMatched()
            if (r1 != 0) goto L28
        L4c:
            java.lang.Thread r0 = r4.waiter
            java.util.concurrent.locks.LockSupport.unpark(r0)
            java.lang.Object r0 = cast(r10)
            return r0
        L56:
            org.jboss.netty.util.internal.LinkedTransferQueue$Node r6 = r4.next
            if (r4 == r6) goto L5c
            r4 = r6
            goto Ld
        L5c:
            org.jboss.netty.util.internal.LinkedTransferQueue$Node r4 = r7.head
            goto Lc
        L5f:
            if (r1 == 0) goto L81
            if (r2 != 0) goto L68
            org.jboss.netty.util.internal.LinkedTransferQueue$Node r2 = new org.jboss.netty.util.internal.LinkedTransferQueue$Node
            r2.<init>(r13, r14)
        L68:
            org.jboss.netty.util.internal.LinkedTransferQueue$Node r4 = r12.tryAppend(r2, r14)
            if (r4 != 0) goto L6f
            goto La
        L6f:
            if (r1 == r8) goto L81
            r0 = 3
            if (r1 != r0) goto L75
            r6 = 1
        L75:
            r0 = r12
            r1 = r2
            r2 = r4
            r3 = r13
            r4 = r6
            r5 = r16
            java.lang.Object r0 = r0.awaitMatch(r1, r2, r3, r4, r5)
            return r0
        L81:
            return r3
        */
        throw new UnsupportedOperationException("Method not decompiled: org.jboss.netty.util.internal.LinkedTransferQueue.xfer(java.lang.Object, boolean, int, long):java.lang.Object");
    }

    private Node tryAppend(Node node, boolean z) {
        Node node2;
        Node node3;
        Node node4 = this.tail;
        Node node5 = node4;
        while (true) {
            Node node6 = null;
            if (node4 == null && (node4 = this.head) == null) {
                if (casHead(null, node)) {
                    return node;
                }
            } else {
                if (node4.cannotPrecede(z)) {
                    return null;
                }
                Node node7 = node4.next;
                if (node7 != null) {
                    if (node4 != node5 && node5 != (node2 = this.tail)) {
                        node5 = node2;
                        node6 = node5;
                    } else if (node4 != node7) {
                        node6 = node7;
                    }
                    node4 = node6;
                } else {
                    if (node4.casNext(null, node)) {
                        if (node4 != node5) {
                            do {
                                if ((this.tail == node5 && casTail(node5, node)) || (node5 = this.tail) == null || (node3 = node5.next) == null || (node = node3.next) == null) {
                                    break;
                                }
                            } while (node != node5);
                        }
                        return node4;
                    }
                    node4 = node4.next;
                }
            }
        }
    }

    private E awaitMatch(Node node, Node node2, E e, boolean z, long j) {
        long jNanoTime = z ? System.nanoTime() : 0L;
        Thread threadCurrentThread = Thread.currentThread();
        int iSpinsFor = -1;
        ThreadLocalRandom threadLocalRandomCurrent = null;
        while (true) {
            Object obj = node.item;
            if (obj != e) {
                node.forgetContents();
                return (E) cast(obj);
            }
            if ((threadCurrentThread.isInterrupted() || (z && j <= 0)) && node.casItem(e, node)) {
                unsplice(node2, node);
                return e;
            }
            if (iSpinsFor < 0) {
                iSpinsFor = spinsFor(node2, node.isData);
                if (iSpinsFor > 0) {
                    threadLocalRandomCurrent = ThreadLocalRandom.current();
                }
            } else if (iSpinsFor > 0) {
                iSpinsFor--;
                if (threadLocalRandomCurrent.nextInt(64) == 0) {
                    Thread.yield();
                }
            } else if (node.waiter == null) {
                node.waiter = threadCurrentThread;
            } else if (z) {
                long jNanoTime2 = System.nanoTime();
                j -= jNanoTime2 - jNanoTime;
                if (j > 0) {
                    LockSupport.parkNanos(j);
                }
                jNanoTime = jNanoTime2;
            } else {
                LockSupport.park();
            }
        }
    }

    private static int spinsFor(Node node, boolean z) {
        if (!MP || node == null) {
            return 0;
        }
        if (node.isData != z) {
            return Opcodes.CHECKCAST;
        }
        if (node.isMatched()) {
            return 128;
        }
        return node.waiter == null ? 64 : 0;
    }

    final Node succ(Node node) {
        Node node2 = node.next;
        return node == node2 ? this.head : node2;
    }

    private Node firstOfMode(boolean z) {
        Node nodeSucc = this.head;
        while (nodeSucc != null) {
            if (nodeSucc.isMatched()) {
                nodeSucc = succ(nodeSucc);
            } else {
                if (nodeSucc.isData == z) {
                    return nodeSucc;
                }
                return null;
            }
        }
        return null;
    }

    private E firstDataItem() {
        Node nodeSucc = this.head;
        while (nodeSucc != null) {
            Object obj = nodeSucc.item;
            if (nodeSucc.isData) {
                if (obj != null && obj != nodeSucc) {
                    return (E) cast(obj);
                }
            } else if (obj == null) {
                return null;
            }
            nodeSucc = succ(nodeSucc);
        }
        return null;
    }

    private int countOfMode(boolean z) {
        int i;
        Node node = this.head;
        loop0: while (true) {
            i = 0;
            while (node != null) {
                if (!node.isMatched()) {
                    if (node.isData == z) {
                        i++;
                        if (i == Integer.MAX_VALUE) {
                            break loop0;
                        }
                    } else {
                        return 0;
                    }
                }
                Node node2 = node.next;
                if (node2 != node) {
                    node = node2;
                }
            }
            node = this.head;
        }
        return i;
    }

    final class Itr implements Iterator<E> {
        private Node lastPred;
        private Node lastRet;
        private E nextItem;
        private Node nextNode;

        private void advance(Node node) {
            this.lastPred = this.lastRet;
            this.lastRet = node;
            Node nodeSucc = node == null ? LinkedTransferQueue.this.head : LinkedTransferQueue.this.succ(node);
            while (nodeSucc != null) {
                Object obj = nodeSucc.item;
                if (nodeSucc.isData) {
                    if (obj != null && obj != nodeSucc) {
                        this.nextItem = (E) LinkedTransferQueue.cast(obj);
                        this.nextNode = nodeSucc;
                        return;
                    }
                } else if (obj == null) {
                    break;
                }
                nodeSucc = LinkedTransferQueue.this.succ(nodeSucc);
            }
            this.nextNode = null;
        }

        Itr() {
            advance(null);
        }

        @Override // java.util.Iterator
        public final boolean hasNext() {
            return this.nextNode != null;
        }

        @Override // java.util.Iterator
        public final E next() {
            Node node = this.nextNode;
            if (node == null) {
                throw new NoSuchElementException();
            }
            E e = this.nextItem;
            advance(node);
            return e;
        }

        @Override // java.util.Iterator
        public final void remove() {
            Node node = this.lastRet;
            if (node == null) {
                throw new IllegalStateException();
            }
            if (node.tryMatchData()) {
                LinkedTransferQueue.this.unsplice(this.lastPred, node);
            }
        }
    }

    final void unsplice(Node node, Node node2) {
        node2.forgetContents();
        if (node == null || node == node2 || node.next != node2) {
            return;
        }
        Node node3 = node2.next;
        if (node3 != null && (node3 == node2 || !node.casNext(node2, node3) || !node.isMatched())) {
            return;
        }
        while (true) {
            Node node4 = this.head;
            if (node4 == node || node4 == node2 || node4 == null) {
                return;
            }
            if (node4.isMatched()) {
                Node node5 = node4.next;
                if (node5 == null) {
                    return;
                }
                if (node5 != node4 && casHead(node4, node5)) {
                    node4.forgetNext();
                }
            } else {
                if (node.next == node || node2.next == node2) {
                    return;
                }
                while (true) {
                    int i = this.sweepVotes;
                    if (i < 32) {
                        if (casSweepVotes(i, i + 1)) {
                            return;
                        }
                    } else if (casSweepVotes(i, 0)) {
                        sweep();
                        return;
                    }
                }
            }
        }
    }

    private void sweep() {
        Node node = this.head;
        while (node != null) {
            Node node2 = node.next;
            if (node2 == null) {
                return;
            }
            if (node == node2) {
                node = this.head;
            } else if (node2.isMatched()) {
                Node node3 = node2.next;
                if (node3 == null) {
                    return;
                } else {
                    node.casNext(node2, node3);
                }
            } else {
                node = node2;
            }
        }
    }

    private boolean findAndRemove(Object obj) {
        if (obj == null) {
            return false;
        }
        Node node = this.head;
        while (true) {
            Node node2 = null;
            while (node != null) {
                Object obj2 = node.item;
                if (node.isData) {
                    if (obj2 != null && obj2 != node && obj.equals(obj2) && node.tryMatchData()) {
                        unsplice(node2, node);
                        return true;
                    }
                } else if (obj2 == null) {
                    return false;
                }
                Node node3 = node.next;
                if (node3 == node) {
                    break;
                }
                node2 = node;
                node = node3;
            }
            return false;
            node = this.head;
        }
    }

    public LinkedTransferQueue() {
    }

    public LinkedTransferQueue(Collection<? extends E> collection) {
        this();
        addAll(collection);
    }

    @Override // java.util.concurrent.BlockingQueue
    public void put(E e) {
        xfer(e, true, 1, 0L);
    }

    @Override // java.util.concurrent.BlockingQueue
    public boolean offer(E e, long j, TimeUnit timeUnit) {
        xfer(e, true, 1, 0L);
        return true;
    }

    public boolean offer(E e) {
        xfer(e, true, 1, 0L);
        return true;
    }

    @Override // java.util.AbstractQueue, java.util.AbstractCollection, java.util.Collection, java.util.Queue, java.util.concurrent.BlockingQueue
    public boolean add(E e) {
        xfer(e, true, 1, 0L);
        return true;
    }

    public boolean tryTransfer(E e) {
        return xfer(e, true, 0, 0L) == null;
    }

    public void transfer(E e) throws InterruptedException {
        if (xfer(e, true, 2, 0L) == null) {
            return;
        }
        Thread.interrupted();
        throw new InterruptedException();
    }

    public boolean tryTransfer(E e, long j, TimeUnit timeUnit) throws InterruptedException {
        if (xfer(e, true, 3, timeUnit.toNanos(j)) == null) {
            return true;
        }
        if (Thread.interrupted()) {
            throw new InterruptedException();
        }
        return false;
    }

    @Override // java.util.concurrent.BlockingQueue
    public E take() throws InterruptedException {
        E eXfer = xfer(null, false, 2, 0L);
        if (eXfer != null) {
            return eXfer;
        }
        Thread.interrupted();
        throw new InterruptedException();
    }

    @Override // java.util.concurrent.BlockingQueue
    public E poll(long j, TimeUnit timeUnit) throws InterruptedException {
        E eXfer = xfer(null, false, 3, timeUnit.toNanos(j));
        if (eXfer == null && Thread.interrupted()) {
            throw new InterruptedException();
        }
        return eXfer;
    }

    public E poll() {
        return xfer(null, false, 0, 0L);
    }

    @Override // java.util.concurrent.BlockingQueue
    public int drainTo(Collection<? super E> collection) {
        collection.getClass();
        if (collection == this) {
            throw new IllegalArgumentException();
        }
        int i = 0;
        while (true) {
            E ePoll = poll();
            if (ePoll == null) {
                return i;
            }
            collection.add(ePoll);
            i++;
        }
    }

    @Override // java.util.concurrent.BlockingQueue
    public int drainTo(Collection<? super E> collection, int i) {
        collection.getClass();
        if (collection == this) {
            throw new IllegalArgumentException();
        }
        int i2 = 0;
        while (i2 < i) {
            E ePoll = poll();
            if (ePoll == null) {
                break;
            }
            collection.add(ePoll);
            i2++;
        }
        return i2;
    }

    @Override // java.util.AbstractCollection, java.util.Collection, java.lang.Iterable
    public Iterator<E> iterator() {
        return new Itr();
    }

    @Override // java.util.Queue
    public E peek() {
        return firstDataItem();
    }

    @Override // java.util.AbstractCollection, java.util.Collection
    public boolean isEmpty() {
        Node nodeSucc = this.head;
        while (nodeSucc != null) {
            if (nodeSucc.isMatched()) {
                nodeSucc = succ(nodeSucc);
            } else {
                return !nodeSucc.isData;
            }
        }
        return true;
    }

    public boolean hasWaitingConsumer() {
        return firstOfMode(false) != null;
    }

    @Override // java.util.AbstractCollection, java.util.Collection
    public int size() {
        return countOfMode(true);
    }

    public int getWaitingConsumerCount() {
        return countOfMode(false);
    }

    @Override // java.util.AbstractCollection, java.util.Collection, java.util.concurrent.BlockingQueue
    public boolean remove(Object obj) {
        return findAndRemove(obj);
    }

    private void writeObject(ObjectOutputStream objectOutputStream) throws IOException {
        objectOutputStream.defaultWriteObject();
        Iterator<E> it = iterator();
        while (it.hasNext()) {
            objectOutputStream.writeObject(it.next());
        }
        objectOutputStream.writeObject(null);
    }

    /* JADX WARN: Multi-variable type inference failed */
    private void readObject(ObjectInputStream objectInputStream) throws ClassNotFoundException, IOException {
        objectInputStream.defaultReadObject();
        while (true) {
            Object object = objectInputStream.readObject();
            if (object == null) {
                return;
            } else {
                offer(object);
            }
        }
    }
}
