package com.elex.chatservice.view.emoj;

import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ListAdapter;
import android.widget.ProgressBar;
import android.widget.RelativeLayout;
import android.widget.TextView;
import androidx.fragment.app.FragmentActivity;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.BaseRequestOptions;
import com.bumptech.glide.request.RequestOptions;
import com.elex.chatservice.R;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.EmojSubscribeManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.SubedEmojEntity;
import com.elex.chatservice.model.viewholder.ViewHolderHelper;
import com.elex.chatservice.util.CompatibleApiUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.util.downzip.DownLoadEntity;
import com.elex.chatservice.util.downzip.Downloador;
import com.elex.chatservice.view.NewGridView;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import java.util.List;
import java.util.Map;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class EmojSubscribAdapter extends BaseAdapter {
    private MyActionBarActivity activity;
    private LayoutInflater inflater;
    private List<EmojGroupEntity> subableEmojList = EmojSubscribeManager.getInstance().getSubableEmojList();
    private Map<String, SubedEmojEntity> subedEmojMap = EmojSubscribeManager.getInstance().getSubedEmojMap();

    @Override // android.widget.Adapter
    public long getItemId(int i) {
        return i;
    }

    public EmojSubscribAdapter(MyActionBarActivity myActionBarActivity) {
        this.activity = myActionBarActivity;
        this.inflater = (LayoutInflater) myActionBarActivity.getSystemService("layout_inflater");
    }

    public void refreshEmojListData() {
        this.subableEmojList = EmojSubscribeManager.getInstance().getSubableEmojList();
        this.subedEmojMap = EmojSubscribeManager.getInstance().getSubedEmojMap();
        MyActionBarActivity myActionBarActivity = this.activity;
        if (myActionBarActivity != null) {
            myActionBarActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.emoj.EmojSubscribAdapter.1
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        EmojSubscribAdapter.this.notifyDataSetChanged();
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void downEmojGroupResource(DownLoadEntity downLoadEntity) {
        new Downloador(this.activity, downLoadEntity).download();
    }

    @Override // android.widget.Adapter
    public int getCount() {
        List<EmojGroupEntity> list = this.subableEmojList;
        if (list != null) {
            return list.size();
        }
        return 0;
    }

    @Override // android.widget.Adapter
    public Object getItem(int i) {
        if (i < 0 || i > this.subableEmojList.size()) {
            return null;
        }
        return this.subableEmojList.get(i);
    }

    @Override // android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        if (view == null) {
            view = this.inflater.inflate(R.layout.emoj_subscrib_item, (ViewGroup) null);
            adjustSize(view);
        }
        EmojGroupEntity emojGroupEntity = (EmojGroupEntity) getItem(i);
        if (emojGroupEntity == null) {
            return view;
        }
        ImageView imageView = (ImageView) ViewHolderHelper.get(view, R.id.emoj_group_icon);
        if (imageView != null) {
            String emojTabCDNPath = EmojSubscribeManager.getEmojTabCDNPath(emojGroupEntity.getGroupId());
            if (SwitchManager.isEnable(Constant.CHAT_EMOJI_SUBSCRIBE_OPT)) {
                emojTabCDNPath = EmojSubscribeManager.getEmojTabCDNPath(emojGroupEntity.getGroupId(), emojGroupEntity.getImageUrlPrefix());
            }
            Glide.with((FragmentActivity) this.activity).load(emojTabCDNPath).apply((BaseRequestOptions<?>) RequestOptions.placeholderOf(R.drawable.emoj_default)).into(imageView);
        }
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.name);
        if (textView != null) {
            if (StringUtils.isNotEmpty(emojGroupEntity.getName())) {
                textView.setText(LanguageManager.getLangByKey(emojGroupEntity.getName()));
            } else {
                textView.setText("");
            }
        }
        TextView textView2 = (TextView) ViewHolderHelper.get(view, R.id.description);
        if (textView2 != null) {
            if (StringUtils.isNotEmpty(emojGroupEntity.getDescription())) {
                textView2.setText(LanguageManager.getLangByKey(emojGroupEntity.getDescription()));
            } else {
                textView2.setText("");
            }
        }
        LinearLayout linearLayout = (LinearLayout) ViewHolderHelper.get(view, R.id.right_layout);
        TextView textView3 = (TextView) ViewHolderHelper.get(view, R.id.buy_btn);
        ProgressBar progressBar = (ProgressBar) ViewHolderHelper.get(view, R.id.down_progress);
        if (linearLayout != null) {
            linearLayout.setTag(emojGroupEntity.getGroupId());
            DownLoadEntity downLoadEntity = emojGroupEntity.getDownLoadEntity();
            if (textView3 != null) {
                textView3.setEnabled(true);
                CompatibleApiUtil.getInstance().setButtonAlpha(textView3, true);
            }
            if (downLoadEntity == null || downLoadEntity.getStatus() != DownLoadEntity.Status.DOWNLOADING) {
                if (progressBar != null) {
                    progressBar.setVisibility(8);
                }
                if (textView3 != null) {
                    textView3.setVisibility(0);
                    if (StringUtils.isEmpty(emojGroupEntity.getPrice())) {
                        if (downLoadEntity != null && downLoadEntity.getStatus() == DownLoadEntity.Status.FINISHED) {
                            textView3.setVisibility(8);
                        } else {
                            textView3.setVisibility(0);
                            textView3.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_DOWNLOAD));
                        }
                    } else if (this.subedEmojMap.containsKey(emojGroupEntity.getGroupId()) && this.subedEmojMap.get(emojGroupEntity.getGroupId()).getEndTime() > System.currentTimeMillis()) {
                        if (downLoadEntity != null && downLoadEntity.getStatus() == DownLoadEntity.Status.FINISHED) {
                            textView3.setEnabled(false);
                            CompatibleApiUtil.getInstance().setButtonAlpha(textView3, false);
                            textView3.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_BUYED));
                        } else {
                            textView3.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_DOWNLOAD));
                        }
                    } else {
                        textView3.setText(emojGroupEntity.getPriceText());
                    }
                }
            } else {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "getDownloadPercent", Integer.valueOf(downLoadEntity.getDownloadPercent()));
                if (textView3 != null) {
                    textView3.setVisibility(8);
                }
                if (progressBar != null) {
                    progressBar.setVisibility(0);
                    progressBar.setProgress(downLoadEntity.getDownloadPercent());
                }
            }
            linearLayout.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.emoj.EmojSubscribAdapter.2
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    if (view2 == null || view2.getTag() == null) {
                        return;
                    }
                    String string = view2.getTag().toString();
                    Map<String, EmojGroupEntity> subableEmojMap = EmojSubscribeManager.getInstance().getSubableEmojMap();
                    if (subableEmojMap != null) {
                        EmojGroupEntity emojGroupEntity2 = subableEmojMap.get(string);
                        DownLoadEntity downLoadEntity2 = emojGroupEntity2.getDownLoadEntity();
                        if (emojGroupEntity2 != null) {
                            if (downLoadEntity2 == null || downLoadEntity2.getStatus() != DownLoadEntity.Status.DOWNLOADING) {
                                if (!StringUtils.isEmpty(emojGroupEntity2.getPrice())) {
                                    if (!EmojSubscribAdapter.this.subedEmojMap.containsKey(emojGroupEntity2.getGroupId())) {
                                        EmojSubscribeManager.getInstance().subscribeGroupEmoj(emojGroupEntity2.getPrice());
                                        return;
                                    }
                                    if (((SubedEmojEntity) EmojSubscribAdapter.this.subedEmojMap.get(emojGroupEntity2.getGroupId())).getEndTime() > System.currentTimeMillis()) {
                                        if (downLoadEntity2 == null || downLoadEntity2.getStatus() != DownLoadEntity.Status.FINISHED) {
                                            EmojSubscribAdapter.this.downEmojGroupResource(emojGroupEntity2.getDownLoadEntity());
                                            downLoadEntity2.setStatus(DownLoadEntity.Status.DOWNLOADING);
                                            EmojSubscribAdapter.this.notifyDataSetChanged();
                                            return;
                                        }
                                        return;
                                    }
                                    EmojSubscribeManager.getInstance().subscribeGroupEmoj(emojGroupEntity2.getPrice());
                                    return;
                                }
                                if (downLoadEntity2 == null || downLoadEntity2.getStatus() == DownLoadEntity.Status.FINISHED) {
                                    return;
                                }
                                EmojSubscribAdapter.this.downEmojGroupResource(emojGroupEntity2.getDownLoadEntity());
                                downLoadEntity2.setStatus(DownLoadEntity.Status.DOWNLOADING);
                                EmojSubscribAdapter.this.notifyDataSetChanged();
                            }
                        }
                    }
                }
            });
            NewGridView newGridView = (NewGridView) ViewHolderHelper.get(view, R.id.subcribe_emoji_group_view);
            if (newGridView != null) {
                newGridView.setAdapter((ListAdapter) new EmojiSubscibeArrayAdapter(view.getContext(), this.subableEmojList.get(i).getDetails()));
            }
        }
        return view;
    }

    private void adjustTextSize(View view) {
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.name);
        if (textView != null) {
            ScaleUtil.adjustTextSize(textView, ConfigManager.scaleRatio);
        }
        TextView textView2 = (TextView) ViewHolderHelper.get(view, R.id.description);
        if (textView2 != null) {
            ScaleUtil.adjustTextSize(textView2, ConfigManager.scaleRatio);
        }
        TextView textView3 = (TextView) ViewHolderHelper.get(view, R.id.buy_btn);
        if (textView3 != null) {
            ScaleUtil.adjustTextSize(textView3, ConfigManager.scaleRatio);
        }
    }

    private void adjustSize(View view) {
        if (view == null || !ConfigManager.getInstance().scaleFontandUI || ConfigManager.scaleRatio <= 0.0d) {
            return;
        }
        adjustTextSize(view);
        int iDip2px = (int) (((double) ScaleUtil.dip2px(this.activity, 45.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
        ImageView imageView = (ImageView) ViewHolderHelper.get(view, R.id.emoj_group_icon);
        if (imageView != null) {
            RelativeLayout.LayoutParams layoutParams = (RelativeLayout.LayoutParams) imageView.getLayoutParams();
            layoutParams.width = iDip2px;
            layoutParams.height = iDip2px;
            imageView.setLayoutParams(layoutParams);
        }
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.buy_btn);
        if (textView != null) {
            int iDip2px2 = (int) (((double) ScaleUtil.dip2px(this.activity, 40.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
            LinearLayout.LayoutParams layoutParams2 = (LinearLayout.LayoutParams) textView.getLayoutParams();
            layoutParams2.height = iDip2px2;
            textView.setLayoutParams(layoutParams2);
        }
        ProgressBar progressBar = (ProgressBar) ViewHolderHelper.get(view, R.id.down_progress);
        if (progressBar != null) {
            int iDip2px3 = (int) (((double) ScaleUtil.dip2px(this.activity, 150.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
            LinearLayout.LayoutParams layoutParams3 = (LinearLayout.LayoutParams) progressBar.getLayoutParams();
            layoutParams3.width = iDip2px3;
            progressBar.setLayoutParams(layoutParams3);
        }
    }
}
