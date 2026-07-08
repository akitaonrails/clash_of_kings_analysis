package org.jboss.netty.util;

import com.alibaba.fastjson.asm.Opcodes;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.concurrent.Executors;
import java.util.concurrent.ThreadFactory;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.locks.ReadWriteLock;
import java.util.concurrent.locks.ReentrantReadWriteLock;
import org.jboss.netty.logging.InternalLogger;
import org.jboss.netty.logging.InternalLoggerFactory;
import org.jboss.netty.util.internal.ConcurrentIdentityHashMap;
import org.jboss.netty.util.internal.ReusableIterator;
import org.jboss.netty.util.internal.SharedResourceMisuseDetector;

/* JADX INFO: loaded from: classes7.dex */
public class HashedWheelTimer implements Timer {
    final ReusableIterator<HashedWheelTimeout>[] iterators;
    final ReadWriteLock lock;
    final int mask;
    private final long roundDuration;
    final AtomicBoolean shutdown;
    final long tickDuration;
    final Set<HashedWheelTimeout>[] wheel;
    volatile int wheelCursor;
    private final Worker worker;
    final Thread workerThread;
    static final InternalLogger logger = InternalLoggerFactory.getInstance((Class<?>) HashedWheelTimer.class);
    private static final AtomicInteger id = new AtomicInteger();
    private static final SharedResourceMisuseDetector misuseDetector = new SharedResourceMisuseDetector(HashedWheelTimer.class);

    private static int normalizeTicksPerWheel(int i) {
        int i2 = 1;
        while (i2 < i) {
            i2 <<= 1;
        }
        return i2;
    }

    public HashedWheelTimer() {
        this(Executors.defaultThreadFactory());
    }

    public HashedWheelTimer(long j, TimeUnit timeUnit) {
        this(Executors.defaultThreadFactory(), j, timeUnit);
    }

    public HashedWheelTimer(long j, TimeUnit timeUnit, int i) {
        this(Executors.defaultThreadFactory(), j, timeUnit, i);
    }

    public HashedWheelTimer(ThreadFactory threadFactory) {
        this(threadFactory, 100L, TimeUnit.MILLISECONDS);
    }

    public HashedWheelTimer(ThreadFactory threadFactory, long j, TimeUnit timeUnit) {
        this(threadFactory, j, timeUnit, 512);
    }

    public HashedWheelTimer(ThreadFactory threadFactory, long j, TimeUnit timeUnit, int i) {
        Worker worker = new Worker();
        this.worker = worker;
        this.shutdown = new AtomicBoolean();
        this.lock = new ReentrantReadWriteLock();
        if (threadFactory == null) {
            throw new NullPointerException("threadFactory");
        }
        if (timeUnit == null) {
            throw new NullPointerException("unit");
        }
        if (j <= 0) {
            throw new IllegalArgumentException("tickDuration must be greater than 0: " + j);
        }
        if (i <= 0) {
            throw new IllegalArgumentException("ticksPerWheel must be greater than 0: " + i);
        }
        Set<HashedWheelTimeout>[] setArrCreateWheel = createWheel(i);
        this.wheel = setArrCreateWheel;
        this.iterators = createIterators(setArrCreateWheel);
        this.mask = setArrCreateWheel.length - 1;
        long millis = timeUnit.toMillis(j);
        this.tickDuration = millis;
        if (millis == Long.MAX_VALUE || millis >= Long.MAX_VALUE / ((long) setArrCreateWheel.length)) {
            throw new IllegalArgumentException("tickDuration is too long: " + millis + ' ' + timeUnit);
        }
        this.roundDuration = millis * ((long) setArrCreateWheel.length);
        this.workerThread = threadFactory.newThread(new ThreadRenamingRunnable(worker, "Hashed wheel timer #" + id.incrementAndGet()));
        misuseDetector.increase();
    }

    private static Set<HashedWheelTimeout>[] createWheel(int i) {
        if (i <= 0) {
            throw new IllegalArgumentException("ticksPerWheel must be greater than 0: " + i);
        }
        if (i > 1073741824) {
            throw new IllegalArgumentException("ticksPerWheel may not be greater than 2^30: " + i);
        }
        int iNormalizeTicksPerWheel = normalizeTicksPerWheel(i);
        Set<HashedWheelTimeout>[] setArr = new Set[iNormalizeTicksPerWheel];
        for (int i2 = 0; i2 < iNormalizeTicksPerWheel; i2++) {
            setArr[i2] = new MapBackedSet(new ConcurrentIdentityHashMap(16, 0.95f, 4));
        }
        return setArr;
    }

    private static ReusableIterator<HashedWheelTimeout>[] createIterators(Set<HashedWheelTimeout>[] setArr) {
        ReusableIterator<HashedWheelTimeout>[] reusableIteratorArr = new ReusableIterator[setArr.length];
        for (int i = 0; i < setArr.length; i++) {
            reusableIteratorArr[i] = (ReusableIterator) setArr[i].iterator();
        }
        return reusableIteratorArr;
    }

    public synchronized void start() {
        if (this.shutdown.get()) {
            throw new IllegalStateException("cannot be started once stopped");
        }
        if (!this.workerThread.isAlive()) {
            this.workerThread.start();
        }
    }

    @Override // org.jboss.netty.util.Timer
    public synchronized Set<Timeout> stop() {
        if (!this.shutdown.compareAndSet(false, true)) {
            return Collections.emptySet();
        }
        boolean z = false;
        while (this.workerThread.isAlive()) {
            this.workerThread.interrupt();
            try {
                this.workerThread.join(100L);
            } catch (InterruptedException unused) {
                z = true;
            }
        }
        if (z) {
            Thread.currentThread().interrupt();
        }
        misuseDetector.decrease();
        HashSet hashSet = new HashSet();
        for (Set<HashedWheelTimeout> set : this.wheel) {
            hashSet.addAll(set);
            set.clear();
        }
        return Collections.unmodifiableSet(hashSet);
    }

    @Override // org.jboss.netty.util.Timer
    public Timeout newTimeout(TimerTask timerTask, long j, TimeUnit timeUnit) {
        long jCurrentTimeMillis = System.currentTimeMillis();
        if (timerTask == null) {
            throw new NullPointerException("task");
        }
        if (timeUnit == null) {
            throw new NullPointerException("unit");
        }
        long millis = timeUnit.toMillis(j);
        long j2 = this.tickDuration;
        if (millis < j2) {
            millis = j2;
        }
        if (!this.workerThread.isAlive()) {
            start();
        }
        long j3 = this.roundDuration;
        long j4 = this.tickDuration;
        long j5 = ((millis % j3) / j4) + ((long) (millis % j4 != 0 ? 1 : 0));
        long j6 = jCurrentTimeMillis + millis;
        long j7 = (millis / j3) - ((long) (millis % j3 != 0 ? 0 : 1));
        this.lock.readLock().lock();
        try {
            HashedWheelTimeout hashedWheelTimeout = new HashedWheelTimeout(timerTask, j6, (int) ((((long) this.wheelCursor) + j5) & ((long) this.mask)), j7);
            this.wheel[hashedWheelTimeout.stopIndex].add(hashedWheelTimeout);
            return hashedWheelTimeout;
        } finally {
            this.lock.readLock().unlock();
        }
    }

    private final class Worker implements Runnable {
        private long startTime;
        private long tick;

        Worker() {
        }

        @Override // java.lang.Runnable
        public void run() {
            ArrayList arrayList = new ArrayList();
            this.startTime = System.currentTimeMillis();
            this.tick = 1L;
            while (!HashedWheelTimer.this.shutdown.get()) {
                waitForNextTick();
                fetchExpiredTimeouts(arrayList);
                notifyExpiredTimeouts(arrayList);
            }
        }

        private void fetchExpiredTimeouts(List<HashedWheelTimeout> list) {
            HashedWheelTimer.this.lock.writeLock().lock();
            try {
                int i = HashedWheelTimer.this.wheelCursor;
                HashedWheelTimer.this.wheelCursor = (i + 1) & HashedWheelTimer.this.mask;
                fetchExpiredTimeouts(list, HashedWheelTimer.this.iterators[i]);
            } finally {
                HashedWheelTimer.this.lock.writeLock().unlock();
            }
        }

        private void fetchExpiredTimeouts(List<HashedWheelTimeout> list, ReusableIterator<HashedWheelTimeout> reusableIterator) {
            long jCurrentTimeMillis = System.currentTimeMillis() + HashedWheelTimer.this.tickDuration;
            reusableIterator.rewind();
            while (reusableIterator.hasNext()) {
                HashedWheelTimeout next = reusableIterator.next();
                if (next.remainingRounds > 0) {
                    next.remainingRounds--;
                } else if (next.deadline < jCurrentTimeMillis) {
                    reusableIterator.remove();
                    list.add(next);
                }
            }
        }

        private void notifyExpiredTimeouts(List<HashedWheelTimeout> list) {
            for (int size = list.size() - 1; size >= 0; size--) {
                list.get(size).expire();
            }
            list.clear();
        }

        private void waitForNextTick() {
            while (true) {
                long jCurrentTimeMillis = (HashedWheelTimer.this.tickDuration * this.tick) - (System.currentTimeMillis() - this.startTime);
                if (jCurrentTimeMillis <= 0) {
                    if (HashedWheelTimer.this.tickDuration * this.tick > Long.MAX_VALUE - HashedWheelTimer.this.tickDuration) {
                        this.startTime = System.currentTimeMillis();
                        this.tick = 1L;
                        return;
                    } else {
                        this.tick++;
                        return;
                    }
                }
                try {
                    Thread.sleep(jCurrentTimeMillis);
                } catch (InterruptedException unused) {
                    if (HashedWheelTimer.this.shutdown.get()) {
                        return;
                    }
                }
            }
        }
    }

    private final class HashedWheelTimeout implements Timeout {
        private volatile boolean cancelled;
        final long deadline;
        volatile long remainingRounds;
        final int stopIndex;
        private final TimerTask task;

        HashedWheelTimeout(TimerTask timerTask, long j, int i, long j2) {
            this.task = timerTask;
            this.deadline = j;
            this.stopIndex = i;
            this.remainingRounds = j2;
        }

        @Override // org.jboss.netty.util.Timeout
        public Timer getTimer() {
            return HashedWheelTimer.this;
        }

        @Override // org.jboss.netty.util.Timeout
        public TimerTask getTask() {
            return this.task;
        }

        @Override // org.jboss.netty.util.Timeout
        public void cancel() {
            if (isExpired()) {
                return;
            }
            this.cancelled = true;
            HashedWheelTimer.this.wheel[this.stopIndex].remove(this);
        }

        @Override // org.jboss.netty.util.Timeout
        public boolean isCancelled() {
            return this.cancelled;
        }

        @Override // org.jboss.netty.util.Timeout
        public boolean isExpired() {
            return this.cancelled || System.currentTimeMillis() > this.deadline;
        }

        public void expire() {
            if (this.cancelled) {
                return;
            }
            try {
                this.task.run(this);
            } catch (Throwable th) {
                HashedWheelTimer.logger.warn("An exception was thrown by TimerTask.", th);
            }
        }

        public String toString() {
            long jCurrentTimeMillis = this.deadline - System.currentTimeMillis();
            StringBuilder sb = new StringBuilder(Opcodes.CHECKCAST);
            sb.append(getClass().getSimpleName());
            sb.append("(deadline: ");
            if (jCurrentTimeMillis > 0) {
                sb.append(jCurrentTimeMillis);
                sb.append(" ms later, ");
            } else if (jCurrentTimeMillis < 0) {
                sb.append(-jCurrentTimeMillis);
                sb.append(" ms ago, ");
            } else {
                sb.append("now, ");
            }
            if (isCancelled()) {
                sb.append(", cancelled");
            }
            sb.append(')');
            return sb.toString();
        }
    }
}
