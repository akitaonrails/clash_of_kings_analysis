package com.elex.chatservice.view.autoscroll;

import android.content.Context;
import android.graphics.Canvas;
import android.util.AttributeSet;
import androidx.appcompat.widget.AppCompatTextView;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.model.MsgItem;
import com.facebook.internal.security.CertificateUtil;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ScrollText extends AppCompatTextView implements Runnable {
    private static final int MAX_SCROLL_NUM = 2;
    private static final int SCROLL_INTERVAL = 5;
    private static final int SCROLL_SPEED = 2;
    private int channelType;
    private int currentScrollX;
    private String currentText;
    private boolean isMeasured;
    private boolean isOldLongText;
    private boolean isWorking;
    private String oldText;
    private int scrollCount;
    private int textWidth;

    public ScrollText(Context context) {
        super(context);
        this.currentScrollX = 0;
        this.isWorking = false;
        this.isMeasured = false;
        this.scrollCount = 0;
        this.oldText = "";
        this.isOldLongText = false;
        this.currentText = "";
        this.channelType = 0;
    }

    public void setChannelType(int i) {
        this.channelType = i;
    }

    public ScrollText(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.currentScrollX = 0;
        this.isWorking = false;
        this.isMeasured = false;
        this.scrollCount = 0;
        this.oldText = "";
        this.isOldLongText = false;
        this.currentText = "";
        this.channelType = 0;
    }

    public ScrollText(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.currentScrollX = 0;
        this.isWorking = false;
        this.isMeasured = false;
        this.scrollCount = 0;
        this.oldText = "";
        this.isOldLongText = false;
        this.currentText = "";
        this.channelType = 0;
    }

    @Override // android.widget.TextView, android.view.View
    protected void onDraw(Canvas canvas) {
        super.onDraw(canvas);
        if (this.isMeasured) {
            return;
        }
        setText(this.currentText);
        this.oldText = this.currentText;
        getTextWidth();
        this.isMeasured = true;
        int width = getWidth();
        if (this.textWidth > getWidth()) {
            int i = -width;
            this.currentScrollX = i;
            scrollTo(i, 0);
            this.isOldLongText = true;
        } else {
            this.isOldLongText = false;
        }
        setVisibility(0);
    }

    private void getTextWidth() {
        this.textWidth = (int) getPaint().measureText(getText().toString());
    }

    @Override // java.lang.Runnable
    public void run() {
        int i;
        int width = getWidth();
        int i2 = this.currentScrollX + 2;
        this.currentScrollX = i2;
        if (this.textWidth <= width && i2 < width * 2) {
            postDelayed(this, 5L);
            return;
        }
        if ((this.scrollCount >= 2 && ScrollTextManager.getInstance().getScrollQueueLength(this.channelType) > 1) || ((i = this.textWidth) <= width && this.currentScrollX >= width * 2)) {
            this.isWorking = false;
            scrollNext();
        } else if (this.isWorking) {
            if (this.currentScrollX >= i) {
                int i3 = -width;
                scrollTo(i3, 0);
                this.currentScrollX = i3;
                this.scrollCount++;
            }
            scrollTo(this.currentScrollX, 0);
            postInvalidate();
            postDelayed(this, 5L);
        }
    }

    public void startScroll() {
        this.isWorking = true;
        this.isMeasured = false;
        this.scrollCount = 0;
        this.currentScrollX = 0;
        removeCallbacks(this);
        post(this);
    }

    public void stopScroll() {
        this.isWorking = false;
        ScrollTextManager.getInstance().hideScrollLayout(this.channelType);
    }

    public void reStart() {
        setVisibility(0);
        if (this.textWidth > getWidth()) {
            this.currentScrollX = -getWidth();
            startScroll();
        }
    }

    public void scrollNext() {
        String str;
        String str2;
        ScrollTextManager.getInstance().pop(this.channelType);
        if (ScrollTextManager.getInstance().getScrollQueueLength(this.channelType) <= 0) {
            return;
        }
        MsgItem nextText = ScrollTextManager.getInstance().getNextText(this.channelType);
        if (nextText != null && StringUtils.isNotEmpty(nextText.msg)) {
            if (StringUtils.isNotEmpty(nextText.getASN())) {
                str = "(" + nextText.getASN() + ")";
            } else {
                str = "";
            }
            if (StringUtils.isNotEmpty(nextText.getName())) {
                str2 = str + nextText.getName();
            } else {
                str2 = str + nextText.uid;
            }
            String str3 = str2 + CertificateUtil.DELIMITER;
            if (StringUtils.isNotEmpty(str3) && !str3.equals(CertificateUtil.DELIMITER)) {
                ScrollTextManager.getInstance().setHornName(str3, this.channelType);
            }
            if (nextText.isSelfMsg()) {
                if (CommonMessageHelper.isCommonHorn(nextText)) {
                    this.currentText = CommonMessageHelper.getMessageContent(nextText);
                } else {
                    this.currentText = nextText.msg;
                }
            } else if (nextText.isStealFailedMessage() && StringUtils.isNotEmpty(nextText.attachmentId)) {
                String extraDialogMsg = nextText.parseExtraDialogMsg();
                if (!StringUtils.isNotEmpty(extraDialogMsg)) {
                    extraDialogMsg = nextText.msg;
                }
                this.currentText = extraDialogMsg;
            } else if (CommonMessageHelper.isCommonHorn(nextText)) {
                this.currentText = CommonMessageHelper.getMessageContent(nextText);
            } else if (nextText.canShowTranslateMsg() && StringUtils.isNotEmpty(nextText.translateMsg)) {
                this.currentText = nextText.translateMsg;
            } else {
                this.currentText = nextText.msg;
            }
            if (!StringUtils.isEmpty(this.oldText) && !this.isOldLongText) {
                setText(this.oldText + " ");
            } else {
                setText("");
            }
            requestFocus();
            startScroll();
            return;
        }
        if (ScrollTextManager.getInstance().getScrollQueueLength(this.channelType) == 1) {
            ScrollTextManager.getInstance().clear(this.channelType);
        } else {
            scrollNext();
        }
    }

    @Override // android.view.View
    protected void onDetachedFromWindow() {
        super.onDetachedFromWindow();
        removeCallbacks(this);
    }
}
