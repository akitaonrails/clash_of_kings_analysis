package net.aihelp.core.util.elva.aiml;

import android.text.TextUtils;
import net.aihelp.core.util.elva.Match;
import net.sf.json.util.JSONUtils;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Url extends TemplateElement {
    private String content;
    private String orderInfo;
    private String title;

    public Url() {
        super(new Object[0]);
    }

    public Url(Attributes attributes) {
        super(new Object[0]);
        this.title = attributes.getValue("title");
        this.content = attributes.getValue("content");
        this.orderInfo = attributes.getValue("orderInfo");
    }

    public Url(String str, String str2, String str3, Object... objArr) {
        super(objArr);
        this.title = str;
        this.content = str2;
        this.orderInfo = str3;
    }

    private boolean isEquals(Object obj, Object obj2) {
        if (obj == null) {
            return obj2 == null;
        }
        return obj.equals(obj2);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public boolean equals(Object obj) {
        if (!super.equals(obj)) {
            return false;
        }
        Url url = (Url) obj;
        return isEquals(this.title, url.title) && isEquals(this.content, url.content) && isEquals(this.orderInfo, url.orderInfo);
    }

    public String getTitle() {
        return TextUtils.isEmpty(this.title) ? "" : this.title;
    }

    public void setTitle(String str) {
        this.title = str;
    }

    public String getContent() {
        return TextUtils.isEmpty(this.content) ? "" : this.content;
    }

    public void setContent(String str) {
        this.content = str;
    }

    public String getOrderInfo() {
        return TextUtils.isEmpty(this.orderInfo) ? "" : this.orderInfo;
    }

    public void setOrderInfo(String str) {
        this.orderInfo = str;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        try {
            return String.format("<url title='%s' content='%s' orderInfo='%s'></url>", getTitle().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"), getContent().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"), getOrderInfo().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"));
        } catch (NullPointerException unused) {
            return "";
        }
    }
}
