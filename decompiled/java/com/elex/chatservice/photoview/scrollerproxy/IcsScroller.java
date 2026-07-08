package com.elex.chatservice.photoview.scrollerproxy;

import android.content.Context;

/* JADX INFO: loaded from: classes3.dex */
public class IcsScroller extends GingerScroller {
    public IcsScroller(Context context) {
        super(context);
    }

    @Override // com.elex.chatservice.photoview.scrollerproxy.GingerScroller, com.elex.chatservice.photoview.scrollerproxy.ScrollerProxy
    public boolean computeScrollOffset() {
        return this.mScroller.computeScrollOffset();
    }
}
