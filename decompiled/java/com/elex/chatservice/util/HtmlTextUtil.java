package com.elex.chatservice.util;

import android.content.Context;
import android.graphics.drawable.Drawable;
import android.text.Html;
import android.text.Spannable;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.method.LinkMovementMethod;
import android.view.View;
import android.widget.TextView;
import androidx.exifinterface.media.ExifInterface;
import com.elex.chatservice.controller.ChatServiceController;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/* JADX INFO: loaded from: classes3.dex */
public class HtmlTextUtil {
    public static void setResourceHtmlText(TextView textView, String str) {
        String strHtmlEncode = TextUtils.htmlEncode(str);
        textView.setText(Html.fromHtml(strHtmlEncode));
        textView.setMovementMethod(LinkMovementMethod.getInstance());
        if (textView.getText() instanceof Spannable) {
            int iMeasureTextSingleLineHeight = measureTextSingleLineHeight(textView);
            SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(textView.getText());
            spannableStringBuilder.clearSpans();
            Matcher matcher = Pattern.compile("\\[[^\\]]+\\]").matcher(strHtmlEncode.toString());
            while (matcher.find()) {
                String strGroup = matcher.group();
                String strReplaceFirst = matcher.replaceFirst("");
                int iIndexOf = spannableStringBuilder.toString().indexOf(strGroup);
                spannableStringBuilder.replace(iIndexOf, strGroup.length() + iIndexOf, (CharSequence) "");
                int id = ResUtil.getId(ChatServiceController.hostActivity, "drawable", trimResourceIcon(strGroup));
                if (id != 0) {
                    spannableStringBuilder.insert(iIndexOf, (CharSequence) Html.fromHtml("<img src='" + id + "'/>", getResourceIconImageGetter(id, iMeasureTextSingleLineHeight), null));
                } else {
                    spannableStringBuilder.insert(iIndexOf, (CharSequence) trimResourceIcon(strGroup));
                }
                matcher.reset(strReplaceFirst);
            }
            textView.setFocusable(false);
            textView.setEnabled(false);
            textView.setClickable(false);
            textView.setLongClickable(false);
            textView.setText(spannableStringBuilder);
        }
    }

    private static Html.ImageGetter getResourceIconImageGetter(final int i, final int i2) {
        return new Html.ImageGetter() { // from class: com.elex.chatservice.util.HtmlTextUtil.1
            @Override // android.text.Html.ImageGetter
            public Drawable getDrawable(String str) {
                Drawable drawable = ChatServiceController.hostActivity.getResources().getDrawable(i);
                int i3 = i2;
                drawable.setBounds(0, 0, (int) (((double) i3) * 0.8d), (int) (((double) i3) * 0.8d));
                return drawable;
            }
        };
    }

    private static String trimResourceIcon(String str) {
        return str.replaceAll("[\\[\\]]", "").replace(".png", "");
    }

    public static double getScreenFactor() {
        return ChatServiceController.hostActivity.getResources().getDisplayMetrics().densityDpi == 480 ? 0.8d : 1.0d;
    }

    public static int measureTextHeight(Context context, String str, int i, int i2) {
        TextView textView = new TextView(context);
        textView.setText(str);
        textView.setTextSize(0, i);
        textView.measure(View.MeasureSpec.makeMeasureSpec(i2, Integer.MIN_VALUE), View.MeasureSpec.makeMeasureSpec(0, 0));
        return textView.getMeasuredHeight();
    }

    public static int measureTextSingleLineHeight(TextView textView) {
        CharSequence text = textView.getText();
        textView.setText(ExifInterface.GPS_MEASUREMENT_IN_PROGRESS);
        textView.measure(View.MeasureSpec.makeMeasureSpec(-1, 1073741824), View.MeasureSpec.makeMeasureSpec(0, 0));
        textView.setText(text);
        return textView.getMeasuredHeight();
    }

    public static int measureTextHeight(TextView textView, String str, int i) {
        CharSequence text = textView.getText();
        textView.setText(str);
        textView.measure(View.MeasureSpec.makeMeasureSpec(i, 1073741824), View.MeasureSpec.makeMeasureSpec(0, 0));
        textView.setText(text);
        return textView.getMeasuredHeight();
    }
}
