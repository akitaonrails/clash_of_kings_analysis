package com.elex.chatservice.view.emoj;

import android.content.Context;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.widget.HorizontalScrollView;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.RelativeLayout;
import androidx.core.view.ViewCompat;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.BaseRequestOptions;
import com.bumptech.glide.request.RequestOptions;
import com.elex.chatservice.R;
import com.elex.chatservice.model.EmojSubscribeManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ScaleUtil;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class EmojScrollTabBar extends RelativeLayout {
    private Context context;
    private EmojScrollTabBarItemClickListener itemClickListener;
    private HorizontalScrollView scrollView;
    private LinearLayout tabContainer;
    private List<ImageView> tabList;
    private int tabWidth;

    public interface EmojScrollTabBarItemClickListener {
        void onItemClick(int i);
    }

    public EmojScrollTabBar(Context context) {
        this(context, null);
    }

    public EmojScrollTabBar(Context context, AttributeSet attributeSet, int i) {
        this(context, attributeSet);
    }

    public EmojScrollTabBar(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.tabList = new ArrayList();
        this.tabWidth = 60;
        init(context, attributeSet);
    }

    private void init(Context context, AttributeSet attributeSet) {
        this.context = context;
        LayoutInflater.from(context).inflate(R.layout.emoj_tab_bar, this);
        this.scrollView = (HorizontalScrollView) findViewById(R.id.scroll_view);
        this.tabContainer = (LinearLayout) findViewById(R.id.tab_container);
    }

    public void addTab(int i) {
        View viewInflate = View.inflate(this.context, R.layout.emoj_scroll_tab_item, null);
        ImageView imageView = (ImageView) viewInflate.findViewById(R.id.iv_icon);
        imageView.setImageResource(i);
        initTab(viewInflate, imageView);
    }

    public void clearAllTab() {
        LinearLayout linearLayout = this.tabContainer;
        if (linearLayout != null) {
            linearLayout.removeAllViews();
        }
        List<ImageView> list = this.tabList;
        if (list != null) {
            list.clear();
        }
    }

    private void initTab(View view, ImageView imageView) {
        imageView.setLayoutParams(new LinearLayout.LayoutParams(ScaleUtil.dip2px(this.context, this.tabWidth), -1));
        this.tabContainer.addView(view);
        this.tabList.add(imageView);
        final int size = this.tabList.size() - 1;
        imageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.emoj.EmojScrollTabBar.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                if (EmojScrollTabBar.this.itemClickListener != null) {
                    EmojScrollTabBar.this.itemClickListener.onItemClick(size);
                }
            }
        });
    }

    public void addTab(String str) {
        View viewInflate = View.inflate(this.context, R.layout.emoj_scroll_tab_item, null);
        ImageView imageView = (ImageView) viewInflate.findViewById(R.id.iv_icon);
        String emojTabLocalPath = EmojSubscribeManager.getEmojTabLocalPath(str);
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "url", emojTabLocalPath);
        Glide.with(this.context).load(emojTabLocalPath).apply((BaseRequestOptions<?>) RequestOptions.noAnimation()).into(imageView);
        initTab(viewInflate, imageView);
    }

    public void removeTab(int i) {
        this.tabContainer.removeViewAt(i);
        this.tabList.remove(i);
    }

    public void selectedTo(int i) {
        scrollTo(i);
        for (int i2 = 0; i2 < this.tabList.size(); i2++) {
            if (i == i2) {
                this.tabList.get(i2).setBackgroundColor(getResources().getColor(R.color.emoj_tab_selected));
            } else {
                this.tabList.get(i2).setBackgroundColor(getResources().getColor(R.color.emoj_tab_nomal));
            }
        }
    }

    private void scrollTo(final int i) {
        if (i < this.tabContainer.getChildCount()) {
            this.scrollView.post(new Runnable() { // from class: com.elex.chatservice.view.emoj.EmojScrollTabBar.2
                @Override // java.lang.Runnable
                public void run() {
                    int scrollX = EmojScrollTabBar.this.tabContainer.getScrollX();
                    int x = (int) ViewCompat.getX(EmojScrollTabBar.this.tabContainer.getChildAt(i));
                    if (x < scrollX) {
                        EmojScrollTabBar.this.scrollView.scrollTo(x, 0);
                        return;
                    }
                    int width = x + EmojScrollTabBar.this.tabContainer.getChildAt(i).getWidth();
                    int width2 = scrollX + EmojScrollTabBar.this.scrollView.getWidth();
                    if (width > width2) {
                        EmojScrollTabBar.this.scrollView.scrollTo(width - width2, 0);
                    }
                }
            });
        }
    }

    public void setTabBarItemClickListener(EmojScrollTabBarItemClickListener emojScrollTabBarItemClickListener) {
        this.itemClickListener = emojScrollTabBarItemClickListener;
    }
}
