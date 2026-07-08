package com.elex.ecg.chatui.helper;

import android.text.Spannable;
import android.text.TextPaint;
import android.text.TextUtils;
import android.text.style.ForegroundColorSpan;
import android.text.style.UnderlineSpan;
import androidx.core.internal.view.SupportMenu;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import skin.support.content.res.SkinCompatResources;

/* JADX INFO: loaded from: classes3.dex */
public class MessageSpanList {
    public static final int ALLIANCE_ALL_COLOR_INDEX = 9999;
    public static final int BUILD_UP_COLOR_INDEX = 9998;
    private static final String TAG = "MessageSpanList";
    protected final String message;
    protected final List<MessageSpan> spans;

    public MessageSpanList(String str) {
        this.message = str;
        this.spans = new ArrayList();
    }

    public MessageSpanList(String str, String str2, int i) {
        this.message = str;
        ArrayList arrayList = new ArrayList();
        this.spans = arrayList;
        arrayList.add(new MessageSpan(str2, i));
    }

    public boolean hasColorText() {
        List<MessageSpan> list = this.spans;
        if (list != null && !list.isEmpty()) {
            Iterator<MessageSpan> it = this.spans.iterator();
            while (it.hasNext()) {
                if (it.next() != null) {
                    return !TextUtils.isEmpty(r2.text);
                }
            }
        }
        return false;
    }

    public void append(String str, int i) {
        this.spans.add(new MessageSpan(str, i));
    }

    public void append(String str, int i, boolean z) {
        this.spans.add(new MessageSpan(str, i, z));
    }

    public void appendColorSpan(Spannable spannable) {
        if (spannable != null) {
            try {
                if (hasColorText()) {
                    String string = spannable.toString();
                    for (MessageSpan messageSpan : this.spans) {
                        if (messageSpan != null && !TextUtils.isEmpty(messageSpan.text)) {
                            int colorByIndex = getColorByIndex(messageSpan.textColorIndex);
                            int iIndexOf = string.indexOf(messageSpan.text);
                            spannable.setSpan(new ForegroundColorSpan(colorByIndex), iIndexOf, messageSpan.text.length() + iIndexOf, 33);
                            if (messageSpan.hasUnderline) {
                                spannable.setSpan(new UnderlineColorText(colorByIndex), iIndexOf, messageSpan.text.length() + iIndexOf, 33);
                            }
                        }
                    }
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "appendColorSpan err:", e);
            }
        }
    }

    private int getColorByIndex(int i) {
        if (i == 9998) {
            return SkinCompatResources.getColor(UIManager.getContext(), UIManager.getColorId("ecg_chatui_chat_message_build_up_name_text_color"));
        }
        if (i == 9999) {
            return SkinCompatResources.getColor(UIManager.getContext(), UIManager.getColorId("ecg_chatui_chat_alliance_all_text_color"));
        }
        switch (i) {
            case 1:
                return -11082376;
            case 2:
                return -12215816;
            case 3:
                return -5289494;
            case 4:
                return -1542369;
            case 5:
                return -198;
            case 6:
                return SupportMenu.CATEGORY_MASK;
            default:
                return -3686733;
        }
    }

    static class UnderlineColorText extends UnderlineSpan {
        private int underlineColor;

        public UnderlineColorText(int i) {
            this.underlineColor = i;
        }

        @Override // android.text.style.UnderlineSpan, android.text.style.CharacterStyle
        public void updateDrawState(TextPaint textPaint) {
            try {
                TextPaint.class.getMethod("setUnderlineText", Integer.TYPE, Float.TYPE).invoke(textPaint, Integer.valueOf(this.underlineColor), Float.valueOf(2.0f));
            } catch (Exception unused) {
                textPaint.setUnderlineText(true);
            }
        }
    }

    static class MessageSpan {
        boolean hasUnderline;
        String text;
        int textColorIndex;

        MessageSpan(String str, int i) {
            this(str, i, false);
        }

        MessageSpan(String str, int i, boolean z) {
            this.text = str;
            this.textColorIndex = i;
            this.hasUnderline = z;
        }
    }
}
