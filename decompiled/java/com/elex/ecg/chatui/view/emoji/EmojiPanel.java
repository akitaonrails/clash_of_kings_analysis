package com.elex.ecg.chatui.view.emoji;

import android.content.Context;
import android.graphics.ColorMatrix;
import android.graphics.ColorMatrixColorFilter;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import android.widget.ImageView;
import android.widget.LinearLayout;
import androidx.viewpager.widget.PagerAdapter;
import androidx.viewpager.widget.ViewPager;
import com.bumptech.glide.Glide;
import com.elex.chatservice.emoj.EmojiManager;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.emoj.model.EmojiGroup;
import com.elex.chatservice.emoj.model.impl.GameEmojiGroup;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.EmojSubscribeManager;
import com.elex.chatservice.util.downzip.DownLoadEntity;
import com.elex.chatservice.view.emoj.EmojGroupEntity;
import com.elex.ecg.chatui.helper.GameAction;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.view.emoji.listener.OnEmojiClickListener;
import com.elex.ecg.chatui.view.emoji.listener.OnEmojiLongClickListener;
import com.elex.ecg.chatui.view.emoji.listener.OnEmojiSubscribeListener;
import java.util.Map;
import skin.support.content.res.SkinCompatResources;
import skin.support.widget.SkinCompatLinearLayout;

/* JADX INFO: loaded from: classes3.dex */
public class EmojiPanel extends SkinCompatLinearLayout implements ViewPager.OnPageChangeListener, OnEmojiClickListener, OnEmojiLongClickListener {
    private EmojiViewPagerIndicator emojiIndicatorView;
    private EmojiManager emojiManager;
    private PagerAdapter emojiPagerAdapter;
    private ImageView emojiSubscribeView;
    private int emojiTabLastSelectedIndex;
    private LinearLayout emojiTabLayout;
    private ImageButton[] emojiTabs;
    private ViewPager emojiViewPager;
    private OnEmojiClickListener onEmojiClickListener;
    private OnEmojiLongClickListener onEmojiLongClickListener;
    private OnEmojiSubscribeListener onEmojiSubscribeListener;

    @Override // com.elex.ecg.chatui.view.emoji.listener.OnEmojiLongClickListener
    public void onEmojiLongClick(ImageView imageView, Emoji emoji) {
    }

    @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
    public void onPageScrollStateChanged(int i) {
    }

    @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
    public void onPageScrolled(int i, float f, int i2) {
    }

    public EmojiPanel(Context context) {
        this(context, null);
    }

    public EmojiPanel(Context context, AttributeSet attributeSet) {
        this(context, attributeSet, 0);
    }

    public EmojiPanel(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.emojiTabLastSelectedIndex = -1;
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        this.emojiViewPager = (ViewPager) findViewById(R.id.ecg_chatui_emoji_panel_pager_view);
        this.emojiIndicatorView = (EmojiViewPagerIndicator) findViewById(R.id.ecg_chatui_emoji_panel_indicator_view);
        this.emojiTabLayout = (LinearLayout) findViewById(R.id.ecg_chatui_emoji_tab_layout);
        ImageView imageView = (ImageView) findViewById(R.id.ecg_chatui_emoji_panel_subscrib_btn);
        this.emojiSubscribeView = imageView;
        imageView.setVisibility(EmojiManager.getInstance().isSubscribeEnable() ? 0 : 8);
        handleEmojiEvent();
    }

    public void handleEmojiEvent() {
        this.emojiManager = EmojiManager.getInstance();
        this.emojiTabLayout.removeAllViews();
        this.emojiViewPager.removeAllViews();
        this.emojiSubscribeView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.view.emoji.EmojiPanel$$ExternalSyntheticLambda0
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m363x1bb698(view);
            }
        });
        this.emojiViewPager.addOnPageChangeListener(this);
        EmojiPagerAdapter emojiPagerAdapter = new EmojiPagerAdapter(this, this, this.emojiManager);
        this.emojiPagerAdapter = emojiPagerAdapter;
        this.emojiViewPager.setAdapter(emojiPagerAdapter);
        int count = this.emojiPagerAdapter.getCount();
        this.emojiIndicatorView.init(count);
        this.emojiIndicatorView.selectTo(this.emojiViewPager.getCurrentItem());
        this.emojiTabs = new ImageButton[count + this.emojiManager.getUnSubedEmojis().size()];
        if (this.emojiManager.isSupportRecentEmoji()) {
            this.emojiTabs[0] = inflateButton(getContext(), this.emojiManager.getRecentEmoji(), this.emojiTabLayout);
        }
        Map<String, EmojGroupEntity> subableEmojMap = EmojSubscribeManager.getInstance().getSubableEmojMap();
        boolean zIsSupportRecentEmoji = this.emojiManager.isSupportRecentEmoji();
        int i = 0;
        while (true) {
            boolean z = true;
            if (i >= this.emojiManager.getEmojis().size()) {
                break;
            }
            EmojiGroup emojiGroup = this.emojiManager.getEmojis().get(i);
            this.emojiTabs[i + (zIsSupportRecentEmoji ? 1 : 0)] = inflateButton(getContext(), emojiGroup, this.emojiTabLayout);
            boolean z2 = !(emojiGroup instanceof GameEmojiGroup) || ((GameEmojiGroup) emojiGroup).isSubed();
            if (subableEmojMap == null || !subableEmojMap.containsKey(emojiGroup.getId())) {
                z = z2;
            } else {
                EmojGroupEntity emojGroupEntity = subableEmojMap.get(emojiGroup.getId());
                if (emojGroupEntity != null && emojGroupEntity.getDownLoadEntity() != null && emojGroupEntity.getDownLoadEntity().getStatus() != DownLoadEntity.Status.FINISHED) {
                    z = false;
                }
            }
            handleOnClicks(this.emojiViewPager, i, z);
            i++;
        }
        for (int i2 = 0; i2 < this.emojiManager.getUnSubedEmojis().size(); i2++) {
            this.emojiTabs[i2 + (zIsSupportRecentEmoji ? 1 : 0) + this.emojiManager.getEmojis().size()] = inflateButton(getContext(), this.emojiManager.getUnSubedEmojis().get(i2), this.emojiTabLayout);
            handleOnClicks(this.emojiViewPager, this.emojiManager.getEmojis().size() + i2, false);
        }
        int currentItem = this.emojiViewPager.getCurrentItem();
        this.emojiTabLastSelectedIndex = currentItem;
        ImageButton[] imageButtonArr = this.emojiTabs;
        if (imageButtonArr.length > currentItem) {
            imageButtonArr[currentItem].setSelected(true);
        }
    }

    /* JADX INFO: renamed from: lambda$handleEmojiEvent$0$com-elex-ecg-chatui-view-emoji-EmojiPanel, reason: not valid java name */
    /* synthetic */ void m363x1bb698(View view) {
        GameAction.showEmojSubscribActivity();
        OnEmojiSubscribeListener onEmojiSubscribeListener = this.onEmojiSubscribeListener;
        if (onEmojiSubscribeListener != null) {
            onEmojiSubscribeListener.onEmojiSubscribe();
        }
    }

    private void handleOnClicks(ViewPager viewPager, int i, boolean z) {
        ImageButton[] imageButtonArr = this.emojiTabs;
        if (i < imageButtonArr.length) {
            imageButtonArr[i].setOnClickListener(new EmojiTabsClickListener(viewPager, i, z));
        }
    }

    private ImageButton inflateButton(Context context, Emoji emoji, ViewGroup viewGroup) {
        ImageButton imageButton = (ImageButton) LayoutInflater.from(context).inflate(R.layout.ecg_chatui_emoji_tab_image_button, viewGroup, false);
        if (emoji.getResId() != 0) {
            imageButton.setImageResource(emoji.getResId());
        } else if (!TextUtils.isEmpty(emoji.getUrl())) {
            EmojGroupEntity emojGroupEntity = EmojSubscribeManager.getInstance().getEmojGroupEntity(emoji.getId());
            if (emojGroupEntity != null) {
                String emojTabCDNPath = EmojSubscribeManager.getEmojTabCDNPath(emojGroupEntity.getGroupId());
                if (SwitchManager.isEnable(Constant.CHAT_EMOJI_SUBSCRIBE_OPT)) {
                    emojTabCDNPath = EmojSubscribeManager.getEmojTabCDNPath(emojGroupEntity.getGroupId(), emojGroupEntity.getImageUrlPrefix());
                }
                Glide.with(context).load(emojTabCDNPath).into(imageButton);
            } else {
                Glide.with(context).load(emoji.getUrl()).into(imageButton);
            }
        }
        int dimension = (int) SkinCompatResources.getDimension(context, com.elex.ecg.chatui.skin.R.dimen.ecg_chatui_chat_emoji_tab_padding);
        if (emoji.getType() == Emoji.Type.CHAT) {
            int i = dimension << 1;
            imageButton.setPadding(i, i, i, i);
        } else {
            imageButton.setPadding(dimension, dimension, dimension, dimension);
            if ((emoji instanceof GameEmojiGroup) && !((GameEmojiGroup) emoji).isSubed()) {
                ColorMatrix colorMatrix = new ColorMatrix();
                colorMatrix.setSaturation(0.0f);
                imageButton.setColorFilter(new ColorMatrixColorFilter(colorMatrix));
            }
        }
        imageButton.setContentDescription(emoji.getName());
        viewGroup.addView(imageButton);
        return imageButton;
    }

    public void setOnSubscribeListener(OnEmojiSubscribeListener onEmojiSubscribeListener) {
        this.onEmojiSubscribeListener = onEmojiSubscribeListener;
    }

    public void setOnEmojiClickListener(OnEmojiClickListener onEmojiClickListener) {
        this.onEmojiClickListener = onEmojiClickListener;
    }

    public void setOnEmojiLongClickListener(OnEmojiLongClickListener onEmojiLongClickListener) {
        this.onEmojiLongClickListener = onEmojiLongClickListener;
    }

    @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
    public void onPageSelected(int i) {
        this.emojiIndicatorView.selectTo(i);
        int i2 = this.emojiTabLastSelectedIndex;
        if (i2 != i) {
            if (i2 >= 0) {
                ImageButton[] imageButtonArr = this.emojiTabs;
                if (i2 < imageButtonArr.length) {
                    imageButtonArr[i2].setSelected(false);
                }
            }
            this.emojiTabs[i].setSelected(true);
            this.emojiTabLastSelectedIndex = i;
        }
    }

    @Override // com.elex.ecg.chatui.view.emoji.listener.OnEmojiClickListener
    public void onEmojiClick(ImageView imageView, Emoji emoji) {
        OnEmojiClickListener onEmojiClickListener = this.onEmojiClickListener;
        if (onEmojiClickListener != null) {
            onEmojiClickListener.onEmojiClick(imageView, emoji);
        }
    }

    static class EmojiTabsClickListener implements View.OnClickListener {
        private final ViewPager emojisPager;
        private boolean isSubed;
        private final int position;

        EmojiTabsClickListener(ViewPager viewPager, int i, boolean z) {
            this.emojisPager = viewPager;
            this.position = i;
            this.isSubed = z;
        }

        @Override // android.view.View.OnClickListener
        public void onClick(View view) {
            if (this.isSubed) {
                this.emojisPager.setCurrentItem(this.position);
            } else {
                GameAction.showEmojSubscribActivity();
            }
        }
    }
}
