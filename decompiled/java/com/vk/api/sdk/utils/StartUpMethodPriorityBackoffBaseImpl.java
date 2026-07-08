package com.vk.api.sdk.utils;

import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.vk.api.sdk.utils.log.Logger;
import java.util.Collection;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.locks.Condition;
import java.util.concurrent.locks.ReentrantLock;
import kotlin.Metadata;
import kotlin.Unit;
import kotlin.jvm.internal.Intrinsics;
import org.cocos2dx.lib.Cocos2dxEditBoxDialog;

/* JADX INFO: compiled from: StartUpMethodPriorityBackoffBaseImpl.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000F\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u001e\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010%\n\u0002\u0010\b\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u0002\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u000b\u0018\u0000 \u001e2\u00020\u0001:\u0001\u001eB)\u0012\f\u0010\u0002\u001a\b\u0012\u0004\u0012\u00020\u00040\u0003\u0012\f\u0010\u0005\u001a\b\u0012\u0004\u0012\u00020\u00040\u0003\u0012\u0006\u0010\u0006\u001a\u00020\u0007¢\u0006\u0002\u0010\bJ\b\u0010\u0011\u001a\u00020\u0012H\u0016J\b\u0010\u0013\u001a\u00020\u0014H\u0016J\b\u0010\u0015\u001a\u00020\u000bH\u0016J\u0010\u0010\u0016\u001a\u00020\u00122\u0006\u0010\u0017\u001a\u00020\u0004H\u0002J\b\u0010\u0018\u001a\u00020\u0012H\u0002J\u0018\u0010\u0019\u001a\u00020\u00122\u0006\u0010\u001a\u001a\u00020\u000b2\u0006\u0010\u0017\u001a\u00020\u0004H\u0016J\u0010\u0010\u001b\u001a\u00020\u00142\u0006\u0010\u0017\u001a\u00020\u0004H\u0016J\u0014\u0010\u001c\u001a\u00020\u0012*\u00020\u00072\u0006\u0010\u001d\u001a\u00020\u0004H\u0002R\u0014\u0010\u0005\u001a\b\u0012\u0004\u0012\u00020\u00040\u0003X\u0082\u0004¢\u0006\u0002\n\u0000R\u001a\u0010\t\u001a\u000e\u0012\u0004\u0012\u00020\u000b\u0012\u0004\u0012\u00020\f0\nX\u0082\u0004¢\u0006\u0002\n\u0000R\u000e\u0010\u0006\u001a\u00020\u0007X\u0082\u0004¢\u0006\u0002\n\u0000R\u000e\u0010\r\u001a\u00020\u000eX\u0082\u0004¢\u0006\u0002\n\u0000R\u0014\u0010\u000f\u001a\b\u0012\u0004\u0012\u00020\u00040\u0010X\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006\u001f"}, d2 = {"Lcom/vk/api/sdk/utils/StartUpMethodPriorityBackoffBaseImpl;", "Lcom/vk/api/sdk/utils/ApiMethodPriorityBackoff;", "startUpPriorityMethods", "", "", "exceptionMethods", "logger", "Lcom/vk/api/sdk/utils/log/Logger;", "(Ljava/util/Collection;Ljava/util/Collection;Lcom/vk/api/sdk/utils/log/Logger;)V", "locks", "", "", "Ljava/util/concurrent/locks/Condition;", "operationsLock", "Ljava/util/concurrent/locks/ReentrantLock;", "startUpMethodsQueue", "Ljava/util/concurrent/CopyOnWriteArrayList;", "clear", "", "isActive", "", "newId", "notifyAwaiters", "methodName", "notifyLocks", "processMethod", AuthorizationResponseParser.CLIENT_ID_STATE, "shouldWait", Cocos2dxEditBoxDialog.TAG, "msg", "Companion", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class StartUpMethodPriorityBackoffBaseImpl implements ApiMethodPriorityBackoff {
    public static final long METHOD_WAIT_TIMEOUT = 500;
    private final Collection<String> exceptionMethods;
    private final Map<Integer, Condition> locks;
    private final Logger logger;
    private final ReentrantLock operationsLock;
    private final CopyOnWriteArrayList<String> startUpMethodsQueue;
    private static final AtomicInteger idGenerator = new AtomicInteger();

    public StartUpMethodPriorityBackoffBaseImpl(Collection<String> startUpPriorityMethods, Collection<String> exceptionMethods, Logger logger) {
        Intrinsics.checkNotNullParameter(startUpPriorityMethods, "startUpPriorityMethods");
        Intrinsics.checkNotNullParameter(exceptionMethods, "exceptionMethods");
        Intrinsics.checkNotNullParameter(logger, "logger");
        this.exceptionMethods = exceptionMethods;
        this.logger = logger;
        this.locks = new LinkedHashMap();
        this.operationsLock = new ReentrantLock();
        CopyOnWriteArrayList<String> copyOnWriteArrayList = new CopyOnWriteArrayList<>();
        copyOnWriteArrayList.addAll(startUpPriorityMethods);
        this.startUpMethodsQueue = copyOnWriteArrayList;
    }

    @Override // com.vk.api.sdk.utils.ApiMethodPriorityBackoff
    public boolean isActive() {
        return !this.startUpMethodsQueue.isEmpty();
    }

    @Override // com.vk.api.sdk.utils.ApiMethodPriorityBackoff
    public int newId() {
        int iIncrementAndGet = idGenerator.incrementAndGet();
        ReentrantLock reentrantLock = this.operationsLock;
        reentrantLock.lock();
        try {
            Map<Integer, Condition> map = this.locks;
            Integer numValueOf = Integer.valueOf(iIncrementAndGet);
            Condition conditionNewCondition = this.operationsLock.newCondition();
            Intrinsics.checkNotNullExpressionValue(conditionNewCondition, "operationsLock.newCondition()");
            map.put(numValueOf, conditionNewCondition);
            Unit unit = Unit.INSTANCE;
            return iIncrementAndGet;
        } finally {
            reentrantLock.unlock();
        }
    }

    @Override // com.vk.api.sdk.utils.ApiMethodPriorityBackoff
    public boolean shouldWait(String methodName) {
        Intrinsics.checkNotNullParameter(methodName, "methodName");
        ReentrantLock reentrantLock = this.operationsLock;
        reentrantLock.lock();
        try {
            boolean z = false;
            if (this.exceptionMethods.contains(methodName)) {
                notifyAwaiters(methodName);
                return false;
            }
            if (!this.startUpMethodsQueue.isEmpty() && !this.startUpMethodsQueue.contains(methodName)) {
                z = true;
            }
            if (!z) {
                notifyAwaiters(methodName);
            }
            return z;
        } finally {
            reentrantLock.unlock();
        }
    }

    @Override // com.vk.api.sdk.utils.ApiMethodPriorityBackoff
    public void processMethod(int clientId, String methodName) {
        Intrinsics.checkNotNullParameter(methodName, "methodName");
        ReentrantLock reentrantLock = this.operationsLock;
        reentrantLock.lock();
        try {
            Condition condition = this.locks.get(Integer.valueOf(clientId));
            if (condition == null) {
                return;
            }
            if (shouldWait(methodName)) {
                debug(this.logger, "should wait for " + methodName + " queue.size:" + this.startUpMethodsQueue.size());
                condition.await(500L, TimeUnit.MILLISECONDS);
            }
            Unit unit = Unit.INSTANCE;
        } finally {
            reentrantLock.unlock();
        }
    }

    @Override // com.vk.api.sdk.utils.ApiMethodPriorityBackoff
    public void clear() {
        ReentrantLock reentrantLock = this.operationsLock;
        reentrantLock.lock();
        try {
            debug(this.logger, "clear startup method queue");
            this.startUpMethodsQueue.clear();
            notifyLocks();
            this.locks.clear();
            Unit unit = Unit.INSTANCE;
        } finally {
            reentrantLock.unlock();
        }
    }

    private final void notifyLocks() {
        Iterator<T> it = this.locks.values().iterator();
        while (it.hasNext()) {
            ((Condition) it.next()).signalAll();
        }
    }

    private final void notifyAwaiters(String methodName) {
        debug(this.logger, "notifyMethodCall:" + methodName);
        if (this.startUpMethodsQueue.isEmpty()) {
            notifyLocks();
            return;
        }
        if (this.startUpMethodsQueue.contains(methodName)) {
            this.startUpMethodsQueue.remove(methodName);
            debug(this.logger, "remove method from name " + methodName);
            notifyLocks();
        }
    }

    private final void debug(Logger logger, String str) {
        Logger.DefaultImpls.log$default(this.logger, Logger.LogLevel.DEBUG, "StartUpMethodPriorityBackoffBaseImpl:" + str, null, 4, null);
    }
}
