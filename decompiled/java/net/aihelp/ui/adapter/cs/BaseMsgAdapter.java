package net.aihelp.ui.adapter.cs;

import android.content.Context;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.Drawable;
import android.os.Build;
import android.text.SpannableStringBuilder;
import android.text.TextPaint;
import android.text.TextUtils;
import android.text.method.LinkMovementMethod;
import android.text.style.ClickableSpan;
import android.text.style.UnderlineSpan;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.LinkedList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import net.aihelp.BuildConfig;
import net.aihelp.common.Const;
import net.aihelp.common.CustomConfig;
import net.aihelp.common.UserProfile;
import net.aihelp.core.ui.adapter.ItemViewDelegate;
import net.aihelp.core.ui.image.Picasso;
import net.aihelp.core.util.viewer.ImageViewer;
import net.aihelp.data.model.cs.ConversationMsg;
import net.aihelp.data.model.cs.ElvaBotMsg;
import net.aihelp.data.model.cs.storyline.BotTag;
import net.aihelp.data.model.cs.storyline.BotUrl;
import net.aihelp.ui.adapter.MessageListAdapter;
import net.aihelp.ui.helper.StatisticHelper;
import net.aihelp.utils.AppInfoUtil;
import net.aihelp.utils.DomainSupportHelper;
import net.aihelp.utils.FastClickValidator;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;
import net.aihelp.utils.URLEncodeUtil;

/* JADX INFO: loaded from: classes6.dex */
public abstract class BaseMsgAdapter implements ItemViewDelegate<ConversationMsg> {
    private static final String REGEX_IMAGE = "(http:|https:)(//)((?!\").)*?.(PNG|png|JPG|jpg|JPEG|jpeg)";
    private static final String REGEX_RICH_TEXT = "(http:|https:)(//)\\S*?((?=\\s+http)|\\.(PNG|png|JPG|jpg|JPEG|jpeg))|(http:|https:)(//)((?!\").)*";
    protected List<ConversationMsg> dataList = new ArrayList();
    protected boolean isCurrentRtl;
    protected final Context mContext;
    protected MessageListAdapter.OnClickedListenerWrapper mWrapper;

    public BaseMsgAdapter(Context context) {
        this.mContext = context;
        this.isCurrentRtl = context.getResources().getConfiguration().getLayoutDirection() == 1;
    }

    protected Drawable getAdminBackgroundDrawable(boolean z) {
        int colorWithAlpha = Styles.getColorWithAlpha(CustomConfig.CommonSetting.upperBackgroundColor, CustomConfig.CommonSetting.upperBackgroundAlpha);
        if (z) {
            return Styles.getDrawableWithCorner(colorWithAlpha, 15, 0, 15, 15);
        }
        return Styles.getDrawableWithCorner(colorWithAlpha, 0, 15, 15, 15);
    }

    public void setOnClickedListenerWrapper(MessageListAdapter.OnClickedListenerWrapper onClickedListenerWrapper) {
        this.mWrapper = onClickedListenerWrapper;
    }

    protected TextView getMsg(String str) {
        if (!TextUtils.isEmpty(str) && str.contains("&formUrlTitle=") && Pattern.compile("(http:|https:)(//)((?!\").)*?(&formUrlTitle=)*?").matcher(str).matches()) {
            String str2 = str + "&fromSdk=1&isCustom=1";
            Matcher matcher = Pattern.compile("(?<=(formUrlTitle=)).*(?=(&fromSdk=1&isCustom=1))").matcher(str2);
            return getUrl(new BotUrl(matcher.find() ? URLEncodeUtil.decode(matcher.group()) : str2, str2), this.mWrapper);
        }
        TextView textView = new TextView(this.mContext);
        textView.setTextSize(14.0f);
        textView.setLineSpacing(dip2px(this.mContext, 3.0d), 1.0f);
        textView.setTextColor(Color.parseColor(CustomConfig.CommonSetting.textColor));
        textView.setTextIsSelectable(true);
        boolean z = ("XiaoMi".equalsIgnoreCase(Build.MANUFACTURER) || "RedMi".equalsIgnoreCase(Build.MANUFACTURER)) && Build.VERSION.SDK_INT <= 30;
        boolean z2 = "samsung".equalsIgnoreCase(Build.MANUFACTURER) && Build.VERSION.SDK_INT <= 26;
        if (z || z2) {
            textView.setText(str);
        } else {
            textView.setText(getUrlSupportedText(str));
            textView.setMovementMethod(LinkMovementMethod.getInstance());
        }
        return textView;
    }

    protected View getRichTextMsg(String str) {
        LinearLayout linearLayout = new LinearLayout(this.mContext);
        linearLayout.setOrientation(1);
        linearLayout.setGravity(8388611);
        try {
            LinkedList linkedList = new LinkedList();
            int i = 0;
            linkedList.add(0);
            Matcher matcher = Pattern.compile(REGEX_RICH_TEXT).matcher(str);
            while (matcher.find()) {
                linkedList.add(Integer.valueOf(matcher.start()));
                linkedList.add(Integer.valueOf(matcher.end()));
            }
            if (((Integer) linkedList.getLast()).intValue() != str.length()) {
                linkedList.add(Integer.valueOf(str.length()));
            }
            while (i < linkedList.size() - 1) {
                int iIntValue = ((Integer) linkedList.get(i)).intValue();
                i++;
                String strTrim = str.substring(iIntValue, ((Integer) linkedList.get(i)).intValue()).trim();
                if (!Pattern.compile("\\s*?").matcher(strTrim).matches()) {
                    if (Pattern.compile(REGEX_IMAGE).matcher(strTrim).matches()) {
                        ImageView imageView = new ImageView(this.mContext);
                        imageView.setLayoutParams(new LinearLayout.LayoutParams(-2, -2));
                        imageView.setAdjustViewBounds(true);
                        final String adjustedUrl = DomainSupportHelper.getAdjustedUrl(strTrim);
                        Picasso.get().load(adjustedUrl).into(imageView);
                        imageView.setOnClickListener(new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.BaseMsgAdapter.1
                            @Override // android.view.View.OnClickListener
                            public void onClick(View view) {
                                ImageViewer imageViewer = ImageViewer.getDefault(BaseMsgAdapter.this.mContext);
                                imageViewer.updateImageResource(adjustedUrl);
                                imageViewer.show();
                            }
                        });
                        linearLayout.addView(imageView);
                    } else {
                        TextView msg = getMsg(strTrim);
                        msg.setLayoutParams(new LinearLayout.LayoutParams(-2, -2));
                        linearLayout.addView(msg);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return linearLayout;
    }

    protected TextView getUrl(final BotUrl botUrl, final MessageListAdapter.OnClickedListenerWrapper onClickedListenerWrapper) {
        TextView textView = new TextView(this.mContext);
        textView.setText(String.format("%s", botUrl.getUrlTitle()));
        textView.setTextSize(14.0f);
        textView.setClickable(true);
        textView.setTextColor(Styles.getClickableTextColor(CustomConfig.CommonSetting.interactElementTextColor));
        textView.setOnClickListener(new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.BaseMsgAdapter.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                MessageListAdapter.OnClickedListenerWrapper onClickedListenerWrapper2;
                String urlAddress = botUrl.getUrlAddress();
                if (!AppInfoUtil.isUrlStillNeedResponding(BaseMsgAdapter.this.mContext, urlAddress) || (onClickedListenerWrapper2 = onClickedListenerWrapper) == null) {
                    return;
                }
                onClickedListenerWrapper2.onUrlClicked(urlAddress);
            }
        });
        textView.setPadding(0, dip2px(this.mContext, 5.0d), 0, dip2px(this.mContext, 5.0d));
        return textView;
    }

    protected TextView getFormUrl(final ElvaBotMsg elvaBotMsg, final MessageListAdapter.OnClickedListenerWrapper onClickedListenerWrapper) {
        TextView textView = new TextView(this.mContext);
        textView.setText(String.format("%s", elvaBotMsg.getBotFormUrl().getFormTitle()));
        textView.setTextSize(14.0f);
        textView.setClickable(true);
        textView.setTextColor(Styles.getClickableTextColor(CustomConfig.CommonSetting.interactElementTextColor));
        textView.setOnClickListener(new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.BaseMsgAdapter.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                MessageListAdapter.OnClickedListenerWrapper onClickedListenerWrapper2;
                String formattedFormUrl = BaseMsgAdapter.this.getFormattedFormUrl(elvaBotMsg);
                if (!AppInfoUtil.isUrlStillNeedResponding(BaseMsgAdapter.this.mContext, formattedFormUrl) || (onClickedListenerWrapper2 = onClickedListenerWrapper) == null) {
                    return;
                }
                onClickedListenerWrapper2.onFormUrlClicked(elvaBotMsg.getTimeStamp(), formattedFormUrl);
            }
        });
        textView.setPadding(0, dip2px(this.mContext, 5.0d), 0, dip2px(this.mContext, 5.0d));
        return textView;
    }

    protected TextView getBotOrderInfo(final ElvaBotMsg elvaBotMsg, final MessageListAdapter.OnClickedListenerWrapper onClickedListenerWrapper) {
        TextView textView = new TextView(this.mContext);
        textView.setText(String.format("%s", elvaBotMsg.getBotOrderInfo().getName()));
        textView.setTextSize(14.0f);
        textView.setClickable(true);
        textView.setTextColor(Styles.getClickableTextColor(CustomConfig.CommonSetting.interactElementTextColor));
        textView.setOnClickListener(new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.BaseMsgAdapter.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (onClickedListenerWrapper == null || !FastClickValidator.validate()) {
                    return;
                }
                onClickedListenerWrapper.onOrderInfoClicked(elvaBotMsg.getBotOrderInfo());
            }
        });
        textView.setPadding(0, dip2px(this.mContext, 5.0d), 0, dip2px(this.mContext, 5.0d));
        return textView;
    }

    protected TextView getAction(int i, final String str, final MessageListAdapter.OnClickedListenerWrapper onClickedListenerWrapper) {
        TextView textView = new TextView(this.mContext);
        textView.setText(String.format("%s %s", "·", str));
        textView.setTextSize(14.0f);
        textView.setClickable(true);
        textView.setTextColor(Styles.getClickableTextColor(CustomConfig.CommonSetting.interactElementTextColor));
        textView.setOnClickListener(new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.BaseMsgAdapter.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (onClickedListenerWrapper == null || !FastClickValidator.validate() || TextUtils.isEmpty(str) || TextUtils.isEmpty(str.trim())) {
                    return;
                }
                onClickedListenerWrapper.onActionClicked(str);
            }
        });
        textView.setPadding(0, dip2px(this.mContext, 5.0d), 0, dip2px(this.mContext, 5.0d));
        return textView;
    }

    protected View getFAQLayout(final ElvaBotMsg elvaBotMsg, final MessageListAdapter.OnClickedListenerWrapper onClickedListenerWrapper) {
        LinearLayout linearLayout = new LinearLayout(this.mContext);
        linearLayout.setOrientation(1);
        if (elvaBotMsg.isHasUrl()) {
            View.OnClickListener onClickListener = new View.OnClickListener() { // from class: net.aihelp.ui.adapter.cs.BaseMsgAdapter.6
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    if (onClickedListenerWrapper == null || !FastClickValidator.validate()) {
                        return;
                    }
                    BotUrl botUrl = elvaBotMsg.getBotUrl();
                    if (botUrl != null) {
                        String urlAddress = botUrl.getUrlAddress();
                        if (!urlAddress.contains("isCustom=1")) {
                            urlAddress = urlAddress + "&isCustom=1";
                        }
                        botUrl.setUrlAddress(urlAddress);
                    }
                    onClickedListenerWrapper.onFaqClicked(elvaBotMsg);
                    StatisticHelper.whenBotFAQClicked(elvaBotMsg);
                    elvaBotMsg.setFaqViewed(true);
                }
            };
            TextView textView = new TextView(this.mContext);
            textView.setTextSize(15.0f);
            textView.setLineSpacing(dip2px(this.mContext, 3.0d), 1.0f);
            textView.setTextColor(Color.parseColor(CustomConfig.CommonSetting.textColor));
            textView.setPadding(0, dip2px(this.mContext, 5.0d), 0, dip2px(this.mContext, 12.0d));
            textView.setText(elvaBotMsg.getTemplate());
            linearLayout.addView(textView);
            TextView textView2 = new TextView(this.mContext);
            textView2.setLayoutParams(new LinearLayout.LayoutParams(-1, -2));
            textView2.setTextSize(15.0f);
            textView2.setGravity(17);
            textView2.setLineSpacing(dip2px(this.mContext, 3.0d), 1.0f);
            textView2.setTextColor(Styles.getClickableTextColor(CustomConfig.CommonSetting.interactElementTextColor));
            textView2.setPadding(0, dip2px(this.mContext, 7.0d), 0, dip2px(this.mContext, 7.0d));
            textView2.setText(ResResolver.getString("aihelp_view_details"));
            textView2.setOnClickListener(onClickListener);
            linearLayout.addView(textView2);
        }
        if (elvaBotMsg.isHasFormUrl()) {
            View view = new View(this.mContext);
            view.setBackgroundColor(Styles.getColorWithAlpha(CustomConfig.CommonSetting.textColor, 0.10000000149011612d));
            view.setLayoutParams(new ViewGroup.MarginLayoutParams(-1, dip2px(this.mContext, 1.0d)));
            view.setPadding(0, dip2px(this.mContext, 5.0d), 0, dip2px(this.mContext, 5.0d));
            linearLayout.addView(view);
            TextView formUrl = getFormUrl(elvaBotMsg, this.mWrapper);
            formUrl.setTypeface(Typeface.defaultFromStyle(1));
            formUrl.setPadding(0, dip2px(this.mContext, 12.0d), 0, dip2px(this.mContext, 5.0d));
            linearLayout.addView(formUrl);
        }
        return linearLayout;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public String getFormattedFormUrl(ElvaBotMsg elvaBotMsg) {
        return String.format("%s&appId=%s&userId=%s&serverId=%s&platform=%s&sdkVersion=%s&isTicket=1&%s&hasPermission=%s&fromSdk=1&isCustom=1", elvaBotMsg.getBotFormUrl().getFormAddress(), Const.APP_ID, UserProfile.USER_ID, UserProfile.SERVER_ID, 2, BuildConfig.SDK_VERSION, getTagParams(elvaBotMsg), 0);
    }

    private String getTagParams(ElvaBotMsg elvaBotMsg) {
        StringBuilder sb = new StringBuilder();
        StringBuilder sb2 = new StringBuilder();
        if (elvaBotMsg.isHasTag()) {
            List<BotTag> botTagList = elvaBotMsg.getBotTagList();
            for (int i = 0; i < botTagList.size(); i++) {
                sb.append(botTagList.get(i).getTagId());
                if (i != botTagList.size() - 1) {
                    sb.append(",");
                }
                sb2.append(botTagList.get(i).getTagName());
                if (i != botTagList.size() - 1) {
                    sb2.append(",");
                }
            }
        }
        return String.format("tagId=%s&tagName=%s", sb.toString(), sb2.toString());
    }

    @Override // net.aihelp.core.ui.adapter.ItemViewDelegate
    public void onDataSourceUpdated(List<ConversationMsg> list) {
        this.dataList.clear();
        this.dataList.addAll(list);
    }

    protected SpannableStringBuilder getUrlSupportedText(String str, final String str2) {
        if (TextUtils.isEmpty(str)) {
            return new SpannableStringBuilder("");
        }
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(str);
        Matcher matcher = Pattern.compile("\\S+(://)\\S+").matcher(spannableStringBuilder);
        while (matcher.find()) {
            int iStart = matcher.start();
            int iEnd = matcher.end();
            final String strGroup = matcher.group();
            spannableStringBuilder.setSpan(new ClickableSpan() { // from class: net.aihelp.ui.adapter.cs.BaseMsgAdapter.7
                @Override // android.text.style.ClickableSpan
                public void onClick(View view) {
                    if (!AppInfoUtil.isUrlStillNeedResponding(BaseMsgAdapter.this.mContext, strGroup) || BaseMsgAdapter.this.mWrapper == null) {
                        return;
                    }
                    BaseMsgAdapter.this.mWrapper.onUrlClicked(strGroup);
                }

                @Override // android.text.style.ClickableSpan, android.text.style.CharacterStyle
                public void updateDrawState(TextPaint textPaint) {
                    textPaint.setColor(Color.parseColor(str2));
                }
            }, iStart, iEnd, 34);
            spannableStringBuilder.setSpan(new UnderlineSpan(), iStart, iEnd, 34);
        }
        return spannableStringBuilder;
    }

    protected SpannableStringBuilder getUrlSupportedText(String str) {
        return getUrlSupportedText(str, CustomConfig.CommonSetting.interactElementTextColor);
    }

    protected int getViewId(String str) {
        return ResResolver.getViewId(str);
    }

    protected int dip2px(Context context, double d) {
        return (int) ((d * ((double) context.getResources().getDisplayMetrics().density)) + 0.5d);
    }
}
