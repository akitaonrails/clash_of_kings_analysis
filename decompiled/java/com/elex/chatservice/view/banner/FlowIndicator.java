package com.elex.chatservice.view.banner;

import com.elex.chatservice.view.banner.ViewFlow;

/* JADX INFO: loaded from: classes3.dex */
public interface FlowIndicator extends ViewFlow.ViewSwitchListener {
    void onScrolled(int i, int i2, int i3, int i4);

    void setViewFlow(ViewFlow viewFlow);
}
