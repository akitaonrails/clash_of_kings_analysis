package com.elex.timeline.view.viewholder;

import android.content.Context;
import android.view.View;
import android.widget.TextView;
import androidx.recyclerview.widget.RecyclerView;
import com.elex.timeline.R;
import com.elex.timeline.manager.ImagerManager;
import com.elex.timeline.manager.UserManager;
import com.elex.timeline.model.MsgInfo;
import com.elex.timeline.model.User;
import com.elex.timeline.utils.AvatarBoxUtils;
import com.elex.timeline.utils.CommonUtils;
import com.elex.timeline.utils.TimeUtil;
import com.elex.timeline.widget.PhotoView;

/* JADX INFO: loaded from: classes3.dex */
public class ChatMsgViewHolder extends RecyclerView.ViewHolder {
    private TextView contentTextView;
    private PhotoView headphotoImageView;
    protected Context mcontext;
    private TextView timeTextView;

    public ChatMsgViewHolder(Context context, View view) {
        super(view);
        this.mcontext = context;
        this.headphotoImageView = (PhotoView) view.findViewById(R.id.headphoto_img);
        this.contentTextView = (TextView) view.findViewById(R.id.content_tv);
        this.timeTextView = (TextView) view.findViewById(R.id.time_tv);
    }

    public void update(MsgInfo msgInfo, User user) {
        if (msgInfo == null) {
            return;
        }
        this.timeTextView.setText(TimeUtil.getTimeFormatChat(msgInfo.getSendLocalTime()));
        this.contentTextView.setText(msgInfo.getText());
        if (msgInfo.isSend()) {
            ImagerManager.getInstance().load(this.itemView.getContext(), 0, CommonUtils.getHeadPic(UserManager.getInstance().user), this.headphotoImageView.getAvatarView(), R.drawable.default_headphoto);
            AvatarBoxUtils.load(this.mcontext, this.headphotoImageView.getFrameView(), UserManager.getInstance().user.getHeadBoxImagePath());
        } else {
            ImagerManager.getInstance().load(this.itemView.getContext(), 0, CommonUtils.getHeadPic(user), this.headphotoImageView.getAvatarView(), R.drawable.default_headphoto);
            AvatarBoxUtils.load(this.mcontext, this.headphotoImageView.getFrameView(), user.getHeadBoxImagePath());
        }
    }
}
