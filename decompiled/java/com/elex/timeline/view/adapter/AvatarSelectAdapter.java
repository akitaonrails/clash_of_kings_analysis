package com.elex.timeline.view.adapter;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.ImageView;
import android.widget.TextView;
import com.elex.chatservice.model.LanguageManager;
import com.elex.timeline.R;
import com.elex.timeline.model.HeadBox;
import com.elex.timeline.utils.AvatarBoxUtils;
import com.elex.timeline.utils.TimeLineLanguageKeys;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class AvatarSelectAdapter extends BaseAdapter {
    private int mChoicePosition = -1;
    private Context mContext;
    private List<HeadBox> mData;

    @Override // android.widget.Adapter
    public long getItemId(int i) {
        return i;
    }

    public AvatarSelectAdapter(Context context) {
        this.mContext = context;
    }

    @Override // android.widget.Adapter
    public int getCount() {
        List<HeadBox> list = this.mData;
        if (list == null) {
            return 0;
        }
        return list.size();
    }

    @Override // android.widget.Adapter
    public HeadBox getItem(int i) {
        List<HeadBox> list = this.mData;
        if (list == null) {
            return null;
        }
        return list.get(i);
    }

    @Override // android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        AvatarSelectViewHolder avatarSelectViewHolder;
        if (view == null) {
            view = LayoutInflater.from(viewGroup.getContext()).inflate(R.layout.avatar_item, viewGroup, false);
            avatarSelectViewHolder = new AvatarSelectViewHolder(view);
        } else {
            avatarSelectViewHolder = (AvatarSelectViewHolder) view.getTag();
        }
        avatarSelectViewHolder.update(this.mContext, getItem(i), isChoice(i));
        return view;
    }

    private boolean isChoice(int i) {
        return this.mChoicePosition == i;
    }

    public void setChoice(int i) {
        if (this.mChoicePosition == i) {
            return;
        }
        this.mChoicePosition = i;
        notifyDataSetChanged();
    }

    public void update(List<HeadBox> list) {
        if (list == this.mData) {
            return;
        }
        this.mData = list;
        notifyDataSetChanged();
    }

    public static class AvatarSelectViewHolder {
        protected ImageView mChoiceView;
        protected ImageView mFrameView;
        protected ImageView mLockView;
        protected TextView mUseView;

        public AvatarSelectViewHolder(View view) {
            this.mChoiceView = (ImageView) view.findViewById(R.id.avatar_choice);
            this.mFrameView = (ImageView) view.findViewById(R.id.avatar_frame);
            this.mLockView = (ImageView) view.findViewById(R.id.avatar_lock);
            TextView textView = (TextView) view.findViewById(R.id.avatar_use);
            this.mUseView = textView;
            textView.setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_HEAD_USING));
            view.setTag(this);
        }

        public void update(Context context, HeadBox headBox, boolean z) {
            if (context == null || headBox == null) {
                return;
            }
            AvatarBoxUtils.load(context, this.mFrameView, headBox.getImagePath());
            if (headBox.isLock()) {
                this.mLockView.setVisibility(0);
                AvatarBoxUtils.load(context, this.mLockView, headBox.getLockIcon());
            } else {
                this.mLockView.setVisibility(4);
                this.mLockView.setImageDrawable(null);
            }
            if (z) {
                AvatarBoxUtils.load(context, this.mChoiceView, AvatarBoxUtils.getBoxChoicePath());
            } else {
                this.mChoiceView.setImageDrawable(null);
            }
            this.mUseView.setVisibility(headBox.isUse() ? 0 : 4);
        }
    }
}
