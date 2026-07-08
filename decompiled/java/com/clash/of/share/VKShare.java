package com.clash.of.share;

import android.app.Activity;
import com.clash.of.vk.VkShareUtil;

/* JADX INFO: loaded from: classes.dex */
public class VKShare extends BaseShare {
    @Override // com.clash.of.share.BaseShare
    protected int getDefaultType() {
        return 5;
    }

    @Override // com.clash.of.share.BaseShare
    protected void handlerNotSupport(ShareContent shareContent) {
    }

    @Override // com.clash.of.share.BaseShare
    protected boolean isSupport() {
        return true;
    }

    protected VKShare() {
    }

    @Override // com.clash.of.share.BaseShare
    public void init(Activity activity) {
        super.init(activity);
        VkShareUtil.init(activity);
    }

    @Override // com.clash.of.share.BaseShare
    public void destroy() {
        super.destroy();
        VkShareUtil.destroy();
    }

    @Override // com.clash.of.share.BaseShare
    protected void shareInner(ShareContent shareContent) {
        VkShareUtil.shareVK(shareContent);
    }
}
