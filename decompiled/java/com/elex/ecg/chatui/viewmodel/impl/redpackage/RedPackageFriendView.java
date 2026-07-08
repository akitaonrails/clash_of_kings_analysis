package com.elex.ecg.chatui.viewmodel.impl.redpackage;

import android.graphics.drawable.Drawable;
import android.text.TextUtils;
import com.elex.ecg.chatui.data.model.IRedPackageDetail;
import com.elex.ecg.chatui.helper.AvatarHelper;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.viewmodel.IRedPackageFriendView;
import com.elex.ecg.chatui.widget.AvatarView;
import java.text.SimpleDateFormat;
import java.util.Locale;

/* JADX INFO: loaded from: classes3.dex */
public class RedPackageFriendView implements IRedPackageFriendView {
    private static final SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.getDefault());
    private final RedPackageDetailView redPackageDetailView;
    private final IRedPackageDetail.IRedPackageFriend redPackageFriend;

    @Override // com.elex.ecg.chatui.viewmodel.IAvatarView
    public void showPlayer() {
    }

    public RedPackageFriendView(IRedPackageDetail.IRedPackageFriend iRedPackageFriend, RedPackageDetailView redPackageDetailView) {
        this.redPackageFriend = iRedPackageFriend;
        this.redPackageDetailView = redPackageDetailView;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageFriendView
    public IRedPackageDetail.IRedPackageFriend getRedPackageFriend() {
        return this.redPackageFriend;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageFriendView
    public String getTitle() {
        if (this.redPackageFriend.isSender()) {
            if (TextUtils.isEmpty(this.redPackageFriend.getFriend().getName())) {
                return "";
            }
            return LanguageManager.getLangKey(LanguageKey.KEY_RED_PACKAGE_DETAIL_TIP, this.redPackageFriend.getFriend().getName());
        }
        return this.redPackageFriend.getFriend().getName();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageFriendView
    public String getContent() {
        return formatter.format(Long.valueOf(this.redPackageFriend.getTime()));
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageFriendView
    public String getReceiveCount() {
        return this.redPackageFriend.getReceiverCount() + "";
    }

    @Override // com.elex.ecg.chatui.viewmodel.IRedPackageFriendView
    public Drawable getIconDrawable() {
        return this.redPackageDetailView.getIconDrawable();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IAvatarView
    public void setAvatar(AvatarView avatarView) {
        if (avatarView != null) {
            AvatarHelper.setAvatar(avatarView, this.redPackageFriend.getFriend());
        }
    }
}
