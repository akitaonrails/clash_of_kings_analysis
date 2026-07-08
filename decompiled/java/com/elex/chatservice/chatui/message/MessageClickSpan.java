package com.elex.chatservice.chatui.message;

import android.text.TextPaint;
import android.text.style.ClickableSpan;
import android.view.View;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.MsgItem;

/* JADX INFO: loaded from: classes.dex */
public class MessageClickSpan extends ClickableSpan {
    private static final int JUMP_GAME = 1;
    private static final int JUMP_WEB_VIEW = 2;
    private static final String TAG = "MessageClickSpan";
    private ClickInfo clickInfo;
    private MsgItem message;

    public MessageClickSpan(MsgItem msgItem, ClickInfo clickInfo) {
        this.message = msgItem;
        this.clickInfo = clickInfo;
    }

    @Override // android.text.style.ClickableSpan
    public void onClick(View view) {
        if (this.clickInfo == null) {
            return;
        }
        SDKLog.d(TAG, "onClick info:" + this.clickInfo);
        if (this.clickInfo.jumpType == 1) {
            MessageExtra.gotoGame(view.getContext(), this.message);
        } else if (this.clickInfo.jumpType == 2) {
            this.clickInfo.gotoWebView(view.getContext());
        }
    }

    @Override // android.text.style.ClickableSpan, android.text.style.CharacterStyle
    public void updateDrawState(TextPaint textPaint) {
        textPaint.setUnderlineText(false);
    }
}
