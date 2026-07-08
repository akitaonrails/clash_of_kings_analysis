package com.elex.chatservice.chatui.message;

import android.text.Spannable;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.MsgItem;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.regex.Matcher;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class ContentInfo extends MessageSpan {
    private static final String TAG = "ContentInfo";
    protected String mClickedTextColor;
    protected List<ReplaceWord> mReplaceWords;
    protected List<SpecialWord> mSpecialWords;
    protected String mTextColor;

    @Override // com.elex.chatservice.chatui.message.MessageSpan
    public /* bridge */ /* synthetic */ void appendSpan(MsgItem msgItem, String str, boolean z, SpannableStringBuilder spannableStringBuilder) {
        super.appendSpan(msgItem, str, z, spannableStringBuilder);
    }

    @Override // com.elex.chatservice.chatui.message.MessageSpan
    public /* bridge */ /* synthetic */ void setContentType(int i) {
        super.setContentType(i);
    }

    public String getContent(String str) {
        if (TextUtils.isEmpty(str)) {
            return str;
        }
        String replaceContent = getReplaceContent(str);
        return TextUtils.isEmpty(replaceContent) ? str : replaceContent;
    }

    public Spannable getSpan(MsgItem msgItem, String str, boolean z) {
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(str);
        appendTextSpan(msgItem, str, spannableStringBuilder, str, z ? this.mClickedTextColor : this.mTextColor, this.mBackgroundColor, null, this.mClickInfo, false);
        return spannableStringBuilder;
    }

    @Override // com.elex.chatservice.chatui.message.MessageSpan
    protected void appendTextSpanExtension(MsgItem msgItem, String str, boolean z, SpannableStringBuilder spannableStringBuilder) {
        super.appendTextSpanExtension(msgItem, str, z, spannableStringBuilder);
        Iterator<SpecialWord> it = this.mSpecialWords.iterator();
        while (it.hasNext()) {
            it.next().appendSpan(msgItem, str, z, spannableStringBuilder);
        }
        Iterator<ReplaceWord> it2 = this.mReplaceWords.iterator();
        while (it2.hasNext()) {
            it2.next().appendSpan(msgItem, str, z, spannableStringBuilder);
        }
    }

    private String getReplaceContent(String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                return str;
            }
            StringBuffer stringBuffer = new StringBuffer();
            Matcher matcher = sPattern.matcher(getText(str, this.mContentType, this.mProName));
            while (matcher.find()) {
                String replace = getReplace(matcher.group());
                if (replace == null) {
                    replace = "";
                }
                matcher.appendReplacement(stringBuffer, replace);
            }
            matcher.appendTail(stringBuffer);
            return stringBuffer.toString();
        } catch (Exception unused) {
            return str;
        }
    }

    private String getReplace(String str) {
        try {
            if (TextUtils.isEmpty(str) || str.length() < 3) {
                throw new IllegalArgumentException("Replace content err!");
            }
            int i = Integer.parseInt(str.substring(1, str.length() - 1));
            if (i >= 0 && i < this.mReplaceWords.size()) {
                return this.mReplaceWords.get(i).getContent();
            }
            return null;
        } catch (Exception e) {
            SDKLog.e(TAG, "getReplace err:", e);
            return null;
        }
    }

    @Override // com.elex.chatservice.chatui.message.MessageSpan
    public JSONObject toJson() {
        JSONObject json = super.toJson();
        try {
            json.put("textColor", this.mTextColor);
            json.put("clickedTextColor", this.mClickedTextColor);
            List<SpecialWord> list = this.mSpecialWords;
            if (list != null && !list.isEmpty()) {
                JSONArray jSONArray = new JSONArray();
                for (SpecialWord specialWord : this.mSpecialWords) {
                    if (specialWord != null) {
                        jSONArray.put(specialWord.toJson());
                    }
                }
                json.putOpt("specialWords", jSONArray);
            }
            List<ReplaceWord> list2 = this.mReplaceWords;
            if (list2 != null && !list2.isEmpty()) {
                JSONArray jSONArray2 = new JSONArray();
                for (ReplaceWord replaceWord : this.mReplaceWords) {
                    if (replaceWord != null) {
                        jSONArray2.put(replaceWord.toJson());
                    }
                }
                json.putOpt("replaceWords", jSONArray2);
            }
        } catch (Exception e) {
            SDKLog.d(TAG, "toJson err:", e);
        }
        return json;
    }

    public static ContentInfo parse(String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("Json is null!");
            }
            return parse(new JSONObject(str));
        } catch (Exception e) {
            SDKLog.e(TAG, "parse content info err:", e);
            return null;
        }
    }

    public static ContentInfo parse(JSONObject jSONObject) {
        try {
            if (jSONObject == null) {
                throw new IllegalArgumentException("Content Info is null!");
            }
            ContentInfo contentInfo = new ContentInfo();
            contentInfo.mTextColor = jSONObject.optString("textColor");
            contentInfo.mClickedTextColor = jSONObject.optString("clickedTextColor");
            parse(contentInfo, jSONObject);
            ArrayList arrayList = new ArrayList();
            JSONArray jSONArrayOptJSONArray = jSONObject.optJSONArray("specialWords");
            if (jSONArrayOptJSONArray != null) {
                for (int i = 0; i < jSONArrayOptJSONArray.length(); i++) {
                    SpecialWord specialWord = SpecialWord.parse(jSONArrayOptJSONArray.optJSONObject(i));
                    if (specialWord != null) {
                        arrayList.add(specialWord);
                    }
                }
            }
            contentInfo.mSpecialWords = arrayList;
            ArrayList arrayList2 = new ArrayList();
            JSONArray jSONArrayOptJSONArray2 = jSONObject.optJSONArray("replaceWords");
            if (jSONArrayOptJSONArray2 != null) {
                for (int i2 = 0; i2 < jSONArrayOptJSONArray2.length(); i2++) {
                    ReplaceWord replaceWord = ReplaceWord.parse(jSONArrayOptJSONArray2.optJSONObject(i2));
                    if (replaceWord != null) {
                        arrayList2.add(replaceWord);
                    }
                }
            }
            contentInfo.mReplaceWords = arrayList2;
            return contentInfo;
        } catch (Exception e) {
            SDKLog.e(TAG, "parse content info err:", e);
            return null;
        }
    }
}
