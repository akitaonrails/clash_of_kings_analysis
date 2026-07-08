package com.clash.of.share;

import android.net.Uri;
import android.text.TextUtils;
import com.amazonaws.services.s3.internal.Constants;
import com.clash.of.share.IShare;
import com.elex.chatservice.util.MathUtil;
import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;

/* JADX INFO: loaded from: classes.dex */
public class ShareContent {
    private static final String SHARE_CONTENT = "shareContent";
    private static final String SHARE_IMAGE = "shareImg";
    private static final String SHARE_TITLE = "shareTitle";
    private static final String SHARE_TYPE = "shareType";
    private static final String SHARE_URL = "shareUrl";
    private String content;
    private String image;
    private int imageShowType;
    private IShare.ShareListener listener;
    private String title;
    private int type;
    private String url;
    private String urlTitle;

    public ShareContent(int i, String str, String str2, String str3) {
        this.type = i;
        this.title = str;
        this.url = str2;
        this.image = str3;
    }

    public ShareContent(int i, String str, String str2, String str3, String str4) {
        this.type = i;
        this.title = str;
        this.content = str2;
        this.url = str3;
        this.image = str4;
    }

    public ShareContent(int i, String str, String str2, String str3, String str4, String str5, int i2) {
        this.type = i;
        this.title = str;
        this.content = str2;
        this.url = str3;
        this.urlTitle = str4;
        this.image = str5;
        this.imageShowType = i2;
    }

    public int getImageShowType() {
        return this.imageShowType;
    }

    public int getType() {
        return this.type;
    }

    public String getTitle() {
        return this.title;
    }

    public String getContent() {
        return this.content;
    }

    public String getUrl() {
        return this.url;
    }

    public String getUrlTitle() {
        return this.urlTitle;
    }

    public String getImage() {
        return this.image;
    }

    public boolean hasTitle() {
        return !TextUtils.isEmpty(this.title);
    }

    public boolean hasContent() {
        return !TextUtils.isEmpty(this.content);
    }

    public boolean hasImage() {
        return !TextUtils.isEmpty(this.image);
    }

    public boolean hasUrl() {
        return !TextUtils.isEmpty(this.url);
    }

    public boolean isEmpty() {
        return TextUtils.isEmpty(this.title) && TextUtils.isEmpty(this.content) && TextUtils.isEmpty(this.url) && TextUtils.isEmpty(this.image);
    }

    public boolean hasListener() {
        return this.listener != null;
    }

    public IShare.ShareListener getListener() {
        return this.listener;
    }

    public void setListener(IShare.ShareListener shareListener) {
        this.listener = shareListener;
    }

    public static ShareContent parse(Uri uri) {
        if (uri == null || TextUtils.isEmpty(uri.getQuery())) {
            return null;
        }
        return new ShareContent(MathUtil.parseInt(uri.getQueryParameter(SHARE_TYPE)), uri.getQueryParameter(SHARE_TITLE), uri.getQueryParameter(SHARE_CONTENT), uri.getQueryParameter(SHARE_URL), uri.getQueryParameter(SHARE_IMAGE));
    }

    public String toString() {
        StringBuilder sb = new StringBuilder("ShareContent{type=");
        sb.append(this.type);
        sb.append(", title='");
        boolean zHasTitle = hasTitle();
        Object obj = Constants.NULL_VERSION_ID;
        sb.append(zHasTitle ? this.title : Constants.NULL_VERSION_ID);
        sb.append("', content='");
        sb.append(hasContent() ? this.content : Constants.NULL_VERSION_ID);
        sb.append("', url='");
        sb.append(hasUrl() ? this.url : Constants.NULL_VERSION_ID);
        sb.append("', image='");
        sb.append(hasImage() ? this.image : Constants.NULL_VERSION_ID);
        sb.append("', listener=");
        if (hasListener()) {
            obj = this.listener;
        }
        sb.append(obj);
        sb.append(DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE);
        return sb.toString();
    }
}
