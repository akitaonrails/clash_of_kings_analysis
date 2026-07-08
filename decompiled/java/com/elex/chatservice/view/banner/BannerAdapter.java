package com.elex.chatservice.view.banner;

import android.app.Activity;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.viewholder.ViewHolderHelper;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.MathUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.google.android.gms.nearby.messages.Strategy;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class BannerAdapter extends BaseAdapter {
    private static final String BANNER_ICON_PREFIX = "banner_icon_";
    private LayoutInflater inflator;
    private List<BannerInfo> items;
    private int listSize;
    private Activity mActivity;
    private double screenCorrectFactor;

    @Override // android.widget.Adapter
    public int getCount() {
        return Integer.MAX_VALUE;
    }

    public BannerAdapter(Activity activity, List<BannerInfo> list) {
        this.listSize = 0;
        this.screenCorrectFactor = 1.0d;
        this.mActivity = activity;
        this.items = list;
        if (list != null) {
            this.listSize = list.size();
        }
        if (this.mActivity != null) {
            this.screenCorrectFactor = ScaleUtil.getScreenCorrectionFactor();
            this.inflator = (LayoutInflater) this.mActivity.getSystemService("layout_inflater");
        }
    }

    private int getPosition(int i) {
        return i % this.listSize;
    }

    @Override // android.widget.Adapter
    public Object getItem(int i) {
        List<BannerInfo> list = this.items;
        if (list == null || i < 0) {
            return null;
        }
        return list.get(getPosition(i));
    }

    @Override // android.widget.Adapter
    public long getItemId(int i) {
        return getPosition(i);
    }

    private void adjustTextSize(View view) {
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.buy_text);
        if (textView != null) {
            ScaleUtil.adjustTextSize(textView, ConfigManager.scaleRatio);
        }
        TextView textView2 = (TextView) ViewHolderHelper.get(view, R.id.banner_text);
        if (textView2 != null) {
            ScaleUtil.adjustTextSize(textView2, ConfigManager.scaleRatio);
        }
        TextView textView3 = (TextView) ViewHolderHelper.get(view, R.id.name_text);
        if (textView3 != null) {
            ScaleUtil.adjustTextSize(textView3, ConfigManager.scaleRatio);
        }
        TextView textView4 = (TextView) ViewHolderHelper.get(view, R.id.gold_text);
        if (textView4 != null) {
            ScaleUtil.adjustTextSize(textView4, ConfigManager.scaleRatio);
        }
        TextView textView5 = (TextView) ViewHolderHelper.get(view, R.id.end_time_text);
        if (textView5 != null) {
            ScaleUtil.adjustTextSize(textView5, ConfigManager.scaleRatio);
        }
        TextView textView6 = (TextView) ViewHolderHelper.get(view, R.id.price_text);
        if (textView6 != null) {
            ScaleUtil.adjustTextSize(textView6, ConfigManager.scaleRatio);
        }
    }

    private void adjustSize(View view) {
        if (view == null || !ConfigManager.getInstance().scaleFontandUI || ConfigManager.scaleRatio <= 0.0d) {
            return;
        }
        adjustTextSize(view);
        int iDip2px = (int) (((double) ScaleUtil.dip2px(65.0f)) * ConfigManager.scaleRatio * this.screenCorrectFactor);
        ImageView imageView = (ImageView) ViewHolderHelper.get(view, R.id.banner_icon);
        if (imageView != null) {
            FrameLayout.LayoutParams layoutParams = (FrameLayout.LayoutParams) imageView.getLayoutParams();
            layoutParams.width = iDip2px;
            layoutParams.height = iDip2px;
            imageView.setLayoutParams(layoutParams);
        }
        LinearLayout linearLayout = (LinearLayout) ViewHolderHelper.get(view, R.id.gold_name_layout);
        if (linearLayout != null) {
            LinearLayout.LayoutParams layoutParams2 = (LinearLayout.LayoutParams) linearLayout.getLayoutParams();
            layoutParams2.leftMargin = iDip2px;
            linearLayout.setLayoutParams(layoutParams2);
        }
        LinearLayout linearLayout2 = (LinearLayout) ViewHolderHelper.get(view, R.id.banner_layout);
        if (linearLayout2 != null) {
            FrameLayout.LayoutParams layoutParams3 = (FrameLayout.LayoutParams) linearLayout2.getLayoutParams();
            layoutParams3.height = iDip2px;
            linearLayout2.setLayoutParams(layoutParams3);
        }
        int iDip2px2 = (int) (((double) ScaleUtil.dip2px(this.mActivity, 50.0f)) * ConfigManager.scaleRatio * this.screenCorrectFactor);
        LinearLayout linearLayout3 = (LinearLayout) ViewHolderHelper.get(view, R.id.buy_btn);
        if (linearLayout3 != null) {
            LinearLayout.LayoutParams layoutParams4 = (LinearLayout.LayoutParams) linearLayout3.getLayoutParams();
            layoutParams4.height = iDip2px2;
            linearLayout3.setLayoutParams(layoutParams4);
        }
        int iDip2px3 = (int) (((double) ScaleUtil.dip2px(this.mActivity, 20.0f)) * ConfigManager.scaleRatio * this.screenCorrectFactor);
        ImageView imageView2 = (ImageView) ViewHolderHelper.get(view, R.id.endtime_icon);
        if (imageView2 != null) {
            RelativeLayout.LayoutParams layoutParams5 = (RelativeLayout.LayoutParams) imageView2.getLayoutParams();
            layoutParams5.height = iDip2px3;
            layoutParams5.width = iDip2px3;
            imageView2.setLayoutParams(layoutParams5);
        }
        RelativeLayout relativeLayout = (RelativeLayout) ViewHolderHelper.get(view, R.id.banner_title_layout);
        if (relativeLayout != null) {
            LinearLayout.LayoutParams layoutParams6 = (LinearLayout.LayoutParams) relativeLayout.getLayoutParams();
            layoutParams6.height = iDip2px3;
            relativeLayout.setLayoutParams(layoutParams6);
        }
    }

    @Override // android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        String str;
        if (view == null) {
            LayoutInflater layoutInflater = this.inflator;
            if (layoutInflater != null) {
                view = layoutInflater.inflate(R.layout.banner_item, (ViewGroup) null);
            }
            adjustSize(view);
        }
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.buy_text);
        if (textView != null) {
            textView.setText(LanguageManager.getLangByKey(LanguageKeys.BANNER_BUY));
        }
        LinearLayout linearLayout = (LinearLayout) ViewHolderHelper.get(view, R.id.banner_layout);
        if (linearLayout != null) {
            int i2 = i % 3;
            if (i2 == 0) {
                ImageUtil.setBackground(linearLayout, this.mActivity.getResources().getDrawable(R.drawable.banner_bg1));
            } else if (i2 == 1) {
                ImageUtil.setBackground(linearLayout, this.mActivity.getResources().getDrawable(R.drawable.banner_bg2));
            } else {
                ImageUtil.setBackground(linearLayout, this.mActivity.getResources().getDrawable(R.drawable.banner_bg3));
            }
        }
        final BannerInfo bannerInfo = (BannerInfo) getItem(i);
        if (bannerInfo != null) {
            TextView textView2 = (TextView) ViewHolderHelper.get(view, R.id.banner_text);
            if (textView2 != null) {
                if (StringUtils.isNotEmpty(bannerInfo.getTitle())) {
                    textView2.setVisibility(0);
                    textView2.setText(LanguageManager.getLangByKey(bannerInfo.getTitle()));
                } else {
                    textView2.setVisibility(8);
                }
            }
            TextView textView3 = (TextView) ViewHolderHelper.get(view, R.id.name_text);
            if (textView3 != null) {
                textView3.setText(LanguageManager.getLangByKey(bannerInfo.getName()));
            }
            TextView textView4 = (TextView) ViewHolderHelper.get(view, R.id.gold_text);
            if (textView4 != null) {
                textView4.setText("Gold+" + MathUtil.getFormatNumber(bannerInfo.getGold()));
            }
            TimeTextView timeTextView = (TimeTextView) ViewHolderHelper.get(view, R.id.end_time_text);
            if (timeTextView != null) {
                int time = bannerInfo.getTime();
                int endTime = bannerInfo.getEndTime();
                int currentLocalTime = TimeManager.getInstance().getCurrentLocalTime();
                if (time > 0) {
                    int i3 = time * 3600;
                    endTime -= i3 * ((endTime - currentLocalTime) / i3);
                }
                int i4 = endTime - currentLocalTime;
                int i5 = i4 > 86400 ? i4 / Strategy.TTL_SECONDS_MAX : 0;
                int i6 = i4 % Strategy.TTL_SECONDS_MAX;
                int i7 = i6 > 3600 ? i6 / 3600 : 0;
                int i8 = i6 % 3600;
                timeTextView.setTimes(new int[]{i5, i7, i8 > 60 ? i8 / 60 : 0, i8 % 60});
                if (!timeTextView.isRun()) {
                    timeTextView.run();
                }
            }
            TextView textView5 = (TextView) ViewHolderHelper.get(view, R.id.price_text);
            if (textView5 != null) {
                textView5.setText(bannerInfo.getPrice());
            }
            ImageView imageView = (ImageView) ViewHolderHelper.get(view, R.id.banner_icon);
            if (imageView != null) {
                String[] strArrSplit = bannerInfo.getIcon().split("\\|");
                String str2 = "";
                if (strArrSplit.length == 1) {
                    str2 = strArrSplit[0];
                    str = "";
                } else if (strArrSplit.length == 2) {
                    str2 = strArrSplit[0];
                    str = strArrSplit[1];
                } else {
                    str = "";
                }
                if (StringUtils.isNotEmpty(str2) && !str2.equals("0")) {
                    ImageUtil.setDynamicImage(this.mActivity, BANNER_ICON_PREFIX + str2.toLowerCase() + ".png", imageView);
                } else if (StringUtils.isNotEmpty(str) && !str.equals("0")) {
                    ImageUtil.setDynamicImage(this.mActivity, BANNER_ICON_PREFIX + str.toLowerCase() + ".png", imageView);
                } else {
                    imageView.setImageDrawable(this.mActivity.getResources().getDrawable(R.drawable.banner_icon_default));
                }
            }
            LinearLayout linearLayout2 = (LinearLayout) ViewHolderHelper.get(view, R.id.buy_btn);
            if (linearLayout2 != null) {
                linearLayout2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.banner.BannerAdapter.1
                    @Override // android.view.View.OnClickListener
                    public void onClick(View view2) {
                        ChatServiceController.doHostAction("showGiftView", "", "", bannerInfo.getId(), false);
                    }
                });
            }
        }
        return view;
    }
}
