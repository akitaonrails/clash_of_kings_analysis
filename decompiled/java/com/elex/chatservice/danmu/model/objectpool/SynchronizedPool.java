package com.elex.chatservice.danmu.model.objectpool;

import com.elex.chatservice.danmu.model.objectpool.Poolable;

/* JADX INFO: loaded from: classes3.dex */
class SynchronizedPool<T extends Poolable<T>> implements Pool<T> {
    private final Object mLock;
    private final Pool<T> mPool;

    public SynchronizedPool(Pool<T> pool) {
        this.mPool = pool;
        this.mLock = this;
    }

    public SynchronizedPool(Pool<T> pool, Object obj) {
        this.mPool = pool;
        this.mLock = obj;
    }

    @Override // com.elex.chatservice.danmu.model.objectpool.Pool
    public T acquire() {
        T t;
        synchronized (this.mLock) {
            t = (T) this.mPool.acquire();
        }
        return t;
    }

    @Override // com.elex.chatservice.danmu.model.objectpool.Pool
    public void release(T t) {
        synchronized (this.mLock) {
            this.mPool.release(t);
        }
    }
}
