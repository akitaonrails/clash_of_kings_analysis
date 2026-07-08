package com.twitter.sdk.android.tweetui.internal;

import android.view.View;

/* JADX INFO: loaded from: classes3.dex */
public interface HighlightedClickableSpan {
    boolean isSelected();

    void onClick(View view);

    void select(boolean z);
}
