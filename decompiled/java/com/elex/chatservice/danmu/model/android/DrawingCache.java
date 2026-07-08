package com.elex.chatservice.danmu.model.android;

import com.elex.chatservice.danmu.model.IDrawingCache;
import com.elex.chatservice.danmu.model.objectpool.Poolable;

/* JADX INFO: loaded from: classes3.dex */
public class DrawingCache implements IDrawingCache<DrawingCacheHolder>, Poolable<DrawingCache> {
    private boolean mIsPooled;
    private DrawingCache mNextElement;
    private int mSize = 0;
    private int referenceCount = 0;
    private final DrawingCacheHolder mHolder = new DrawingCacheHolder();

    @Override // com.elex.chatservice.danmu.model.IDrawingCache
    public void build(int i, int i2, int i3, boolean z) {
        this.mHolder.buildCache(i, i2, i3, z);
        this.mSize = this.mHolder.bitmap.getRowBytes() * this.mHolder.bitmap.getHeight();
    }

    @Override // com.elex.chatservice.danmu.model.IDrawingCache
    public void erase() {
        this.mHolder.erase();
    }

    /* JADX WARN: Can't rename method to resolve collision */
    @Override // com.elex.chatservice.danmu.model.IDrawingCache
    public DrawingCacheHolder get() {
        if (this.mHolder.bitmap == null) {
            return null;
        }
        return this.mHolder;
    }

    @Override // com.elex.chatservice.danmu.model.IDrawingCache
    public void destroy() {
        DrawingCacheHolder drawingCacheHolder = this.mHolder;
        if (drawingCacheHolder != null) {
            drawingCacheHolder.recycle();
        }
        this.mSize = 0;
        this.referenceCount = 0;
    }

    @Override // com.elex.chatservice.danmu.model.IDrawingCache
    public int size() {
        return this.mSize;
    }

    @Override // com.elex.chatservice.danmu.model.objectpool.Poolable
    public void setNextPoolable(DrawingCache drawingCache) {
        this.mNextElement = drawingCache;
    }

    /* JADX WARN: Can't rename method to resolve collision */
    @Override // com.elex.chatservice.danmu.model.objectpool.Poolable
    public DrawingCache getNextPoolable() {
        return this.mNextElement;
    }

    @Override // com.elex.chatservice.danmu.model.objectpool.Poolable
    public boolean isPooled() {
        return this.mIsPooled;
    }

    @Override // com.elex.chatservice.danmu.model.objectpool.Poolable
    public void setPooled(boolean z) {
        this.mIsPooled = z;
    }

    @Override // com.elex.chatservice.danmu.model.IDrawingCache
    public synchronized boolean hasReferences() {
        return this.referenceCount > 0;
    }

    @Override // com.elex.chatservice.danmu.model.IDrawingCache
    public synchronized void increaseReference() {
        this.referenceCount++;
    }

    @Override // com.elex.chatservice.danmu.model.IDrawingCache
    public synchronized void decreaseReference() {
        this.referenceCount--;
    }

    @Override // com.elex.chatservice.danmu.model.IDrawingCache
    public int width() {
        return this.mHolder.width;
    }

    @Override // com.elex.chatservice.danmu.model.IDrawingCache
    public int height() {
        return this.mHolder.height;
    }
}
