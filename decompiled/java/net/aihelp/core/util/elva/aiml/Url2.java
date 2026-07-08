package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import net.sf.json.util.JSONUtils;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Url2 extends TemplateElement {
    private String content;
    private String formurl;
    private String id;
    private String title;
    private String type;
    private String varlist;

    public Url2() {
        super(new Object[0]);
    }

    public Url2(Attributes attributes) {
        super(new Object[0]);
        this.id = attributes.getValue("id");
        this.type = attributes.getValue("type");
        this.title = attributes.getValue("title");
        this.content = attributes.getValue("content");
        this.varlist = attributes.getValue("varlist");
        this.formurl = attributes.getValue("formurl");
    }

    public Url2(String str, String str2, String str3, String str4, String str5, String str6, Object... objArr) {
        super(objArr);
        this.id = str;
        this.type = str2;
        this.title = str3;
        this.content = str4;
        this.varlist = str5;
        this.formurl = str6;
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
        Url2 url2 = (Url2) obj;
        return isEquals(this.id, url2.id) && isEquals(this.type, url2.type) && isEquals(this.title, url2.title) && isEquals(this.content, url2.content) && isEquals(this.varlist, url2.varlist) && isEquals(this.formurl, url2.formurl);
    }

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public String getType() {
        return this.type;
    }

    public void setType(String str) {
        this.type = str;
    }

    public String getTitle() {
        return this.title;
    }

    public void setTitle(String str) {
        this.title = str;
    }

    public String getContent() {
        return this.content;
    }

    public void setContent(String str) {
        this.content = str;
    }

    public String getVarlist() {
        return this.varlist;
    }

    public void setVarlist(String str) {
        this.varlist = str;
    }

    public String getFormurl() {
        return this.formurl;
    }

    public void setFormurl(String str) {
        this.formurl = str;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        try {
            return String.format("<url2 id='%s' type='%s' title='%s' content='%s' varlist='%s' formurl='%s'></url2>", this.id, this.type, this.title.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"), this.content.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"), this.varlist, this.formurl);
        } catch (NullPointerException unused) {
            return "";
        }
    }
}
