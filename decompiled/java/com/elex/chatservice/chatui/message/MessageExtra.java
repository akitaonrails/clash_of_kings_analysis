package com.elex.chatservice.chatui.message;

import android.content.Context;
import android.text.Spannable;
import android.text.SpannableString;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.db.DBManager;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class MessageExtra extends MessageSpan {
    public static final int FROM_GAME = 1;
    public static final int FROM_SERVER = 2;
    public static final int FROM_WEB = 3;
    private static final String TAG = "MessageExtra";
    protected String mBubbleImage;
    protected String mClickBubbleImage;
    private int mClicked;
    protected String mContent;
    private String mContentCache;
    protected ContentInfo mContentInfo;
    private Spannable mContentSpanCache;
    protected EndTimeInfo mEndTimeInfo;
    protected int mIsShowHorn;
    protected MsgItem mMessage;
    protected int mPost;
    protected int mRecordClickState;
    protected int mSelfCanClick;
    protected int mSourceType;
    private String mTitleCache;
    protected TitleInfo mTitleInfo;
    private Spannable mTitleSpanCache;

    @Override // com.elex.chatservice.chatui.message.MessageSpan
    public /* bridge */ /* synthetic */ void appendSpan(MsgItem msgItem, String str, boolean z, SpannableStringBuilder spannableStringBuilder) {
        super.appendSpan(msgItem, str, z, spannableStringBuilder);
    }

    @Override // com.elex.chatservice.chatui.message.MessageSpan
    public /* bridge */ /* synthetic */ void setContentType(int i) {
        super.setContentType(i);
    }

    public MessageExtra() {
    }

    public MessageExtra(MsgItem msgItem, String str, String str2) {
        this.mMessage = msgItem;
        this.mContent = str;
        clone(parse(str2));
    }

    private void clone(MessageExtra messageExtra) {
        this.mSourceType = messageExtra.mSourceType;
        this.mIsShowHorn = messageExtra.mIsShowHorn;
        this.mPost = messageExtra.mPost;
        this.mBubbleImage = messageExtra.mBubbleImage;
        this.mTitleInfo = messageExtra.mTitleInfo;
        this.mContentInfo = messageExtra.mContentInfo;
        this.mEndTimeInfo = messageExtra.mEndTimeInfo;
        this.mSelfCanClick = messageExtra.mSelfCanClick;
        this.mRecordClickState = messageExtra.mRecordClickState;
        this.mClickBubbleImage = messageExtra.mClickBubbleImage;
        this.mClicked = messageExtra.mClicked;
    }

    public boolean isShowHorn() {
        return this.mIsShowHorn == 1;
    }

    public boolean canSelfClick() {
        return this.mSelfCanClick == 1;
    }

    public boolean recordClickStatus() {
        return this.mRecordClickState == 1;
    }

    public boolean hasClicked() {
        return recordClickStatus() && this.mClicked == 1;
    }

    public boolean hasBubbleImage() {
        return !TextUtils.isEmpty(this.mBubbleImage);
    }

    public String getBubbleImage() {
        return this.mBubbleImage;
    }

    public boolean hasClickBubbleImage() {
        return !TextUtils.isEmpty(this.mClickBubbleImage);
    }

    public String getClickBubbleImage() {
        return this.mClickBubbleImage;
    }

    public String getTitle() {
        if (TextUtils.isEmpty(this.mTitleCache)) {
            TitleInfo titleInfo = this.mTitleInfo;
            if (titleInfo != null) {
                this.mTitleCache = titleInfo.getTitle();
            } else {
                this.mTitleCache = "";
            }
        }
        return this.mTitleCache;
    }

    public Spannable getTitleSpan(boolean z) {
        if (this.mTitleSpanCache == null) {
            TitleInfo titleInfo = this.mTitleInfo;
            if (titleInfo != null) {
                this.mTitleSpanCache = titleInfo.getSpan(getTitle(), z);
            } else {
                this.mTitleSpanCache = new SpannableString(getTitle());
            }
        }
        return this.mTitleSpanCache;
    }

    public String getContent() {
        if (TextUtils.isEmpty(this.mContentCache)) {
            ContentInfo contentInfo = this.mContentInfo;
            if (contentInfo != null) {
                this.mContentCache = contentInfo.getContent(this.mContent);
            } else {
                this.mContentCache = this.mContent;
            }
        }
        return this.mContentCache;
    }

    public void setContentInfo(ContentInfo contentInfo) {
        this.mContentInfo = contentInfo;
    }

    public void setPost(int i) {
        this.mPost = i;
    }

    public Spannable getContentSpan() {
        if (this.mContentSpanCache == null) {
            ContentInfo contentInfo = this.mContentInfo;
            if (contentInfo != null) {
                this.mContentSpanCache = contentInfo.getSpan(this.mMessage, getContent(), hasClicked());
            } else {
                this.mContentSpanCache = new SpannableString(getContent());
            }
        }
        return this.mContentSpanCache;
    }

    public boolean isSupportExpire() {
        return this.mEndTimeInfo != null;
    }

    public int getExpireDuration() {
        EndTimeInfo endTimeInfo = this.mEndTimeInfo;
        if (endTimeInfo != null) {
            return endTimeInfo.getExpireDuration();
        }
        return 0;
    }

    public Spannable getExpireSpan() {
        return this.mEndTimeInfo.getSpan();
    }

    public void appendSpan(String str, boolean z, SpannableStringBuilder spannableStringBuilder) {
        super.appendSpan(this.mMessage, str, z, spannableStringBuilder);
    }

    @Override // com.elex.chatservice.chatui.message.MessageSpan
    public JSONObject toJson() {
        return toJson(false);
    }

    public JSONObject toJson(boolean z) {
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.put("sourceType", this.mSourceType);
            jSONObject.put("isShowHorn", this.mIsShowHorn);
            jSONObject.put("post", this.mPost);
            jSONObject.put("bubbleImageName", this.mBubbleImage);
            TitleInfo titleInfo = this.mTitleInfo;
            if (titleInfo != null) {
                jSONObject.putOpt("titleInfo", titleInfo.toJson());
            }
            ContentInfo contentInfo = this.mContentInfo;
            if (contentInfo != null) {
                jSONObject.putOpt("contentInfo", contentInfo.toJson());
            }
            EndTimeInfo endTimeInfo = this.mEndTimeInfo;
            if (endTimeInfo != null) {
                jSONObject.putOpt("endTimeInfo", endTimeInfo.toJson());
            }
            jSONObject.put("isSelfCanClick", this.mSelfCanClick);
            jSONObject.put("recordClickStatu", this.mRecordClickState);
            if (z) {
                jSONObject.put("hasClicked", this.mClicked);
            }
            jSONObject.put("clickedBubbleImageName", this.mClickBubbleImage);
        } catch (Exception e) {
            SDKLog.d(TAG, "toJson err:", e);
        }
        return jSONObject;
    }

    public static void gotoGame(Context context, MsgItem msgItem) {
        ContentInfo contentInfo;
        if (msgItem == null || msgItem.getMessageExtra() == null) {
            return;
        }
        MessageExtra messageExtra = msgItem.getMessageExtra();
        if (!msgItem.isSelfMsg() || messageExtra.canSelfClick()) {
            if ((!msgItem.isSelfMsg() && messageExtra.hasClicked()) || (contentInfo = messageExtra.mContentInfo) == null || contentInfo.mClickInfo == null) {
                return;
            }
            if (messageExtra.recordClickStatus()) {
                messageExtra.mClicked = 1;
                JSONObject json = messageExtra.toJson(true);
                if (json != null && msgItem.chatChannel != null) {
                    msgItem.attachmentId = json.toString();
                    DBManager.getInstance().updateMessage(msgItem, msgItem.chatChannel.getChatTable());
                }
            }
            if (msgItem.isGameShareWaitMessage()) {
                messageExtra.mContentInfo.mClickInfo.gotoGameWait(context);
            } else {
                messageExtra.mContentInfo.mClickInfo.gotoGame(context);
            }
            msgItem.invalidMessageExtra();
            messageExtra.mContentSpanCache = null;
        }
    }

    public static MessageExtra parse(String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("Json is null!");
            }
            return parse(new JSONObject(str));
        } catch (Exception e) {
            SDKLog.e(TAG, "parse message extra err:", e);
            return null;
        }
    }

    public static MessageExtra parse(JSONObject jSONObject) {
        try {
            if (jSONObject == null) {
                throw new IllegalArgumentException("MessageExtra is null!");
            }
            MessageExtra messageExtra = new MessageExtra();
            messageExtra.mSourceType = jSONObject.optInt("sourceType", 0);
            messageExtra.mIsShowHorn = jSONObject.optInt("isShowHorn", 0);
            messageExtra.mBubbleImage = jSONObject.optString("bubbleImageName");
            messageExtra.mPost = jSONObject.optInt("post", 0);
            JSONObject jSONObjectOptJSONObject = jSONObject.optJSONObject("titleInfo");
            if (jSONObjectOptJSONObject != null) {
                messageExtra.mTitleInfo = TitleInfo.parse(jSONObjectOptJSONObject);
            }
            messageExtra.mContentInfo = ContentInfo.parse(jSONObject.optJSONObject("contentInfo"));
            JSONObject jSONObjectOptJSONObject2 = jSONObject.optJSONObject("endTimeInfo");
            if (jSONObjectOptJSONObject2 != null) {
                messageExtra.mEndTimeInfo = EndTimeInfo.parse(jSONObjectOptJSONObject2);
            }
            messageExtra.mSelfCanClick = jSONObject.optInt("isSelfCanClick", -1);
            messageExtra.mRecordClickState = jSONObject.optInt("recordClickStatu", 0);
            messageExtra.mClickBubbleImage = jSONObject.optString("clickedBubbleImageName");
            messageExtra.mClicked = jSONObject.optInt("hasClicked", 0);
            return messageExtra;
        } catch (Exception e) {
            SDKLog.e(TAG, "parse message extra err:", e);
            return null;
        }
    }
}
